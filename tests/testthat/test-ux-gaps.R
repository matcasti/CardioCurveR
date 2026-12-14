# Checks added after the second review of how the package is used.

rec <- function() as_rri(sim_RRi, time_unit = "min")

test_that("estimate_RRi_curve warns when the recording lacks a rest period", {
  r <- rec()
  late <- r[r$time > 6.5, ]
  expect_warning(f <- estimate_RRi_curve(late), "rest period")
  expect_true(any(grepl("rest period", f$diagnostics)))
  expect_output(print(f), "Check:")
})

test_that("estimate_RRi_curve warns when the recording lacks a recovery", {
  r <- rec()
  early <- r[r$time < 9.5, ]
  expect_warning(f <- estimate_RRi_curve(early), "recovery")
  expect_output(print(summary(f)), "Check:")
})

test_that("a complete recording gives no diagnostics", {
  expect_silent(f <- estimate_RRi_curve(rec()))
  expect_identical(f$diagnostics, character())
  expect_false(any(grepl("Check:", capture.output(print(f)))))
})

test_that("parameters at a bound are reported", {
  expect_warning(f <- estimate_RRi_curve(rec(), upper_lim = c(alpha = 700, beta = -10, c = 2,
                                                              lambda = -0.1, phi = -0.1,
                                                              tau = 20, delta = 20)),
                 "ended at a bound")
  expect_true(any(grepl("bound", f$diagnostics)))
})

test_that(".dl_diagnostics flags each problem on its own", {
  t <- seq(0, 10, by = 0.01)
  p <- c(alpha = 800, beta = -300, c = 0.8, lambda = -3, phi = -2, tau = 4, delta = 3)
  lo <- c(alpha = 300, beta = -750, c = 0.1, lambda = -10, phi = -10, tau = 0, delta = 0)
  up <- c(alpha = 2000, beta = -10, c = 2, lambda = -0.1, phi = -0.1, tau = 10, delta = 10)
  expect_length(CardioCurveR:::.dl_diagnostics(t, p, lo, up), 0L)
  p2 <- p; p2["c"] <- 2
  expect_match(CardioCurveR:::.dl_diagnostics(t, p2, lo, up), "^c ended at a bound")
  expect_length(CardioCurveR:::.dl_diagnostics(t, p2, lo, up, bounded = FALSE), 0L)
  p3 <- p; p3["tau"] <- 0.1
  expect_match(CardioCurveR:::.dl_diagnostics(t, p3, lo, up), "rest period")
  p4 <- p; p4["delta"] <- 5.9
  expect_match(CardioCurveR:::.dl_diagnostics(t, p4, lo, up), "recovery")
})

test_that("the bootstrap does not repeat the diagnostics warnings", {
  r <- rec()
  late <- r[r$time > 6.5, ]
  f <- suppressWarnings(estimate_RRi_curve(late))
  expect_silent(b <- boot_RRi_parameters(f, nboot = 3))
})

test_that("state_recovery takes its windows from the dual-logistic fit", {
  r <- rec()
  expect_message(s <- state_recovery(r), "rest_end = 3[0-9]{2} s")
  f <- estimate_RRi_curve(r)
  expect_message(s2 <- state_recovery(f), "tau")
  expect_equal(s$delta, s2$delta)
  w <- attr(s, "window")
  expect_equal(unname(w[["rest_end"]]), unname(f$parameters[["tau"]] * 60))
  expect_error(state_recovery(r, rest_end = 300), "both `rest_end` and `challenge_end`")
  expect_error(state_recovery(r, challenge_end = 500), "both")
  expect_silent(state_recovery(r, rest_end = 360, challenge_end = 540))
})

test_that("state_recovery on a SPARK fit asks for the windows", {
  fit <- fit_spark(simulate_spark(120, seed = 1), control = spark_control(maxit = 50))
  expect_error(state_recovery(fit), "give `rest_end` and `challenge_end`")
})

test_that("as_rri reads units written in column names", {
  d <- data.frame(`RR (s)` = c(0.80, 0.81, 0.79), check.names = FALSE)
  expect_equal(as_rri(d)$RRi, c(800, 810, 790))
  d <- data.frame(rr_ms = c(800, 810, 790))
  expect_equal(as_rri(d)$RRi, c(800, 810, 790))
  d <- data.frame(`HR [bpm]` = c(75, 80), check.names = FALSE)
  expect_equal(as_rri(d, column = "HR [bpm]")$RRi, c(800, 750))
  d <- data.frame(time_min = c(0, 0.0133, 0.0268), rr = c(800, 810, 790))
  r <- as_rri(d)
  expect_identical(attr(r, "time_unit"), "min")
  expect_equal(r$time, d$time_min)
  expect_false("time_min" %in% names(r))
  d <- data.frame(`Time (s)` = c(0, 0.8, 1.61), rr = c(800, 810, 790), check.names = FALSE)
  expect_identical(attr(as_rri(d), "time_unit"), "s")
  d <- data.frame(t_ms = c(0, 800, 1610), rr = c(800, 810, 790))
  expect_equal(as_rri(d)$time, c(0, 0.8, 1.61))
  d <- data.frame(elapsed_sec = c(0, 0.8, 1.61), ibi = c(800, 810, 790))
  r <- as_rri(d)
  expect_equal(r$time, d$elapsed_sec)
  expect_equal(r$RRi, d$ibi)
})

test_that("as_rri recognises beat times in minutes or milliseconds", {
  p <- sim_cohort[sim_cohort$id == "P01_pre", c("time", "RRi")]
  expect_silent(r <- as_rri(p))
  expect_identical(attr(r, "time_unit"), "s")
  p_min <- transform(p, time = time / 60)
  expect_message(r <- as_rri(p_min), "minutes")
  expect_identical(attr(r, "time_unit"), "min")
  p_ms <- transform(p, time = time * 1000)
  expect_message(r <- as_rri(p_ms), "milliseconds")
  expect_equal(r$time, p$time)
  # An explicit unit turns the check off
  expect_silent(r <- as_rri(p_min, time_unit = "s"))
  expect_identical(attr(r, "time_unit"), "s")
  # Too few beats to judge
  expect_silent(as_rri(c(800, 810), time = c(0, 0.8)))
  expect_message(as_rri(sim_RRi), "minutes")
})

test_that("fit_cohort reads a long table with times in minutes", {
  d <- sim_cohort[sim_cohort$id %in% c("P01_post", "P06_post"), c("id", "time", "RRi")]
  in_s <- fit_cohort(d, id = "id")
  in_min <- suppressMessages(fit_cohort(transform(d, time = time / 60), id = "id"))
  expect_equal(in_min$parameters$tau, in_s$parameters$tau, tolerance = 1e-3)
  expect_gt(min(in_min$parameters$tau), 2)
})

test_that("misspelled arguments that would be ignored give a warning", {
  f <- estimate_RRi_curve(rec())
  expect_warning(tidy_fit(f, conf.level = 0.9), "did you mean `conf_level`")
  expect_warning(plot(rec(), colour = "red"), "`colour`")
  expect_warning(state_recovery(rec(), rest_end = 360, challenge_end = 540, horizn = 60),
                 "did you mean `horizon`")
  expect_warning(summary(fit_hrr(rec()), digits = 2), "`digits`")
  expect_silent(tidy_fit(f, conf_level = 0.9))
  expect_silent(plot(rec(), "hr"))
})
