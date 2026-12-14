ex_edf <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
ex_fit <- system.file("extdata", "example_hrv.fit", package = "CardioCurveR")

test_that("as_ecg builds ECG objects from vectors and data frames", {
  e <- as_ecg(sin(1:500), fs = 100)
  expect_s3_class(e, "ecg")
  expect_equal(attr(e, "fs"), 100)
  expect_equal(e$time[1:3], c(0, 0.01, 0.02))
  expect_identical(as_ecg(e), e)
  expect_error(as_ecg(e, fs = 50), "differs")
  # time column in ns and a signal in uV, as written by Polar Sensor Logger
  d <- data.frame(`Phone timestamp` = "x", `sensor timestamp [ns]` = (0:259) * 1e9 / 130,
                  `ecg [uV]` = 1000 * sin(1:260), check.names = FALSE)
  p <- as_ecg(d)
  expect_equal(attr(p, "fs"), 130, tolerance = 1e-8)
  expect_identical(attr(p, "unit"), "uV")
  expect_identical(attr(p, "label"), "ecg [uV]")
  d2 <- data.frame(t_ms = (0:99) * 4, lead = rnorm(100))
  names(d2)[1] <- "time [ms]"
  expect_equal(attr(as_ecg(d2), "fs"), 250)
  expect_equal(attr(as_ecg(data.frame(v = 1:10), fs = 10), "fs"), 10)
  # gaps are interpolated
  g <- as_ecg(c(1, NA, 3, 4), fs = 10)
  expect_equal(g$ecg, c(1, 2, 3, 4))
  expect_error(as_ecg("a"), "numeric vector or a data frame")
  expect_error(as_ecg(1:10), "sampling rate")
  expect_error(as_ecg(1:10, fs = -1), "fs")
  expect_error(as_ecg(1, fs = 10), "at least 2 samples")
  expect_error(as_ecg(c(NA_real_, NA_real_), fs = 10), "no values")
  expect_error(as_ecg(data.frame(v = 1:10)), "sampling rate")
  expect_error(as_ecg(data.frame(time = c(1, 1, 1), v = 1:3)), "not increasing")
  expect_error(as_ecg(data.frame(a = letters), fs = 1), "No signal column")
  expect_error(as_ecg(data.frame(a = letters, b = 1:26), fs = 1, column = "a"), "not numeric")
  expect_output(print(e), "<ecg> 500 samples at 100 Hz \\(5 s\\)")
})

test_that("simulate_ecg knows its own R peaks and keeps the global seed", {
  set.seed(10); before <- runif(1)
  set.seed(10)
  e1 <- simulate_ecg(seed = 1)
  after <- runif(1)
  expect_identical(before, after)
  e2 <- simulate_ecg(seed = 1)
  expect_identical(e1$ecg, e2$ecg)
  pk <- attr(e1, "r_peaks")
  expect_gt(length(pk), 60)
  # the signal is highest at the R peaks
  i <- round(pk * 250) + 1
  expect_gt(mean(e1$ecg[i]), 0.9)
  inv <- simulate_ecg(seed = 1, invert = TRUE)
  expect_equal(inv$ecg, -e1$ecg)
  s <- simulate_ecg(rr = c(800, 800, 800), fs = 500, noise = 0, baseline = 0)
  expect_equal(attr(s, "r_peaks"), c(0.5, 1.3, 2.1))
  expect_equal(attr(s, "fs"), 500)
  expect_equal(nrow(simulate_ecg(rr = simulate_rri(duration = 0.5, seed = 1), seed = 1)) / 250,
               30, tolerance = 0.1)
  expect_error(simulate_ecg(fs = 20), "fs")
  expect_error(simulate_ecg(rr = c(800, -1)), "positive")
  expect_error(simulate_ecg(noise = -1), "noise")
  expect_error(simulate_ecg(invert = NA), "invert")
})

test_that("detect_rpeaks finds every beat across sampling rates and noise", {
  rr <- simulate_rri(duration = 3, seed = 3)
  cases <- list(list(fs = 250, noise = 0.02), list(fs = 130, noise = 0.05),
                list(fs = 500, noise = 0.1, baseline = 0.3),
                list(fs = 1000, noise = 0.05, powerline = 0.1),
                list(fs = 250, noise = 0.05, invert = TRUE))
  for (cs in cases) {
    e <- do.call(simulate_ecg, c(list(rr = rr, seed = 2), cs))
    a <- rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"))
    expect_equal(a$sensitivity, 1, info = paste(names(cs), cs, collapse = " "))
    expect_equal(a$ppv, 1, info = paste(names(cs), cs, collapse = " "))
    expect_lt(a$mean_abs_error_ms, 1000 / cs$fs + 1)
  }
})

test_that("detect_rpeaks follows exercise heart rates and recovers missed beats", {
  rr <- simulate_rri(duration = 15, seed = 5, artifacts = 0)
  e <- simulate_ecg(rr = rr, fs = 250, noise = 0.05, baseline = 0.3, seed = 1)
  a <- rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"))
  expect_gte(a$sensitivity, 0.999); expect_gte(a$ppv, 0.995)

  e <- simulate_ecg(rr = rep(800, 60), fs = 250, noise = 0.02, seed = 1)
  pk <- attr(e, "r_peaks")
  for (i in c(20, 21, 40)) {
    w <- abs(e$time - pk[i]) < 0.1
    e$ecg[w] <- e$ecg[w] * 0.5
  }
  d <- detect_rpeaks(e)
  expect_equal(rpeak_agreement(d, pk)$sensitivity, 1)
  expect_gte(attr(d, "n_searchback"), 1)
  expect_output(print(d), "found by search back")
  d0 <- detect_rpeaks(e, search_back = FALSE)
  expect_lt(nrow(d0), 60)
  expect_identical(attr(d0, "n_searchback"), 0L)
})

test_that("detect_rpeaks returns a tidy object and checks its input", {
  e <- simulate_ecg(seed = 1)
  d <- detect_rpeaks(e)
  expect_s3_class(d, "rpeaks")
  expect_identical(names(d), c("time", "index", "amplitude"))
  expect_equal(d$time, (d$index - 1) / 250)
  expect_equal(d$amplitude, e$ecg[d$index])
  expect_identical(attr(d, "polarity"), 1)
  expect_identical(attr(detect_rpeaks(simulate_ecg(seed = 1, invert = TRUE)), "polarity"), -1)
  expect_s3_class(attr(d, "ecg"), "ecg")
  expect_equal(nrow(detect_rpeaks(e$ecg, fs = 250)), nrow(d))
  expect_true(all(diff(detect_rpeaks(e, min_rr = 0.5)$time) >= 0.5))
  expect_output(print(d), "<rpeaks> \\d+ R peaks at 250 Hz, mean HR")
  expect_error(detect_rpeaks(as_ecg(rnorm(1000), fs = 40)), "at least 50 Hz")
  expect_error(detect_rpeaks(as_ecg(rnorm(300), fs = 250)), "at least 2 s")
  expect_error(detect_rpeaks(as_ecg(rep(0, 2500), fs = 250)), "No QRS")
  expect_error(detect_rpeaks(e, min_rr = 5), "min_rr")
  expect_error(detect_rpeaks(e, search_back = "no"), "search_back")
})

test_that("ecg_to_rri turns peaks into RR intervals", {
  e <- simulate_ecg(seed = 4)
  r <- ecg_to_rri(e)
  expect_s3_class(r, "rri")
  pk <- attr(r, "rpeaks")
  expect_s3_class(pk, "rpeaks")
  expect_equal(r$RRi, diff(pk$time) * 1000)
  expect_equal(r$time, pk$time[-1])
  expect_equal(r$RRi, diff(attr(e, "r_peaks")) * 1000, tolerance = 0.02)
  expect_equal(ecg_to_rri(pk)$RRi, r$RRi)
  rm <- ecg_to_rri(e, time_unit = "min")
  expect_identical(attr(rm, "time_unit"), "min")
  expect_equal(rm$time * 60, r$time)
  expect_equal(nrow(ecg_to_rri(e$ecg, fs = 250)), nrow(r))
  # cleaning keeps the peaks and the source
  cl <- clean_rri(r)
  expect_s3_class(attr(cl, "rpeaks"), "rpeaks")
  two <- structure(data.frame(time = c(1, 2), index = 1:2, amplitude = 1),
                   class = c("rpeaks", "data.frame"))
  expect_error(ecg_to_rri(two), "Fewer than 3")
})

test_that("rpeak_agreement counts matches, misses and false peaks", {
  ref <- c(1, 2, 3, 4)
  a <- rpeak_agreement(c(1.01, 2, 3.2, 3.98, 5), ref)
  expect_identical(c(a$tp, a$fp, a$fn), c(3L, 2L, 1L))
  expect_equal(a$sensitivity, 0.75); expect_equal(a$ppv, 0.6)
  expect_equal(a$f1, 2 * 0.75 * 0.6 / 1.35)
  expect_equal(a$mean_abs_error_ms, 10)
  expect_equal(rpeak_agreement(c(1.01, 2, 3.2, 3.98), ref, tolerance = 0.25)$tp, 4)
  # one detection cannot match two references
  expect_equal(rpeak_agreement(2, c(1.98, 2.02))$tp, 1)
  none <- rpeak_agreement(numeric(), ref)
  expect_identical(none$tp, 0L); expect_true(is.na(none$ppv)); expect_true(is.na(none$f1))
  expect_true(is.na(none$mean_abs_error_ms))
  expect_error(rpeak_agreement("a", ref), "detected")
  expect_error(rpeak_agreement(ref, c(1, NA)), "reference")
  expect_error(rpeak_agreement(ref, ref, tolerance = 0), "tolerance")
})

test_that("plot_ecg shows the ECG, the peaks and the RR intervals", {
  e <- simulate_ecg(seed = 1)
  p <- plot_ecg(e, from = 5, to = 15)
  expect_s3_class(p, "ggplot")
  expect_match(p$labels$title, "^ECG with \\d+ R peaks$")
  expect_identical(p$labels$x, "Time (s)")
  expect_identical(p$labels$y, "ECG (mV)")
  expect_true(all(p$data$time >= 5 & p$data$time <= 15))
  expect_length(p$layers, 2)
  expect_identical(plot_ecg(e, peaks = FALSE)$labels$title, "ECG")
  pk <- detect_rpeaks(e)
  expect_s3_class(plot(pk), "ggplot")
  expect_s3_class(plot(e, to = 3), "ggplot")
  expect_s3_class(plot_ecg(e, tachogram = TRUE), "patchwork")
  expect_s3_class(plot_ecg(e, peaks = FALSE, tachogram = TRUE), "ggplot")
  # long recordings are thinned for drawing
  long <- simulate_ecg(rr = rep(900, 400), fs = 500, seed = 1)
  expect_lt(nrow(plot_ecg(long, peaks = FALSE)$data), 40000)
  expect_lt(nrow(plot_ecg(long, peaks = FALSE)$data), nrow(long))
  expect_error(plot_ecg(e, peaks = "x"), "rpeaks object")
  expect_error(plot_ecg(e, from = 10, to = 5), "after `from`")
  expect_error(plot_ecg(e, from = 1000, to = 2000), "no samples")
})

test_that("read_ecg reads EDF channels with their calibration", {
  e <- read_ecg(ex_edf)
  expect_s3_class(e, "ecg")
  expect_equal(attr(e, "fs"), 250)
  expect_identical(attr(e, "label"), "ECG I")
  expect_identical(attr(e, "channels"), c("ECG I", "Resp"))
  expect_equal(nrow(e), 7500)
  expect_true(file.exists(attr(e, "source")))
  expect_s3_class(attr(e, "start_time"), "POSIXct")
  resp <- read_ecg(ex_edf, channel = "Resp")
  expect_equal(resp$ecg, 0.5 * sin(2 * pi * 0.25 * resp$time), tolerance = 1e-3)
  expect_equal(read_ecg(ex_edf, channel = 2)$ecg, resp$ecg)
  expect_error(read_ecg(ex_edf, channel = "EEG"), "not found. Channels: ECG I, Resp")
  expect_error(read_ecg(ex_edf, channel = 3), "between 1 and 2")
  expect_error(read_ecg("nope.edf"), "File not found")
  expect_error(read_ecg(c("a", "b")), "single path")
  expect_equal(nrow(detect_rpeaks(e)), 33)
})

test_that("EDF files in uV, EDF+ annotations and BDF files are read", {
  f <- tempfile(fileext = ".edf")
  sig <- 1000 * sin(seq(0, 20, length.out = 1000))
  CardioCurveR:::.write_edf(f, data.frame(a = sig), fs = 100, labels = "EKG", unit = "uV")
  e <- read_ecg(f)
  expect_identical(attr(e, "unit"), "mV")
  expect_equal(e$ecg, sig / 1000, tolerance = 1e-3)
  # an annotation channel is skipped
  CardioCurveR:::.write_edf(f, data.frame(EDF = rep(0, 1000), b = sig), fs = 100,
                            labels = c("EDF Annotations", "Lead II"))
  expect_identical(attr(read_ecg(f), "label"), "Lead II")
  expect_identical(attr(read_ecg(f), "channels"), "Lead II")
  expect_error(read_ecg(f, channel = 1), "between 1 and 2")

  # BDF: 24-bit samples
  b <- tempfile(fileext = ".bdf")
  CardioCurveR:::.write_edf(b, data.frame(ECG = sig), fs = 100)
  raw <- readBin(b, "raw", file.size(b))
  hdr <- raw[1:512]; hdr[1] <- as.raw(0xFF); hdr[2:8] <- charToRaw("BIOSEMI")
  v <- readBin(raw[-(1:512)], "integer", n = 1000, size = 2, endian = "little")
  v24 <- v * 256L
  w <- ifelse(v24 < 0, v24 + 16777216, v24)
  bytes <- as.raw(as.vector(rbind(w %% 256, (w %/% 256) %% 256, w %/% 65536)))
  dig <- function(x, n) charToRaw(formatC(x, width = -n, format = "d"))
  hdr[256 + 16 + 80 + 8 + 8 + 8 + seq_len(8)] <- dig(-8388608, 8)
  hdr[256 + 16 + 80 + 8 + 8 + 8 + 8 + seq_len(8)] <- dig(8388607, 8)
  writeBin(c(hdr, bytes), b)
  be <- read_ecg(b)
  expect_equal(be$ecg, sig, tolerance = 1e-3)

  bad <- tempfile(fileext = ".edf")
  writeBin(c(charToRaw("0       "), as.raw(rep(32, 100))), bad)
  expect_error(read_ecg(bad), "incomplete")
})

test_that("read_ecg reads text exports", {
  f <- tempfile(fileext = ".txt")
  e <- simulate_ecg(seed = 3, fs = 130)
  writeLines(c("Phone timestamp;sensor timestamp [ns];timestamp [ms];ecg [uV]",
               sprintf("2026-01-01T00:00:00;%.0f;%.3f;%.0f", e$time * 1e9, e$time * 1000,
                       e$ecg * 1000)), f)
  x <- read_ecg(f)
  expect_equal(attr(x, "fs"), 130, tolerance = 1e-6)
  expect_identical(attr(x, "unit"), "uV")
  expect_equal(rpeak_agreement(detect_rpeaks(x), attr(e, "r_peaks"))$sensitivity, 1)
  g <- tempfile(fileext = ".csv")
  writeLines(as.character(round(e$ecg, 4)), g)
  expect_error(read_ecg(g), "sampling rate")
  expect_equal(attr(read_ecg(g, fs = 130), "fs"), 130)
  writeLines(character(), g)
  expect_error(read_ecg(g), "no data")
})

test_that("read_rri reads Garmin FIT, EDF and Polar Sensor Logger files", {
  r <- read_rri(ex_fit)
  expect_s3_class(r, "rri")
  expect_equal(nrow(r), 375)
  expect_true(all(r$RRi == round(r$RRi)))
  expect_true(file.exists(attr(r, "source")))
  em <- read_rri(ex_edf, time_unit = "min")
  expect_equal(nrow(em), 32)
  expect_identical(attr(em, "time_unit"), "min")
  expect_s3_class(attr(em, "rpeaks"), "rpeaks")
  expect_error(read_rri(ex_edf, column = "EEG"), "not found")

  p <- tempfile(fileext = ".txt")
  writeLines(c("Phone timestamp;RR-interval [ms]", "2026-01-01T10:00:00.100;812",
               "2026-01-01T10:00:00.900;798", "2026-01-01T10:00:01.700;805"), p)
  pr <- read_rri(p)
  expect_equal(pr$RRi, c(812, 798, 805))
})

fit_bytes <- function(msgs, data_size = NULL) {
  body <- do.call(c, msgs)
  size <- data_size %||% length(body)
  c(as.raw(12), as.raw(0x10), writeBin(2100L, raw(), size = 2, endian = "little"),
    writeBin(as.integer(size), raw(), size = 4, endian = "little"), charToRaw(".FIT"), body,
    as.raw(c(0, 0)))
}
u16 <- function(v, e = "little") writeBin(as.integer(v), raw(), size = 2, endian = e)

test_that("the FIT reader handles big-endian, developer fields and compressed headers", {
  f <- tempfile(fileext = ".fit")
  # big-endian hrv definition with a developer field, then data
  def <- c(as.raw(0x60), as.raw(0), as.raw(1), u16(78, "big"), as.raw(1), as.raw(c(0, 4, 0x84)),
           as.raw(1), as.raw(c(0, 1, 0)))
  dat <- c(as.raw(0x00), u16(c(800, 65535), "big"), as.raw(9))
  # a record message (local 1, global 20) used by a compressed-timestamp header
  rec_def <- c(as.raw(0x41), as.raw(0), as.raw(0), u16(20), as.raw(1), as.raw(c(3, 1, 2)))
  rec <- c(as.raw(0xA0 + 3), as.raw(120))   # compressed header, local type 1
  dat2 <- c(as.raw(0x00), u16(c(810, 790), "big"), as.raw(1))
  writeBin(fit_bytes(list(def, dat, rec_def, rec, dat2)), f)
  expect_equal(read_rri(f)$RRi, c(800, 810, 790))

  writeBin(fit_bytes(list(rec_def, c(as.raw(0x01), as.raw(5)))), f)
  expect_error(read_rri(f), "no RR intervals")
  writeBin(fit_bytes(list(c(as.raw(0x02), as.raw(5)))), f)
  expect_error(read_rri(f), "corrupt")
  writeBin(fit_bytes(list(c(as.raw(0x80), as.raw(5)))), f)
  expect_error(read_rri(f), "corrupt")
  writeBin(charToRaw("not a fit file at all"), f)
  expect_error(read_rri(f), "not a FIT file")
  writeBin(as.raw(1:5), f)
  expect_error(read_rri(f), "not a FIT file")
})

test_that("batches and the command line take ECG and FIT files", {
  d <- file.path(tempdir(), "ecg_batch"); dir.create(d, showWarnings = FALSE)
  on.exit(unlink(d, recursive = TRUE), add = TRUE)
  file.copy(c(ex_edf, ex_fit), d, overwrite = TRUE)
  b <- rri_batch(d, function(r) c(n = nrow(r)), clean = FALSE, progress = FALSE)
  expect_identical(sort(b$id), c("example_ecg", "example_hrv"))
  expect_true(all(b$status == "ok"))

  out <- file.path(d, "peaks.csv")
  expect_identical(suppressMessages(cardio_cli(c("ecg", ex_edf, "--out", out))), 0L)
  pk <- utils::read.csv(out)
  expect_identical(names(pk), c("time", "RRi"))
  expect_equal(nrow(pk), 33); expect_true(is.na(pk$RRi[1]))
  expect_message(cardio_cli(c("ecg", ex_edf, "--channel", "1", "--out", out)), "33 R peaks")
  expect_message(cardio_cli(c("ecg", ex_edf, "--channel", "Resp", "--out", out,
                              "--quiet")), NA)
  expect_message(st <- cardio_cli(c("ecg", ex_edf, "--channel", "EEG")), "not found")
  expect_identical(st, 1L)
  expect_message(cardio_cli(c("ecg", ex_edf, ex_fit)), "exactly one input")
  expect_message(cardio_cli(c("ecg", file.path(d, "none.edf"))), "file not found")
  png <- file.path(d, "ecg.png")
  expect_identical(suppressMessages(cardio_cli(c("plot", ex_edf, "--what", "ecg", "--to", "10",
                                                 "--out", png))), 0L)
  expect_gt(file.size(png), 1000)
  expect_identical(suppressMessages(cardio_cli(c("hrv", ex_fit, "--domains", "time",
                                                 "--out", file.path(d, "h.csv")))), 0L)
})

test_that("methods_text describes R-peak detection", {
  r <- ecg_to_rri(simulate_ecg(seed = 1))
  txt <- as.character(methods_text(r, software = FALSE))
  expect_match(txt, "R peaks were detected in the ECG, sampled at 250 Hz, with the Pan-Tompkins")
  expect_match(txt, "10.1109/TBME.1985.325532")
  cl <- as.character(methods_text(clean_rri(r), software = FALSE))
  expect_match(cl, "Pan-Tompkins.*(Artifacts|none of the)")
  expect_match(as.character(methods_text(attr(r, "rpeaks"), software = FALSE)), "Pan & Tompkins")
})
