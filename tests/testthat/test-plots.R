is_plot <- function(p) inherits(p, "ggplot") || inherits(p, "patchwork")
draw <- function(expr) { grDevices::pdf(NULL); on.exit(grDevices::dev.off()); force(expr) }

test_that("every plot method returns a modifiable plot", {
  r <- suppressWarnings(clean_rri(as_rri(sim_RRi, time_unit = "min")))
  fit <- estimate_RRi_curve(sim_RRi$time, sim_RRi$RRi_simulated)
  plots <- draw(list(
    plot(r), plot(r, y = "hr"), plot(psd_rri(r)), plot(psd_rri(r), log = TRUE),
    plot(cwt_rri(r)), plot_poincare(r), plot(fit), plot(fit, which = "histogram"),
    plot(suppressWarnings(fit_band(fit))), plot(simulate_state(5, seed = 1)),
    plot(state_recovery(r, rest_end = 200, challenge_end = 600))))
  expect_true(all(vapply(plots, is_plot, logical(1))))
  expect_visible(plot(r))
  expect_silent(draw(print(plot(fit))))
  expect_s3_class(draw(plot(fit, which = "fit")) + ggplot2::theme_bw(), "ggplot")
  expect_true(is_plot(draw(plot(fit)) & ggplot2::theme_classic()))
})

test_that("colours and theme can be set globally", {
  old <- options(CardioCurveR.colors = c(fit = "black"),
                 CardioCurveR.theme = ggplot2::theme_classic())
  on.exit(options(old))
  expect_equal(cardio_colors()[["fit"]], "black")
  p <- draw(plot(as_rri(sim_rr(100))))
  expect_equal(p$theme, ggplot2::theme_classic(), ignore_attr = TRUE)
})

test_that("spectrum plot is cropped to max_freq", {
  r <- suppressWarnings(clean_rri(as_rri(sim_RRi, time_unit = "min")))
  psd <- psd_rri(r)
  expect_lte(max(draw(plot(psd))$data$freq), 0.5)
  expect_lte(max(draw(plot(psd, max_freq = 0.2))$data$freq), 0.2)
  expect_equal(max(draw(plot(psd, max_freq = Inf))$data$freq), max(psd$freq))
})
