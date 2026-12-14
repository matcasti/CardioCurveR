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
  rr <- suppressWarnings(clean_rri(simulate_rri(seed = 21, hf_share = c(0.7, 0.2))))
  b <- fit_band(rr)
  expect_equal(unname(b$coupling$base[["hf"]]), 0.7, tolerance = 0.1)
  expect_lt(b$coupling$pert[["hf"]], 0.4)
  flat <- suppressWarnings(clean_rri(simulate_rri(seed = 21, hf_share = 0.5)))
  bf <- fit_band(flat)
  expect_lt(abs(bf$coupling$base[["hf"]] - bf$coupling$pert[["hf"]]), 0.2)
})
