# Behaviour found in a usability review: what a new user tries first.

test_that("hrv_metrics(by =) gives one row per phase, in order", {
  rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"), max_artifacts = 1)
  ph <- segment_rri(rr, breaks = c(-Inf, 5, 10, Inf), labels = c("rest", "exercise", "recovery"))
  out <- hrv_metrics(ph, domains = "time", by = "segment")
  expect_equal(nrow(out), 3L)
  expect_identical(names(out)[1], "segment")
  expect_equal(as.character(out$segment), c("rest", "exercise", "recovery"))
  expect_equal(out$mean_rr[1], hrv_time(rr[rr$time < 5, ])$mean_rr)
  expect_true(out$mean_rr[2] < out$mean_rr[1])
  both <- hrv_metrics(ph, domains = c("time", "nonlinear"), by = "segment")
  expect_true(all(c("rmssd", "sd1") %in% names(both)))
})

test_that("hrv_metrics(by =) handles character groups, missing values and tiny groups", {
  rr <- as_rri(rep(c(800, 820, 790, 810), 10))
  rr$cond <- rep(c("a", "b"), each = 20)
  rr$cond[1:2] <- NA
  rr$cond[40] <- "c"                        # one beat: too few for metrics
  out <- hrv_metrics(rr, domains = "time", by = "cond")
  expect_equal(out$cond, c("a", "b", "c"))
  expect_equal(out$n_beats[1], 18)
  expect_true(is.na(out$rmssd[3]))
})

test_that("hrv_metrics(by =) explains its errors", {
  rr <- as_rri(c(800, 810, 790, 805, 800))
  expect_error(hrv_metrics(rr, by = "segment"), "no column `segment`")
  expect_error(hrv_metrics(rr, by = c("a", "b")), "one column")
  rr$g <- NA_character_
  expect_error(hrv_metrics(rr, by = "g"), "has no values")
  rr$g <- "x"
  expect_error(hrv_metrics(rr[1:2, ], by = "g"), "No group had enough beats")
  expect_error(hrv_metrics(rr, frequency_args = 3), "must be lists")
})

test_that("segment_rri() says when beats fall outside the breaks", {
  rr <- as_rri(sim_RRi, time_unit = "min")
  expect_message(s <- segment_rri(rr, breaks = c(5, 10)), "outside `breaks`")
  expect_true(anyNA(s$segment))
  expect_silent(s2 <- segment_rri(rr, breaks = c(-Inf, 10, Inf)))
  expect_false(anyNA(s2$segment))
})

test_that("hrv_windowed() rejects misspelled arguments instead of failing every window", {
  rr <- as_rri(sim_RRi, time_unit = "min")
  expect_error(hrv_windowed(rr, width = 60), "Unknown argument\\(s\\): width")
  expect_error(hrv_windowed(rr, 60, 30, "time", 5), "unnamed")
  expect_error(hrv_windowed(rr, window = 0.5, step = 0.5), "Try a longer `window`")
  w <- hrv_windowed(rr, window = 120, step = 120, domains = "time",
                    nonlinear_args = list(m = 1))
  expect_true(nrow(w) > 5)
})

test_that("estimate_RRi_curve() takes a bare vector of RR intervals", {
  x <- clean_rri(simulate_rri(seed = 1))
  f1 <- estimate_RRi_curve(x$RRi)
  f2 <- estimate_RRi_curve(x)
  expect_s3_class(f1, "RRi_fit")
  expect_equal(coef(f1)[["tau"]], coef(f2)[["tau"]], tolerance = 0.05)
  expect_error(estimate_RRi_curve("800"), "must be numeric")
})

test_that("read_rri() keeps comma-separated integer columns apart", {
  f <- tempfile(fileext = ".csv")
  utils::write.csv(data.frame(Time = 1:5, `RR (ms)` = c(800, 810, 790, 805, 800),
                              check.names = FALSE), f, row.names = FALSE)
  r <- read_rri(f)
  expect_equal(r$RRi, c(800, 810, 790, 805, 800))
  # no header: an increasing first field is a counter, not a decimal part
  f2 <- tempfile(fileext = ".txt")
  writeLines(c("1,800", "2,810", "3,790", "4,805"), f2)
  expect_equal(read_rri(f2)$RRi, c(800, 810, 790, 805))
  # one column with decimal commas, in ms and in s
  writeLines(c("812,5", "805,3", "820,1", "799,0"), f2)
  expect_equal(read_rri(f2)$RRi, c(812.5, 805.3, 820.1, 799.0))
  writeLines(c("0,812", "0,805", "0,820", "0,799"), f2)
  expect_equal(read_rri(f2)$RRi, c(812, 805, 820, 799))
})

test_that("each command has its own help", {
  for (cmd in names(CardioCurveR:::.cli_help)) {
    out <- utils::capture.output(st <- cardio_cli(c(cmd, "--help")))
    expect_identical(st, 0L)
    expect_match(out[1], paste("Usage: cardiocurver", cmd), fixed = TRUE)
    expect_true(any(grepl("^Examples:", out)))
  }
  out <- utils::capture.output(cardio_cli(c("help", "ecg")))
  expect_match(out[1], "cardiocurver ecg")
  out <- utils::capture.output(cardio_cli(c("help", "nonsense")))
  expect_match(out[1], "<command>")
  out <- utils::capture.output(cardio_cli("--help"))
  expect_true(any(grepl("help [command]", out, fixed = TRUE)))
})

test_that("every object class has a help page", {
  cls <- c("rri", "RRi_fit", "band_fit", "spark_fit", "hrr_fit", "pp_fit", "ecg",
           "rpeaks", "cohort_fit", "group_comparison", "mixed_curve", "rri_psd",
           "rri_ar", "rri_cwt", "rri_quality", "state_recovery", "state_sim",
           "boot_RRi_fit", "hrv")
  man <- system.file("man", package = "CardioCurveR")   # source tree under devtools
  db <- if (nzchar(man)) tools::Rd_db(dir = dirname(man)) else tools::Rd_db("CardioCurveR")
  skip_if(!length(db), "no Rd database")
  al <- unlist(lapply(db, function(rd)
    unlist(lapply(rd[tools:::RdTags(rd) == "\\alias"], as.character))))
  for (k in cls) expect_true(k %in% al, info = k)
})
