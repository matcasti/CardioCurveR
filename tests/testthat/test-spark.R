sp <- simulate_spark(600, seed = 11)

test_that("simulate_spark produces an rri with the true drives", {
  expect_s3_class(sp, "rri")
  expect_true(all(c("x_p", "x_s") %in% names(sp)))
  expect_type(attr(sp, "truth"), "list")
  expect_true(all(sp$RRi > 0))
})

test_that("the C++ filter equals the R reference filter", {
  dy <- sp$RRi / 1000
  ctrl <- spark_control()
  ll_cpp <- CardioCurveR:::.spark_ll_fun(dy, 2, ctrl, "cpp")
  ll_r <- CardioCurveR:::.spark_ll_fun(dy, 2, ctrl, "r")
  a <- ll_cpp(0.25, 0.006, 0.02); b <- ll_r(0.25, 0.006, 0.02)
  expect_equal(a, b[names(a)], tolerance = 1e-10)
  full <- CardioCurveR:::spark_gls_cpp(dy, 0.25, 0.006, 2, 0.02, ctrl$jump_threshold,
                                       ctrl$jump_power, ctrl$lik_gate_max, TRUE)
  expect_equal(full$X_p, unname(b$states[, "X_p"]), tolerance = 1e-10)
  expect_equal(full$X_s, unname(b$states[, "X_s"]), tolerance = 1e-10)
  expect_equal(full$X_p_var, unname(b$states[, "X_p_var"]), tolerance = 1e-10)
  expect_equal(full$implied_rr, b$implied_rr, tolerance = 1e-10)
  expect_equal(full$std_innov, b$std_innov, tolerance = 1e-10)
})

test_that("fit_spark recovers the drives and both engines agree", {
  fit <- fit_spark(sp)
  expect_s3_class(fit, "spark_fit")
  s <- spark_states(fit)
  expect_gt(stats::cor(s$x_p, sp$x_p[seq_len(nrow(s))]), 0.6)
  expect_true(all(s$x_p_lower <= s$x_p & s$x_p <= s$x_p_upper))
  fit_r <- fit_spark(sp, engine = "r")
  expect_equal(coef(fit), coef(fit_r), tolerance = 1e-4)
  expect_output(print(fit))
  expect_output(print(summary(fit)))
  dg <- spark_diagnostics(fit)
  expect_gt(dg$ks_p_value %||% dg$ks$p.value, 0.01)
})

test_that("SPARK priors and controls validate", {
  expect_output(print(spark_priors()))
  expect_output(print(spark_control()))
  expect_error(spark_priors(tau_p_bounds = c(6, 3)))
  expect_error(fit_spark(as_rri(rep(800, 20))), "50")
})
