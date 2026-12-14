band_truth <- c(alpha = 850, beta = -350, c = 0.8, lambda = -3, phi = -1.5, tau = 5,
                delta = 3, alpha_s = 40, f_s = -0.6, c_s = 0.9)
sim_band <- function(seed = 3) {
  set.seed(seed); tt <- seq(0, 15, length.out = 1200)
  ps <- CardioCurveR:::.band_split(band_truth)
  y <- CardioCurveR:::.dl_eval(tt, ps$m) + stats::rnorm(length(tt)) * CardioCurveR:::.dl_eval(tt, ps$s)
  data.frame(time = tt * 60, RRi = y)
}

test_that("the BAND gradient is exact", {
  d <- sim_band(); tt <- d$time / 60
  g <- CardioCurveR:::.band_grad(band_truth, tt, d$RRi)
  gn <- numDeriv::grad(CardioCurveR:::.band_nll, band_truth, t = tt, y = d$RRi)
  expect_equal(unname(g), gn, tolerance = 1e-6)
})

test_that("fit_band recovers mean and SDNN parameters", {
  fit <- fit_band(sim_band())
  expect_s3_class(fit, "band_fit")
  est <- coef(fit)
  se <- sqrt(diag(vcov(fit)))
  expect_true(all(abs(est - band_truth) < 4 * se))
  expect_equal(fit$convergence, 0)
  expect_output(print(fit))
  expect_output(print(summary(fit)))
  p <- predict(fit, c(0, 5, 10))
  expect_equal(nrow(p), 3)
  sh <- p[, names(fit$bands)]
  expect_equal(rowSums(sh), rep(1, 3), tolerance = 1e-8)
  expect_true(fit$coupling$c_c >= 0 && fit$coupling$c_c <= 1)
})

test_that("fit_band reuses an RRi_fit and warns on short recordings", {
  dl <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
  f <- suppressWarnings(fit_band(dl))
  expect_equal(f$data$time, dl$data$time)
  expect_error(suppressWarnings(fit_band(as_rri(rep(800, 20)))), "50")
  expect_warning(fit_band(dl, bands = hrv_bands(vlf = c(0.001, 0.04))), "cone of influence")
})

test_that("band_stan_data matches the Stan data block", {
  d <- band_stan_data(as_rri(sim_RRi, time_unit = "min"), n_sin = 10)
  expect_named(d, c("N", "t", "RR", "N_sin", "freqs", "tau_mu", "delta_mu", "lambda_mu", "phi_mu"))
  expect_equal(d$N, length(d$t))
  expect_length(d$freqs, 3)
  expect_true(all(c(d$tau_mu, d$delta_mu, d$lambda_mu, d$phi_mu) > 0))
  expect_true(file.exists(system.file("stan", "band.stan", package = "CardioCurveR")))
  expect_error(band_stan_data(sim_RRi, bands = hrv_bands(vlf = NULL)), "three")
})

test_that("BAND band shares are proper shares and warn when extrapolated", {
  rr <- suppressWarnings(clean_rri(simulate_rri(seed = 5)))
  b <- fit_band(rr)
  sh <- b$shares[b$shares$used, grep("^observed_", names(b$shares))]
  expect_equal(unname(rowSums(sh)), rep(1, nrow(sh)), tolerance = 1e-10)
  expect_true(all(unlist(b$coupling[c("base", "pert")]) > -0.05))
  short <- window_rri(rr, 4.5, 9)
  expect_warning(expect_warning(fit_band(short, bands = hrv_bands()), "extrapolated|cone of influence"),
                 "may not be reliable")
})
