test_that("simulate_rri follows the dual-logistic mean and BAND SDNN", {
  rr <- simulate_rri(seed = 4, artifacts = 0)
  expect_s3_class(rr, "rri")
  expect_equal(attr(rr, "time_unit"), "min")
  tr <- attr(rr, "truth")
  expect_equal(rr$RRi_mean, dual_logistic(rr$time, tr$params), tolerance = 1e-8)
  expect_equal(diff(rr$time), rr$RRi[-nrow(rr)] / 60000, tolerance = 1e-10)
  rest <- rr$time < 4
  expect_equal(sd(rr$RRi[rest] - rr$RRi_mean[rest]), 40, tolerance = 0.2)
  expect_false(any(rr$true_artifact))
})

test_that("planted artifacts are found by clean_rri", {
  rr <- simulate_rri(seed = 8, artifacts = 0.02)
  expect_gt(sum(rr$true_artifact), 10)
  cr <- suppressWarnings(clean_rri(rr))
  hit <- mean(cr$artifact[rr$true_artifact])
  expect_gt(hit, 0.9)
  expect_lt(mean(cr$artifact[!rr$true_artifact]), 0.01)
})

test_that("simulate_rri is reproducible and validates input", {
  expect_identical(simulate_rri(5, seed = 1), simulate_rri(5, seed = 1))
  expect_error(simulate_rri(duration = 0))
  expect_error(simulate_rri(sd_params = c(alpha_s = 40, f_s = 1.2, c_s = 1)), "f_s")
  expect_error(simulate_rri(sd_params = c(alpha_s = 40)), "sd_params")
  expect_error(simulate_rri(params = c(alpha = 1)))
})

test_that("the HF share can follow the exercise and BAND recovers it", {
  expect_error(simulate_rri(hf_share = c(0.2, 1.5)), "hf_share")
  expect_error(simulate_rri(hf_share = 1:3 / 4), "hf_share")
  # The earlier generator puts all slow variance in the LF band
  rr <- suppressWarnings(clean_rri(simulate_rri(seed = 21, hf_share = c(0.7, 0.2),
                                                engine = "gaussian")))
  b <- fit_band(rr)
  expect_equal(unname(b$coupling$base[["hf"]]), 0.7, tolerance = 0.1)
  expect_lt(b$coupling$pert[["hf"]], 0.4)
  # SPARK also puts some in VLF, so HF is a larger share of LF + HF
  sp <- fit_band(suppressWarnings(clean_rri(simulate_rri(seed = 21, hf_share = c(0.7, 0.2)))))
  expect_gt(sp$coupling$base[["hf"]], 0.6)
  expect_gt(sp$coupling$base[["hf"]] - sp$coupling$pert[["hf"]], 0.25)
  flat <- suppressWarnings(clean_rri(simulate_rri(seed = 21, hf_share = 0.5)))
  bf <- fit_band(flat)
  expect_lt(abs(bf$coupling$base[["hf"]] - bf$coupling$pert[["hf"]]), 0.2)
})

test_that("the SPARK engine fires the beats from two autonomic drives", {
  rr <- simulate_rri(10, seed = 3, artifacts = 0)
  expect_identical(attr(rr, "truth")$engine, "spark")
  expect_true(all(c("x_p", "x_s") %in% names(rr)))
  expect_false(anyNA(rr$x_p) || anyNA(rr$x_s))
  # vagal-like drive falls and sympathetic-like drive rises during exercise
  rest <- rr$time < 4; ex <- rr$time > 6.5 & rr$time < 8.5
  expect_lt(mean(rr$x_p[ex]), mean(rr$x_p[rest]))
  expect_gt(mean(rr$x_s[ex]), mean(rr$x_s[rest]))
  expect_lt(abs(mean(rr$RRi[rest]) - 800), 40)
  # the SPARK settings are kept with the truth
  expect_equal(attr(simulate_rri(2, seed = 1, spark = list(vagal = 0.6)), "truth")$spark$vagal, 0.6)
  g <- simulate_rri(5, seed = 1, engine = "gaussian")
  expect_false("x_p" %in% names(g))
  expect_identical(attr(g, "truth")$engine, "gaussian")
  expect_error(simulate_rri(spark = list(vagall = 1)), "vagall")
  expect_error(simulate_rri(spark = list(0.5)), "named list")
  expect_error(simulate_rri(spark = 0.5), "named list")
  expect_error(simulate_rri(spark = list(h = 1)), "h")
  expect_error(simulate_rri(params = c(alpha = 400, beta = -300, c = 0.8, lambda = -3,
                                       phi = -2, tau = 6, delta = 3)), "250 ms")
  expect_error(simulate_rri(engine = "ou"))
})

test_that("the example datasets are SPARK recordings ready to use", {
  expect_named(sim_RRi, c("time", "RRi_simulated"))
  expect_gt(nrow(sim_RRi), 1500)
  expect_false(is.unsorted(sim_RRi$time, strictly = TRUE))
  expect_lt(max(sim_RRi$time), 20.1)
  rr <- suppressWarnings(clean_rri(as_rri(sim_RRi, time_unit = "min")))
  expect_lt(mean(rr$artifact), 0.05)
  fit <- estimate_RRi_curve(rr)
  expect_lt(abs(coef(fit)[["tau"]] - 6), 0.5)

  expect_named(sim_cohort, c("id", "participant", "group", "session", "age", "time", "RRi"))
  expect_identical(length(unique(sim_cohort$id)), 20L)
  expect_identical(levels(sim_cohort$group), c("Control", "Training"))
  expect_identical(levels(sim_cohort$session), c("pre", "post"))
  per <- tapply(sim_cohort$time, sim_cohort$id, max)
  expect_true(all(per > 850 & per < 905))   # 15 minutes, in seconds
  design <- unique(sim_cohort[c("id", "participant", "group", "session", "age")])
  expect_identical(nrow(design), 20L)
})
