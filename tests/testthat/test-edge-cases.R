# Edge cases and input validation across the package ------------------------

test_that("as_rri rejects empty, non-numeric and mismatched input", {
  expect_error(as_rri(numeric(0)), "at least 1")
  expect_error(as_rri("a"), "numeric")
  expect_error(as_rri(c(800, 810), time = 1), "length 2")
  expect_error(as_rri(data.frame(a = 1:3), column = "zz"), "not found")
})

test_that("as_rri turns non-positive intervals into NA with a warning", {
  expect_warning(r <- as_rri(c(800, -5, 0, 810), unit = "ms"), "2 non-positive")
  expect_true(all(is.na(r$RRi[2:3])))
  expect_equal(r$RRi[c(1, 4)], c(800, 810))
})

test_that("missing values are kept in rri objects and skipped by metrics", {
  rr <- sim_rr(300, seed = 3)
  rr_na <- rr; rr_na[c(10, 50, 200)] <- NA
  r <- as_rri(rr_na, unit = "ms")
  expect_equal(sum(is.na(r$RRi)), 3)
  h <- hrv_time(r)
  expect_true(all(is.finite(unlist(h))))
  expect_equal(h$mean_rr, mean(rr_na, na.rm = TRUE), tolerance = 1e-8)
})

test_that("units round-trip between ms, s and bpm", {
  rr <- c(800, 750, 1000, 600)
  expect_equal(as_rri(rr / 1000, unit = "s")$RRi, rr)
  expect_equal(as_rri(60000 / rr, unit = "bpm")$RRi, rr)
  expect_equal(as_rri(rr, unit = "ms", time_unit = "min")$time,
               cumsum(rr) / 60000)
})

test_that("HRV functions need enough beats and give clear errors", {
  expect_error(hrv_time(as_rri(c(800, 810), unit = "ms")), "At least 3")
  expect_error(hrv_time(as_rri(rep(NA_real_, 5), unit = "ms")), "At least 3")
  r <- as_rri(sim_rr(600, seed = 5), unit = "ms")
  expect_error(hrv_windowed(r, window = 1e5), "shorter than `window`")
  expect_error(hrv_windowed(r, window = -1))
  expect_error(hrv_bands(lf = c(0.2, 0.1)), "increasing")
})

test_that("a flat series gives zero variability, not NaN", {
  r <- as_rri(rep(800, 200), unit = "ms")
  h <- hrv_time(r)
  expect_equal(h$sdnn, 0)
  expect_equal(h$rmssd, 0)
})

test_that("preprocessing validates its arguments", {
  r <- as_rri(sim_rr(200, seed = 7), unit = "ms")
  expect_error(resample_rri(r, fs = -1), "fs")
  expect_error(window_rri(r, from = 10, to = 5), "larger than `from`")
  w <- window_rri(r, from = 1e6, to = 2e6)
  expect_s3_class(w, "rri")
  expect_equal(nrow(w), 0)
  s <- segment_rri(r, breaks = c(0, 30, 1e6))
  expect_true("segment" %in% names(s))
  expect_setequal(unique(stats::na.omit(as.character(s$segment))), levels(s$segment))
})

test_that("artifact handling copes with clean, short and all-bad series", {
  r <- as_rri(rep(800, 3), unit = "ms")
  expect_false(any(detect_artifacts(r)))
  clean <- as_rri(sim_rr(500, seed = 9), unit = "ms")
  expect_lt(mean(detect_artifacts(clean)), 0.01)
  expect_warning(cr <- clean_rri(as_rri(c(800, 5000, 810, 805), unit = "ms")), "flagged")
  expect_true(all(cr$RRi < 1000, na.rm = TRUE))
})

test_that("model fits refuse data that cannot identify them", {
  expect_error(estimate_RRi_curve(time = numeric(0), RRi = numeric(0)), "At least 7")
  expect_error(estimate_RRi_curve(time = 1:5, RRi = rep(800, 5)), "At least 7")
  expect_error(estimate_RRi_curve(time = 1:10, RRi = 1:9), "same length")
  expect_error(estimate_RRi_curve(time = letters, RRi = 1:26), "numeric")
  short <- as_rri(sim_rr(30, seed = 2), unit = "ms")
  expect_error(suppressWarnings(fit_band(short)), "at least 50")
  expect_error(fit_spark(short), "at least 50")
})

test_that("STATE validates parameters and inputs", {
  expect_error(state_params(a = 2, b = 1), "0 < a < b")
  expect_error(simulate_state(0), "`n`")
  expect_error(state_recovery(numeric(0), time = numeric(0)))
})

test_that("reading and batch processing fail loudly on missing inputs", {
  expect_error(read_rri(tempfile()), "not found")
  expect_error(rri_batch(list()), "No recordings")
  empty <- tempfile(fileext = ".txt"); writeLines(character(0), empty)
  expect_error(read_rri(empty))
})

test_that("batch keeps going when one recording is broken", {
  good <- as_rri(sim_rr(400, seed = 1), unit = "ms")
  bad <- as_rri(c(800, 810), unit = "ms")
  expect_message(
    out <- rri_batch(list(good = good, bad = bad), fun = hrv_time, clean = FALSE),
    "1 of 2"
  )
  expect_equal(out$status[out$id == "bad"], "error")
  expect_equal(out$status[out$id == "good"], "ok")
})

test_that("global theme and colour options are honoured and restored", {
  old <- options(CardioCurveR.theme = ggplot2::theme_bw(),
                 CardioCurveR.colors = c(fit = "black"))
  on.exit(options(old))
  expect_identical(CardioCurveR:::.cardio_theme(), ggplot2::theme_bw())
  expect_equal(unname(cardio_colors()[["fit"]]), "black")
  options(old)
  expect_false(identical(CardioCurveR:::.cardio_theme(), ggplot2::theme_bw()))
})
