# Fixtures with known truth -------------------------------------------------------

# Recovery from a 60 s plateau at 130 bpm: HR(t) = 70 + 60 exp(-t / 40)
make_hrr <- function(tau = 40, hr_inf = 70, amp = 60, noise = 0, seed = 1) {
  set.seed(seed)
  hr_fun <- function(t) ifelse(t < 0, hr_inf + amp, hr_inf + amp * exp(-t / tau))
  t <- -60; beats <- numeric(0)
  while (t < 300) { t <- t + 60 / hr_fun(t); beats <- c(beats, t) }
  rr <- diff(c(-60, beats)) * 1000 + stats::rnorm(length(beats), 0, noise)
  as_rri(rr, time = beats + 60)   # time from 0 s; exercise ends at 60 s
}

# Inverse Gaussian draws (Michael, Schucany & Haas, 1976)
rig <- function(mu, lambda) {
  y <- stats::rnorm(1)^2
  x <- mu + mu^2 * y / (2 * lambda) - mu / (2 * lambda) * sqrt(4 * mu * lambda * y + mu^2 * y^2)
  if (stats::runif(1) <= mu / (mu + x)) x else mu^2 / x
}
make_ig <- function(n = 800, theta = c(0.2, 0.75), lambda = 400, seed = 1) {
  set.seed(seed)
  w <- numeric(n); w[1] <- theta[1] / (1 - theta[2])
  for (k in 2:n) w[k] <- rig(theta[1] + theta[2] * w[k - 1], lambda)
  as_rri(w * 1000)
}

# simulate_ipfm -------------------------------------------------------------------

test_that("simulate_ipfm returns an rri series with the requested mean and length", {
  rr <- simulate_ipfm(duration = 300, mean_rr = 900, seed = 1)
  expect_s3_class(rr, "rri")
  expect_identical(attr(rr, "time_unit"), "s")
  expect_lte(max(rr$time), 300)
  expect_gt(max(rr$time), 295)
  expect_equal(mean(rr$RRi), 900, tolerance = 0.01)
  expect_equal(nrow(rr), round(300 / 0.9), tolerance = 0.02)
  expect_true(is.data.frame(attr(rr, "modulation")))
  expect_named(attr(rr, "ipfm"), c("mean_rr", "lf", "hf", "jitter", "modulation"))
})

test_that("simulate_ipfm is reproducible and deterministic without jitter", {
  expect_identical(simulate_ipfm(seed = 3), simulate_ipfm(seed = 3))
  expect_false(identical(simulate_ipfm(seed = 3)$RRi, simulate_ipfm(seed = 4)$RRi))
  expect_identical(simulate_ipfm(jitter = 0, seed = 1)$RRi, simulate_ipfm(jitter = 0, seed = 2)$RRi)
})

test_that("simulate_ipfm without modulation gives constant intervals", {
  rr <- simulate_ipfm(lf = c(0, 0.1), hf = c(0, 0.25), jitter = 0)
  expect_lt(diff(range(rr$RRi)), 0.5)
  expect_equal(mean(rr$RRi), 800, tolerance = 1e-3)
})

test_that("a positive modulation shortens RR (sympathetic-like) and a negative one lengthens it", {
  up <- simulate_ipfm(duration = 400, modulation = function(t) ifelse(t > 200, 0.2, 0), seed = 1)
  dn <- simulate_ipfm(duration = 400, modulation = function(t) ifelse(t > 200, -0.2, 0), seed = 1)
  late <- function(r) mean(r$RRi[r$time > 220]); early <- function(r) mean(r$RRi[r$time < 180])
  expect_lt(late(up), early(up) * 0.9)
  expect_gt(late(dn), early(dn) * 1.1)
})

test_that("simulate_ipfm validates its inputs", {
  expect_error(simulate_ipfm(duration = 5), "duration")
  expect_error(simulate_ipfm(mean_rr = 50), "mean_rr")
  expect_error(simulate_ipfm(lf = c(0.1)), "lf")
  expect_error(simulate_ipfm(hf = c(-0.1, 0.25)), "hf")
  expect_error(simulate_ipfm(hf = c(0.1, 0)), "hf")
  expect_error(simulate_ipfm(jitter = -1), "jitter")
  expect_error(simulate_ipfm(modulation = 0.1), "function")
  expect_error(simulate_ipfm(modulation = function(t) 0), "one finite number")
  expect_error(simulate_ipfm(modulation = function(t) rep(NA_real_, length(t))), "finite")
  expect_error(simulate_ipfm(lf = c(0.6, 0.1), hf = c(0.6, 0.25)), "within")
})

# psd_ar --------------------------------------------------------------------------

test_that("psd_ar finds the LF and HF peaks of an IPFM series", {
  rr <- simulate_ipfm(duration = 600, seed = 1)
  a <- psd_ar(rr)
  expect_s3_class(a, c("rri_ar", "rri_psd", "data.frame"))
  s <- summary(a)
  expect_equal(s$peak[s$band == "LF"], 0.1, tolerance = 0.1)
  expect_equal(s$peak[s$band == "HF"], 0.25, tolerance = 0.1)
  expect_equal(sum(s$relative), 1, tolerance = 1e-6)
  expect_equal(sum(s$normalised, na.rm = TRUE), 1, tolerance = 1e-6)
  poles <- attr(a, "poles")
  expect_true(all(c("LF", "HF") %in% poles$band))
  expect_true(all(poles$modulus < 1))
})

test_that("psd_ar agrees with the Welch spectrum on band powers", {
  rr <- simulate_ipfm(duration = 900, seed = 2)
  ar <- summary(psd_ar(rr)); w <- psd_rri(rr)
  ratio_ar <- ar$power[ar$band == "LF"] / ar$power[ar$band == "HF"]
  bw <- hrv_frequency(rr)
  expect_equal(ratio_ar, bw$lf_hf, tolerance = 0.35)
})

test_that("psd_ar respects a fixed order, every estimator and the frequency grid", {
  rr <- simulate_ipfm(duration = 300, seed = 1)
  for (m in c("burg", "yule-walker", "ols", "mle")) {
    a <- psd_ar(rr, order = 12, ar_method = m, n_freq = 128, f_max = 0.4)
    expect_identical(attr(a, "order"), 12L)
    expect_equal(nrow(a), 128L)
    expect_lte(max(a$freq), 0.4 + 1e-12)
    expect_true(all(a$power > 0))
  }
  expect_true(attr(psd_ar(rr, max_order = 6), "order") <= 6)
})

test_that("psd_ar validates its inputs", {
  rr <- simulate_ipfm(duration = 300, seed = 1)
  expect_error(psd_ar(rr, order = 0))
  expect_error(psd_ar(rr, order = 2.5))
  expect_error(psd_ar(rr, fs = -1))
  expect_error(psd_ar(rr, f_max = 5))
  expect_error(psd_ar(rr, ar_method = "foo"))
  expect_error(psd_ar(as_rri(c(800, 810, 790))))
})

test_that("psd_ar prints and plots", {
  a <- psd_ar(simulate_ipfm(duration = 300, seed = 1))
  expect_output(print(a), "autoregressive")
  expect_s3_class(plot(a), "patchwork")
  expect_s3_class(plot(a, which = "spectrum"), "ggplot")
  expect_s3_class(plot(a, which = "poles"), "ggplot")
})

# fit_hrr -------------------------------------------------------------------------

test_that("fit_hrr recovers a known exponential recovery", {
  rr <- make_hrr(tau = 40)
  h <- fit_hrr(rr, end = 60)
  expect_s3_class(h, "hrr_fit")
  i <- h$indices
  expect_equal(i$tau, 40, tolerance = 0.05)
  expect_equal(i$hr_inf, 70, tolerance = 0.02)
  expect_equal(i$hr_end, 130, tolerance = 0.02)
  expect_equal(i$hrr60, 60 * (1 - exp(-60 / 40)), tolerance = 0.05)
  expect_equal(i$hrr30, 60 * (1 - exp(-30 / 40)), tolerance = 0.08)
  expect_gt(i$r_squared, 0.99)
  expect_true(is.finite(i$t30) && i$t30 > 0)
})

test_that("fit_hrr finds the end of exercise by itself and tolerates noise", {
  h <- fit_hrr(make_hrr(tau = 60, noise = 15, seed = 2))
  expect_equal(h$end, 60, tolerance = 0.05)
  expect_equal(h$indices$tau, 60, tolerance = 0.25)
  expect_true(all(is.finite(summary(h)$std_error)))
})

test_that("fit_hrr works on the simulated exercise test with time in minutes", {
  r <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
  h <- fit_hrr(r)
  expect_identical(h$time_unit, "min")
  expect_gt(h$end, 6.5); expect_lt(h$end, 8)
  expect_gt(h$indices$r_squared, 0.8)
})

test_that("fit_hrr methods return what they promise", {
  h <- fit_hrr(make_hrr(), end = 60)
  expect_named(coef(h), c("hr_inf", "hr_amp", "tau"))
  expect_equal(predict(h, newdata = 0), 130, tolerance = 0.02)
  expect_length(predict(h), nrow(h$data))
  expect_s3_class(summary(h), "data.frame")
  expect_output(print(h), "HRR30")
  expect_s3_class(logLik(h), "logLik")
  expect_identical(nobs(h), nrow(h$data))
  expect_s3_class(plot(h), "patchwork")
  expect_s3_class(plot(h, which = "fit"), "ggplot")
  expect_s3_class(plot(h, which = "t30"), "ggplot")
})

test_that("fit_hrr validates its inputs", {
  rr <- make_hrr()
  expect_error(fit_hrr(rr, end = 1000), "inside")
  expect_error(fit_hrr(rr, end = NA), "end")
  expect_error(fit_hrr(rr, window = 10), "window")
  expect_error(fit_hrr(rr, t30 = c(0, 400)), "t30")
  expect_error(fit_hrr(rr, t30 = c(20, 10)))
  expect_error(fit_hrr(rr, end = max(rr$time) - 5), "30 s")
  expect_error(fit_hrr(as_rri(rep(800, 5))), "10 valid")
})

test_that("fit_hrr reports a missing T30 when heart rate does not fall", {
  rising <- as_rri(rep(c(1000, 600), each = 200))
  h <- fit_hrr(rising, end = 199)
  expect_true(is.na(h$indices$t30))
})

# fit_pointprocess ----------------------------------------------------------------

test_that("fit_pointprocess recovers the parameters of a known inverse Gaussian process", {
  rr <- make_ig(n = 1500, theta = c(0.2, 0.75), lambda = 400)
  pp <- fit_pointprocess(rr, order = 1)
  s <- summary(pp)
  expect_equal(unname(coef(pp)["theta0"]), 0.2, tolerance = 0.25)
  expect_equal(unname(coef(pp)["theta1"]), 0.75, tolerance = 0.08)
  expect_equal(unname(coef(pp)["lambda"]), 400, tolerance = 0.1)
  covered <- s$conf_low <= c(0.2, 0.75, 400) & s$conf_high >= c(0.2, 0.75, 400)
  expect_gte(sum(covered), 2)
  expect_lte(pp$ks$statistic, pp$ks$bound)
})

test_that("the instantaneous indices follow the inverse Gaussian formulas", {
  pp <- fit_pointprocess(make_ig(), order = 2)
  i <- pp$instant; l <- coef(pp)[["lambda"]]; mu <- i$mu / 1000
  expect_equal(i$sd / 1000, sqrt(mu^3 / l), tolerance = 1e-8)
  expect_equal(i$hr_mean, 60 * (1 / mu + 1 / l), tolerance = 1e-8)
  expect_equal(i$hr_sd, 60 * sqrt((2 * mu + l) / (mu * l^2)), tolerance = 1e-8)
  expect_true(all(pp$ks$z >= 0 & pp$ks$z <= 1))
})

test_that("burn_in makes models of different order comparable", {
  rr <- simulate_ipfm(duration = 300, seed = 1)
  a <- fit_pointprocess(rr, order = 2, burn_in = 6)
  b <- fit_pointprocess(rr, order = 6)
  expect_identical(nobs(a), nobs(b))
  expect_silent(cmp <- compare_fits(a = a, b = b))
  expect_equal(sum(cmp$weight), 1)
  expect_error(fit_pointprocess(rr, order = 4, burn_in = 2), "burn_in")
})

test_that("sliding windows track a change of state", {
  rr <- simulate_ipfm(duration = 400, seed = 2, modulation = function(t) ifelse(t > 200, 0.15, 0))
  pp <- fit_pointprocess(rr, order = 4, window = 90, step = 10)
  expect_s3_class(pp$windows, "data.frame")
  expect_named(pp$windows, c("time", paste0("theta", 0:4), "lambda"))
  i <- pp$instant
  expect_lt(mean(i$mu[i$time > 300]), mean(i$mu[i$time < 180]) * 0.92)
  expect_gt(mean(i$hr_mean[i$time > 300]), mean(i$hr_mean[i$time < 180]))
  expect_error(fit_pointprocess(rr, window = 1000), "longer")
})

test_that("fit_pointprocess handles minutes, numeric input and missing beats", {
  r <- clean_rri(simulate_rri(seed = 1))
  pp <- fit_pointprocess(r, order = 3)
  expect_identical(pp$time_unit, "min")
  expect_equal(max(pp$instant$time), max(r$time))
  expect_gt(min(pp$instant$time), min(r$time))
  num <- fit_pointprocess(simulate_ipfm(seed = 1)$RRi, order = 2)
  expect_s3_class(num, "pp_fit")
  rr <- simulate_ipfm(duration = 300, seed = 1); rr$RRi[50] <- NA
  pp_na <- fit_pointprocess(rr, order = 2)
  expect_identical(nobs(pp_na), nrow(rr) - 2L - 3L)   # the gap removes 3 rows
})

test_that("fit_pointprocess validates its inputs", {
  rr <- simulate_ipfm(duration = 300, seed = 1)
  expect_error(fit_pointprocess(rr, order = 0), "order")
  expect_error(fit_pointprocess(rr, order = 2.5), "whole")
  expect_error(fit_pointprocess(rr, order = 40), "order")
  expect_error(fit_pointprocess(rr, window = 5), "window")
  expect_error(fit_pointprocess(rr, step = 0), "step")
  expect_error(fit_pointprocess(as_rri(rep(800, 20)), order = 8), "Too few")
})

test_that("fit_pointprocess methods return what they promise", {
  pp <- fit_pointprocess(simulate_ipfm(duration = 300, seed = 1), order = 3)
  expect_named(coef(pp), c(paste0("theta", 0:3), "lambda"))
  expect_named(summary(pp), c("term", "estimate", "std_error", "conf_low", "conf_high"))
  ll <- logLik(pp)
  expect_identical(attr(ll, "df"), 5L)
  expect_equal(AIC(pp), -2 * as.numeric(ll) + 10)
  expect_output(print(pp), "KS statistic")
  expect_s3_class(plot(pp), "patchwork")
  for (w in c("rr", "hr", "ks")) expect_s3_class(plot(pp, which = w), "ggplot")
  expect_s3_class(plot(pp, which = c("rr", "hr")), "patchwork")
  expect_error(plot(pp, which = "foo"))
})
