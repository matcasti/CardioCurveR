test_that("hrv_time matches hand calculations", {
  rr <- c(800, 810, 790, 850, 780, 800)
  h <- hrv_time(rr)
  d <- diff(rr)
  expect_equal(h$n_beats, 6)
  expect_equal(h$mean_rr, mean(rr))
  expect_equal(h$sdnn, stats::sd(rr))
  expect_equal(h$rmssd, sqrt(mean(d^2)))
  expect_equal(h$nn50, sum(abs(d) > 50))
  expect_equal(h$pnn20, 100 * mean(abs(d) > 20))
  expect_equal(h$mean_hr, mean(60000 / rr))
  expect_error(hrv_time(c(800, 810)), "At least 3")
})

test_that("successive differences skip gaps left by missing beats", {
  rr <- c(800, 810, NA, 900, 905)
  h <- hrv_time(rr)
  expect_equal(h$n_beats, 4)
  expect_equal(h$rmssd, sqrt(mean(c(10, 5)^2)))
})

test_that("nonlinear indices behave as theory predicts", {
  set.seed(10)
  white <- 800 + stats::rnorm(3000, 0, 30)
  brown <- 800 + cumsum(stats::rnorm(3000, 0, 3))
  nw <- hrv_nonlinear(white); nb <- hrv_nonlinear(brown)
  expect_equal(nw$dfa_alpha1, 0.5, tolerance = 0.25)
  expect_equal(nb$dfa_alpha2, 1.5, tolerance = 0.2)
  expect_gt(nw$sampen, 1.8)
  expect_lt(nb$sampen, nw$sampen)
  # SD1 and SD2 from their definitions
  x <- white[-length(white)]; y <- white[-1]
  expect_equal(nw$sd1, stats::sd((y - x) / sqrt(2)), tolerance = 1e-8)
  expect_equal(nw$sd2, stats::sd((y + x) / sqrt(2)), tolerance = 1e-3)
  expect_equal(nw$sd1, 30, tolerance = 0.1)  # SD1 = sd(diff) / sqrt(2) = sigma for white noise
})

test_that("sample entropy is exact on a periodic series", {
  x <- rep(c(800, 820, 840), 100)
  expect_equal(hrv_nonlinear(x)$sampen, 0, tolerance = 1e-12)
})

test_that("hrv_metrics combines domains and hrv_windowed slides", {
  r <- as_rri(sim_rr(900))
  m <- hrv_metrics(r)
  expect_equal(nrow(m), 1)
  expect_true(all(c("rmssd", "hf_power", "sampen") %in% names(m)))
  expect_equal(ncol(hrv_metrics(r, domains = "time")), ncol(hrv_time(r)))
  w <- hrv_windowed(r, window = 120, step = 60)
  expect_true(all(c("start", "end", "mid", "rmssd") %in% names(w)))
  expect_equal(diff(w$start)[1], 60)
  expect_equal(w$end - w$start, rep(120, nrow(w)))
})
