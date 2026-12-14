# Deterministic sinusoidal RR with known band powers
make_sine_rri <- function(dur = 600, fs = 4) {
  t <- seq(0, dur, by = 1 / fs)
  rr <- 800 + 15 * sin(2 * pi * 0.1 * t) + 30 * sin(2 * pi * 0.25 * t)
  r <- as_rri(rr[seq(1, length(rr), by = 3)], time = t[seq(1, length(t), by = 3)])
  list(r = r, lf = 15^2 / 2, hf = 30^2 / 2)
}

test_that("hrv_bands validates and lets bands be dropped", {
  b <- hrv_bands()
  expect_named(b, c("vlf", "lf", "hf"))
  expect_named(hrv_bands(vlf = NULL), c("lf", "hf"))
  expect_named(hrv_bands(ulf = c(0, 0.0033)), c("ulf", "vlf", "lf", "hf"))
  expect_error(hrv_bands(lf = c(0.15, 0.04)))
})

test_that("Welch and Lomb-Scargle recover the power of known sinusoids", {
  s <- make_sine_rri()
  for (m in c("welch", "lomb")) {
    psd <- psd_rri(s$r, method = m, detrend = "mean")
    expect_s3_class(psd, "rri_psd")
    f <- hrv_frequency(s$r, method = m, detrend = "mean")
    expect_equal(f$lf_power, s$lf, tolerance = 0.12, info = m)
    expect_equal(f$hf_power, s$hf, tolerance = 0.12, info = m)
    expect_equal(f$lf_peak, 0.1, tolerance = 0.05, info = m)
    expect_equal(f$hf_peak, 0.25, tolerance = 0.05, info = m)
    expect_equal(f$lf_nu + f$hf_nu, 100, tolerance = 1e-8)
  }
})

test_that("the Welch PSD integrates to the variance (Parseval)", {
  set.seed(3)
  r <- as_rri(800 + stats::rnorm(1200, 0, 25))
  psd <- psd_rri(r, method = "welch", detrend = "mean", f_max = 2)
  rs <- resample_rri(r)
  area <- sum(diff(psd$freq) * (head(psd$power, -1) + tail(psd$power, -1)) / 2)
  expect_equal(area, stats::var(rs$RRi), tolerance = 0.15)
})

test_that("cwt_rri finds the oscillation and matches biwavelet", {
  s <- make_sine_rri()
  w <- cwt_rri(s$r, f_max = 0.5)
  expect_s3_class(w, "rri_cwt")
  expect_equal(dim(w$power), c(length(w$freq), length(w$time)))
  gp <- CardioCurveR:::.global_cwt_power(w)
  expect_equal(gp$freq[which.max(gp$power)], 0.25, tolerance = 0.06)

  skip_if_not_installed("biwavelet")
  set.seed(2); y <- stats::rnorm(500); y <- y - mean(y)
  mine <- CardioCurveR:::.morlet_cwt(y, dt = 0.25)
  ref <- biwavelet::wt(cbind(seq_along(y) * 0.25, y), dj = 1 / 12, s0 = 0.5, sig.test = 0,
                       do.sig = FALSE)
  k <- min(length(mine$period), length(ref$period))
  expect_equal(mine$period[1:k], ref$period[1:k], tolerance = 1e-8)
  expect_equal(mine$power[1:k, ], ref$power[1:k, ], tolerance = 1e-8)
})

test_that("spectral functions reject series that are too short", {
  expect_error(cwt_rri(as_rri(rep(800, 3))))
})
