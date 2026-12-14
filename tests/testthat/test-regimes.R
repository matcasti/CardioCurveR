# Regime detection: accuracy on series with known changes, edge cases and
# the way the result plugs into the rest of the package.

sim_steps <- function(seed, levels = c(800, 520, 700), dur = c(300, 200, 400),
                      phi = 0.6, sd = 25, sds = NULL) {
  set.seed(seed)
  rr <- unlist(lapply(seq_along(levels), function(i) {
    n <- round(dur[i] / (levels[i] / 1000))
    s <- if (is.null(sds)) sd else sds[i]
    levels[i] + as.numeric(stats::arima.sim(list(ar = phi), n, sd = s * sqrt(1 - phi^2)))
  }))
  as_rri(rr)
}

test_that("PELT finds two known changes within a few seconds", {
  for (s in 1:5) {
    r <- sim_steps(s)
    reg <- detect_regimes(r)
    expect_s3_class(reg, "rri_regimes")
    expect_length(reg$changepoints, 2L)
    expect_lt(max(abs(reg$changepoints - c(300, 500))), 6)
    expect_equal(reg$segments$mean_rr, c(800, 520, 700), tolerance = 0.03)
  }
})

test_that("binary segmentation and the hidden Markov model agree on clear steps", {
  r <- sim_steps(7)
  b <- detect_regimes(r, method = "binseg")
  h <- detect_regimes(r, method = "hmm")
  expect_length(b$changepoints, 2L)
  expect_length(h$changepoints, 2L)
  expect_lt(max(abs(b$changepoints - c(300, 500))), 6)
  expect_lt(max(abs(h$changepoints - c(300, 500))), 6)
  expect_equal(nrow(h$regimes), 3L)
  expect_true(all(c("mean", "sd", "ar", "transition", "loglik", "bic") %in% names(h$hmm)))
  expect_equal(unname(rowSums(h$hmm$transition)), rep(1, 3), tolerance = 1e-8)
})

test_that("a recording without changes keeps one segment", {
  for (s in 1:5) {
    r <- sim_steps(s, levels = 800, dur = 900)
    expect_length(detect_regimes(r)$changepoints, 0L)
    expect_length(detect_regimes(r, method = "binseg")$changepoints, 0L)
    h <- detect_regimes(r, method = "hmm")
    expect_length(h$changepoints, 0L)
    expect_equal(nrow(h$regimes), 1L)
  }
})

test_that("the autocorrelation factor prevents false changes", {
  r <- sim_steps(3, levels = 800, dur = 900, phi = 0.8)
  on <- detect_regimes(r)
  off <- detect_regimes(r, adjust_autocorrelation = FALSE)
  expect_gt(on$settings$autocorrelation_factor, 2)
  expect_equal(off$settings$autocorrelation_factor, 1)
  expect_gte(length(off$changepoints), length(on$changepoints))
  expect_gt(on$settings$penalty_value, off$settings$penalty_value)
})

test_that("a change in variability alone is found with change_in = 'meanvar' only", {
  r <- sim_steps(2, levels = c(800, 800), dur = c(400, 400), sds = c(12, 60))
  mv <- detect_regimes(r)
  expect_length(mv$changepoints, 1L)
  expect_lt(abs(mv$changepoints - 400), 15)
  expect_lte(length(detect_regimes(r, change_in = "mean")$changepoints), 2L)
})

test_that("a recurring level is grouped into the same regime", {
  r <- sim_steps(4, levels = c(800, 520, 800, 520), dur = c(200, 200, 200, 200))
  p <- detect_regimes(r, n_regimes = 2)
  expect_length(p$changepoints, 3L)
  expect_equal(as.character(p$segments$regime), c("R1", "R2", "R1", "R2"))
  expect_equal(p$regimes$n_segments, c(2L, 2L))
  expect_equal(sum(p$regimes$share), 1)
  h <- detect_regimes(r, method = "hmm")
  expect_equal(nrow(h$regimes), 2L)
  expect_equal(as.character(h$segments$regime), c("R1", "R2", "R1", "R2"))
  # Without n_regimes each segment is its own regime
  expect_equal(nrow(detect_regimes(r)$regimes), 4L)
})

test_that("regimes are numbered from the longest RR interval", {
  reg <- detect_regimes(sim_steps(1), n_regimes = 3)
  expect_true(all(diff(reg$regimes$mean_rr) < 0))
  expect_equal(levels(reg$data$regime), c("R1", "R2", "R3"))
})

test_that("heart rate and RR give the same changes on clear steps", {
  r <- sim_steps(5)
  expect_equal(detect_regimes(r, signal = "hr")$changepoints, detect_regimes(r)$changepoints,
               tolerance = 0.02)
})

test_that("the penalty, min_length and max_changes control the number of changes", {
  rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
  n_default <- length(detect_regimes(rr)$changepoints)
  expect_lte(length(detect_regimes(rr, penalty = 1e6)$changepoints), 0L)
  expect_gte(length(detect_regimes(rr, penalty = "aic")$changepoints), n_default)
  expect_lte(length(detect_regimes(rr, penalty = "bic")$changepoints),
             length(detect_regimes(rr, penalty = "aic")$changepoints))
  expect_lte(length(detect_regimes(rr, min_length = 180)$changepoints), n_default)
  expect_true(all(detect_regimes(rr, min_length = 120)$segments$duration_s >= 120))
  expect_true(all(detect_regimes(rr, method = "binseg", min_length = 120)$segments$duration_s >= 120))
  expect_true(all(detect_regimes(rr, method = "hmm", min_length = 120)$segments$duration_s >= 120))
  expect_length(detect_regimes(rr, method = "binseg", max_changes = 2)$changepoints, 2L)
  expect_length(detect_regimes(rr, method = "binseg", max_changes = 0)$changepoints, 0L)
  expect_equal(detect_regimes(rr, penalty = 50)$settings$penalty_value, 50)
  expect_equal(detect_regimes(rr, penalty = 50)$settings$penalty, "user")
})

test_that("the dataset is split into rest, exercise and recovery", {
  rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
  h <- detect_regimes(rr, method = "hmm", n_regimes = 3)
  seg <- h$segments
  expect_equal(as.character(seg$regime[1]), "R1")
  expect_equal(as.character(seg$regime[which.min(seg$mean_rr)]), "R3")
  expect_true(any(seg$start > 5 & seg$start < 7))
  expect_identical(h$settings$time_unit, "min")
})

test_that("the result tables are consistent", {
  rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
  reg <- detect_regimes(rr, n_regimes = 3)
  s <- reg$segments
  expect_named(s, c("segment", "regime", "start", "end", "duration_s", "n_beats", "mean_rr",
                    "sd_rr", "rmssd", "mean_hr"))
  expect_equal(sum(s$n_beats), sum(is.finite(rr$RRi)))
  expect_equal(s$start[-1], s$end[-nrow(s)])
  expect_equal(s$start[-1], reg$changepoints)
  expect_true(all(s$duration_s > 0))
  expect_equal(nrow(reg$data), nrow(rr))
  expect_true(all(c("segment", "regime", "level") %in% names(reg$data)))
  expect_s3_class(reg$data, "rri")
  expect_equal(as.numeric(tapply(reg$data$RRi, reg$data$segment, mean)), s$mean_rr)
  expect_equal(sum(reg$regimes$duration_s), sum(s$duration_s))
})

test_that("inputs: vectors, data frames, NA values and times", {
  r <- sim_steps(1)
  v <- detect_regimes(r$RRi)
  expect_equal(v$changepoints, detect_regimes(r)$changepoints)
  d <- detect_regimes(data.frame(time = r$time, RR = r$RRi))
  expect_equal(d$changepoints, v$changepoints)
  expect_equal(detect_regimes(r$RRi, time = r$time)$changepoints, v$changepoints)
  rna <- r; rna$RRi[c(5, 400, 900)] <- NA
  reg <- detect_regimes(rna)
  expect_length(reg$changepoints, 2L)
  expect_equal(nrow(reg$data), nrow(rna))
  expect_false(anyNA(reg$data$segment))
})

test_that("bad arguments give clear errors", {
  r <- sim_steps(1)
  expect_error(detect_regimes(r, method = "kmeans"), "should be one of")
  expect_error(detect_regimes(r, penalty = "foo"), "mbic")
  expect_error(detect_regimes(r, penalty = -1), "penalty")
  expect_error(detect_regimes(r, penalty = c("bic", "aic")), "mbic")
  expect_error(detect_regimes(r, min_length = 0), "min_length")
  expect_error(detect_regimes(r, n_regimes = 0), "n_regimes")
  expect_error(detect_regimes(r, max_changes = -1), "max_changes")
  expect_error(detect_regimes(r, adjust_autocorrelation = NA), "adjust_autocorrelation")
  expect_error(detect_regimes(c(800, 810, 790)), "At least 10")
  expect_error(detect_regimes(rep(NA_real_, 50)), "At least 10|non")
  expect_error(suppressMessages(detect_regimes(sim_cohort)), "several recordings")
  expect_warning(detect_regimes(r, method = "hmm", max_changes = 2), "binseg")
  expect_error(detect_regimes(r, penalty = "mbic", windw = 3), "unused argument")
})

test_that("short or flat recordings do not break", {
  short <- as_rri(rep(c(800, 810), 20))
  expect_warning(reg <- detect_regimes(short, min_length = 30), "no change")
  expect_equal(nrow(reg$segments), 1L)
  flat <- as_rri(rep(800, 200))
  expect_length(detect_regimes(flat)$changepoints, 0L)
  expect_length(detect_regimes(flat, method = "binseg")$changepoints, 0L)
  expect_equal(nrow(detect_regimes(flat, method = "hmm")$regimes), 1L)
  expect_equal(nrow(detect_regimes(sim_steps(1), n_regimes = 10)$regimes), 3L)
})

test_that("print, summary, plot and tidy_fit work", {
  rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
  reg <- detect_regimes(rr, n_regimes = 3)
  expect_output(print(reg), "PELT")
  expect_output(print(reg), "change")
  h <- detect_regimes(rr, method = "hmm")
  expect_output(print(h), "AR\\(1\\)")
  expect_output(print(summary(h)), "Transition")
  expect_output(print(summary(reg)), "Segments")
  p <- plot(reg)
  expect_s3_class(p, "ggplot")
  expect_silent(ggplot2::ggplot_build(p))
  expect_s3_class(plot(reg, y = "hr"), "ggplot")
  expect_s3_class(plot(detect_regimes(sim_steps(1, levels = 800, dur = 600))), "ggplot")
  expect_warning(plot(reg, colour = "red"), "colour")
  tb <- tidy_fit(reg)
  expect_equal(nrow(tb), nrow(reg$segments))
  expect_true(all(c("term", "regime", "estimate", "std_error", "conf_low", "conf_high") %in% names(tb)))
  expect_true(all(tb$conf_low < tb$estimate & tb$estimate < tb$conf_high))
  expect_gt(tidy_fit(reg, conf_level = 0.99)$conf_high[1], tb$conf_high[1])
})

test_that("segment_rri and hrv_metrics use the segments", {
  rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
  reg <- detect_regimes(rr, n_regimes = 3)
  sg <- segment_rri(rr, breaks = reg)
  expect_equal(as.character(sg$segment), as.character(reg$data$segment))
  rr_s <- as_rri(sim_RRi, time_unit = "s", column = "RRi_simulated", time = sim_RRi$time * 60)
  sg2 <- segment_rri(rr_s, breaks = reg)
  expect_equal(table(sg2$segment)[["S1"]], table(sg$segment)[["S1"]], tolerance = 1)
  h <- hrv_metrics(reg$data, by = "regime", domains = "time")
  expect_equal(nrow(h), 3L)
  expect_equal(h$mean_rr, reg$regimes$mean_rr, tolerance = 1e-6)
})

test_that("the C++ PELT matches a brute-force optimal partition", {
  set.seed(9)
  y <- c(rnorm(40, 0), rnorm(40, 3), rnorm(40, 0.5, 3))
  pen <- 3 * log(length(y)); m <- 5L
  cost <- function(s, t) { v <- y[(s + 1):t]; length(v) * log(max(mean((v - mean(v))^2), 1e-8)) }
  n <- length(y); F <- c(-pen, rep(Inf, n)); last <- integer(n + 1)
  for (t in m:n) for (s in c(0, m:(t - m))) if (s == 0 || s >= m) {
    if (t - s < max(m, 3)) next
    v <- F[s + 1] + cost(s, t) + pen
    if (v < F[t + 1]) { F[t + 1] <- v; last[t + 1] <- s }
  }
  cps <- integer(); t <- n
  while (t > 0) { s <- last[t + 1]; if (s > 0) cps <- c(s, cps); t <- s }
  tb <- 0:n  # one second per beat, so min_length = m seconds
  expect_equal(CardioCurveR:::regimes_pelt_cpp(y, tb, m, 3L, pen, 1L, 1, 1e-8), cps)
  sig2 <- 1
  expect_equal(CardioCurveR:::regimes_pelt_cpp(y - mean(y), tb, m, 3L, pen, 0L, sig2, 1e-8)[1:2], c(40L, 80L))
})

test_that("the Viterbi path matches the most likely state of well separated data", {
  set.seed(2)
  y <- c(rnorm(50, 0), rnorm(50, 6))
  lb <- cbind(dnorm(y, 0, log = TRUE), dnorm(y, 6, log = TRUE))
  A <- log(matrix(c(0.99, 0.01, 0.01, 0.99), 2))
  path <- CardioCurveR:::regimes_viterbi_cpp(lb, A, log(c(0.5, 0.5)))
  expect_equal(path, rep(1:2, each = 50))
  fb <- CardioCurveR:::regimes_hmm_fb_cpp(lb, A, log(c(0.5, 0.5)))
  expect_equal(rowSums(fb$gamma), rep(1, 100), tolerance = 1e-10)
  expect_equal(max.col(fb$gamma), path)
  expect_equal(sum(fb$xi), 99, tolerance = 1e-8)
})

test_that("the exact 1-D k-means groups ordered values", {
  cl <- CardioCurveR:::.kmeans_1d(c(10, 1, 11, 2, 30), c(1, 1, 1, 1, 1), 3L)
  expect_equal(cl[c(2, 4)], c(cl[2], cl[2]))
  expect_equal(cl[1], cl[3])
  expect_length(unique(cl), 3L)
})

test_that("the hidden Markov states carry the regime labels", {
  rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
  h <- detect_regimes(rr, method = "hmm", n_regimes = 3)
  A <- h$hmm$transition
  expect_identical(rownames(A), levels(h$regimes$regime)[seq_len(nrow(A))])
  expect_identical(colnames(A), rownames(A))
  expect_equal(unname(rowSums(A)), rep(1, nrow(A)), tolerance = 1e-8)
  # the means follow the regimes: R1 has the longest RR
  expect_true(all(diff(h$hmm$mean[h$regimes$regime]) < 0))
  expect_false(h$hmm$chosen_by_bic)
  expect_match(methods_text(h)$text, "set to 3")
  auto <- detect_regimes(rr, method = "hmm")
  expect_true(auto$hmm$chosen_by_bic)
  expect_match(methods_text(auto)$text, "chosen by BIC among 1, 2, 3, 4")
  expect_output(print(summary(h)), "rows: from")
})

test_that("an uncleaned series with artifacts gets a hint", {
  r <- as_rri(sim_RRi, time_unit = "min")
  expect_message(detect_regimes(r), "Clean the series first")
  expect_no_message(detect_regimes(clean_rri(r)))
})
