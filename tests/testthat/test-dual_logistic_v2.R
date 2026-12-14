sim_dl <- function(seed = 1, sd = 25, n = 400) {
  set.seed(seed)
  t <- seq(0, 20, length.out = n)
  list(t = t, y = dual_logistic(t, dl_truth) + stats::rnorm(n, 0, sd))
}

test_that("the analytic Jacobian matches numerical derivatives", {
  t <- seq(0, 20, length.out = 50)
  J <- CardioCurveR:::.dl_jacobian(t, dl_truth)
  Jn <- numDeriv::jacobian(function(p) CardioCurveR:::.dl_eval(t, stats::setNames(p, names(dl_truth))),
                           dl_truth)
  expect_equal(unname(J), Jn, tolerance = 1e-6)
})

test_that("estimate_RRi_curve recovers the true parameters (both losses)", {
  d <- sim_dl()
  for (loss in c("huber", "l2")) {
    fit <- estimate_RRi_curve(d$t, d$y, loss = loss)
    expect_equal(unname(unlist(fit$parameters)), unname(dl_truth), tolerance = 0.1, info = loss)
    expect_equal(fit$convergence, 0)
    expect_true(all(is.finite(diag(fit$vcov))))
  }
})

test_that("multistart is at least as good as a single start", {
  d <- sim_dl(seed = 4)
  one <- estimate_RRi_curve(d$t, d$y, n_starts = 1)
  many <- estimate_RRi_curve(d$t, d$y, n_starts = 10)
  expect_lte(many$objective_value, one$objective_value + 1e-6)
})

test_that("estimate_RRi_curve accepts rri objects and data frames", {
  fit1 <- estimate_RRi_curve(sim_RRi$time, sim_RRi$RRi_simulated)
  fit2 <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
  expect_equal(fit1$parameters, fit2$parameters, tolerance = 1e-3)
})

test_that("RRi_fit methods are consistent", {
  d <- sim_dl()
  fit <- estimate_RRi_curve(d$t, d$y)
  expect_equal(coef(fit), unlist(fit$parameters))
  expect_equal(nobs(fit), length(d$y))
  expect_equal(fitted(fit) + residuals(fit), d$y)
  ci <- confint(fit)
  expect_true(all(ci[, 1] < coef(fit) & coef(fit) < ci[, 2]))
  p <- predict(fit, newdata = c(0, 6, 20), se.fit = TRUE)
  expect_equal(nrow(p), 3)
  expect_true(all(p$se.fit > 0))
  s <- summary(fit)
  expect_gt(s$R_squared, 0.8)
  expect_output(print(s))
})

test_that("Wald intervals have roughly nominal coverage", {
  skip_on_cran()
  hits <- vapply(1:25, function(i) {
    d <- sim_dl(seed = 100 + i)
    ci <- confint(estimate_RRi_curve(d$t, d$y, n_starts = 3))
    ci["tau", 1] <= 6 && 6 <= ci["tau", 2]
  }, logical(1))
  expect_gte(mean(hits), 0.7)
})

test_that("dual_logistic_features are coherent with the parameters", {
  d <- sim_dl()
  fit <- estimate_RRi_curve(d$t, d$y)
  f <- dual_logistic_features(fit)
  p <- fit$parameters
  expect_equal(f$baseline_rr, dual_logistic(0, unlist(p)), tolerance = 1e-3)
  expect_lt(f$nadir_rr, f$baseline_rr)
  expect_gt(f$nadir_time, p[["tau"]])
  expect_equal(f$max_drop_rate, -p[["beta"]] * p[["lambda"]] / 4)
  expect_true(f$recovery_fraction > 0 && f$recovery_fraction < 1.5)
})

test_that("bootstrap (pairs and block) returns one row per replicate", {
  d <- sim_dl()
  fit <- estimate_RRi_curve(d$t, d$y)
  for (type in c("pairs", "block")) {
    b <- boot_RRi_parameters(fit, nboot = 5, type = type)
    expect_s3_class(b, "boot_RRi_fit")
    expect_equal(nrow(b), 5)
    expect_true(all(c("alpha", "tau", "nboot") %in% names(b)))
  }
})

test_that("estimate_RRi_curve validates its input", {
  expect_error(estimate_RRi_curve("a", 1:3))
  expect_error(estimate_RRi_curve(1:3, 1:4))
  expect_error(estimate_RRi_curve(1:10, 1:10, huber_delta = -1))
  expect_error(estimate_RRi_curve(1:10, 1:10, start_params = c(a = 1)))
})
