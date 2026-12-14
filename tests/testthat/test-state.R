step_data <- function(back = TRUE) {
  set.seed(1); t <- seq(0, 600, by = 0.8)
  x <- 800 + stats::rnorm(length(t), 0, 20)
  x + if (back) ifelse(t >= 300 & t <= 420, -250, ifelse(t > 420, -250 * exp(-(t - 420) / 10), 0))
      else ifelse(t >= 300, -250, 0)
}
t <- seq(0, 600, by = 0.8)

test_that("state_recovery finds a known return and censors a non-return", {
  r1 <- state_recovery(step_data(TRUE), time = t, rest_end = 300, challenge_end = 420, horizon = 120)
  expect_s3_class(r1, "state_recovery")
  expect_true(r1$returned)
  expect_gt(r1$T_rec, 10); expect_lt(r1$T_rec, 40)
  expect_equal(r1$D_max, 250, tolerance = 0.35)
  expect_equal(r1$delta, stats::qnorm(0.9995) * r1$rest_sd)
  r2 <- state_recovery(step_data(FALSE), time = t, rest_end = 300, challenge_end = 420, horizon = 120)
  expect_false(r2$returned); expect_true(r2$censored); expect_true(is.na(r2$T_rec))
})

test_that("state_recovery honours the dwell time and a fixed delta", {
  x <- c(rep(0, 10), rep(5, 5), 0, 5, 0, 0, 0, 0, 0)
  tt <- seq_along(x)
  r <- state_recovery(x, time = tt, rest_end = 10.5, challenge_end = 15, tau = 2, delta = 1)
  expect_equal(r$T_rec, 18 - 15)      # the single in-band sample at 16 is too short
  r0 <- state_recovery(x, time = tt, rest_end = 10.5, challenge_end = 15, tau = 0.5, delta = 1)
  expect_equal(r0$T_rec, 1)
})

test_that("state_recovery works on rri objects and SPARK fits", {
  rr <- as_rri(step_data(TRUE), time = t)
  expect_equal(state_recovery(rr, 300, 420)$T_rec,
               state_recovery(step_data(TRUE), time = t, rest_end = 300, challenge_end = 420)$T_rec)
  fit <- fit_spark(simulate_spark(600, seed = 3))
  r <- state_recovery(fit, rest_end = 200, challenge_end = 400)
  expect_s3_class(r, "state_recovery")
})

test_that("state_recovery validates input", {
  expect_error(state_recovery(1:5, rest_end = 1, challenge_end = 2), "time")
  expect_error(state_recovery(1:5, time = 5:1, rest_end = 1, challenge_end = 2), "increasing")
  expect_error(state_recovery(1:5, time = 1:5, rest_end = 3, challenge_end = 2), "before")
  expect_error(state_recovery(1:5, time = 1:5, rest_end = 1.5, challenge_end = 3), "two samples")
})

test_that("exact STATE results satisfy their defining equations", {
  p <- state_params()
  e <- state_exact(p)
  expect_equal(e$lambda_rest, p$k_S * p$a * p$b)
  Fm <- CardioCurveR:::.state_jacobian_A(p)
  S <- e$stationary_cov
  expect_equal(Fm %*% S + S %*% t(Fm) + p$sigma^2 * diag(2), matrix(0, 2, 2), tolerance = 1e-12)
  # critical forcing: drift + forcing has a double root (tangency) between 0 and a
  g <- function(S) CardioCurveR:::.state_drift(S, p) + e$critical_forcing
  expect_equal(min(g(seq(0, p$a, length.out = 20001))), 0, tolerance = 1e-6)
  expect_gt(e$mfpt, 0)
  expect_gt(state_exact(p, sigma = 0.08)$mfpt, e$mfpt)   # less noise, longer escape
  # delta: Monte Carlo quantile of the stationary distance
  set.seed(1)
  Z <- matrix(stats::rnorm(4e5), ncol = 2) %*% chol(S)
  expect_equal(stats::quantile(sqrt(rowSums(Z^2)), 0.999) * p$scale, e$delta,
               tolerance = 0.03, ignore_attr = TRUE)
  L <- state_landscape(p)
  expect_equal(L$drift, -numDeriv::grad(function(s) CardioCurveR:::.state_pot(s, p), L$S),
               tolerance = 1e-6)                       # drift = -U'(S)
  expect_equal(L$slope, numDeriv::grad(function(s) CardioCurveR:::.state_drift(s, p), L$S),
               tolerance = 1e-6)
})

test_that("simulate_state reproduces the qualitative STATE result", {
  sim <- simulate_state(100, seed = 5)
  expect_s3_class(sim, "state_sim")
  s <- summary(sim)
  expect_equal(nrow(s), 200)
  a <- s[s$system == "A", ]; b <- s[s$system == "B", ]
  expect_gt(mean(a$returned), 0.9)
  expect_gt(mean(b$transitioned), 0.7)
  expect_output(print(sim))
  expect_error(state_params(zz = 1), "Unknown")
  expect_error(state_params(a = 2, b = 1), "0 < a < b")
})
