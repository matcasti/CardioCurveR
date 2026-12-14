test_that("detrend_rri removes a slow trend", {
  r <- as_rri(800 + seq(0, 200, length.out = 600) + 10 * sin(1:600))
  for (m in c("smoothness_priors", "polynomial", "loess")) {
    d <- detrend_rri(r, method = m)
    expect_true("trend" %in% names(d), info = m)
    expect_lt(abs(stats::coef(stats::lm(d$RRi ~ d$time))[2]), 0.05)
  }
})

test_that("resample_rri gives an even grid at fs", {
  r <- as_rri(sim_rr(300))
  s <- resample_rri(r, fs = 4)
  expect_equal(unique(round(diff(s$time), 10)), 0.25)
  expect_equal(attr(s, "fs"), 4)
  expect_equal(range(s$RRi), range(r$RRi), tolerance = 0.2)
})

test_that("window_rri and segment_rri cut by time", {
  r <- as_rri(rep(1000, 100))
  w <- window_rri(r, 10, 20)
  expect_true(all(w$time >= 10 & w$time <= 20))
  s <- segment_rri(r, breaks = c(0, 50, 100), labels = c("rest", "task"))
  expect_equal(sort(unique(as.character(s$segment))), c("rest", "task"))
})

test_that("filter_signal supports low, high, band-pass and band-stop", {
  tt <- 1:2000
  slow <- sin(2 * pi * 0.01 * tt); fast <- sin(2 * pi * 0.3 * tt)
  x <- slow + fast
  mid <- 200:1800
  lo <- filter_signal(x, W = 0.1, abs = 0)
  expect_lt(stats::sd(lo[mid] - slow[mid]), 0.05)
  hi <- filter_signal(x, W = 0.1, abs = 0, type = "high")
  expect_lt(stats::sd(hi[mid] - fast[mid]), 0.05)
  bp <- filter_signal(x, W = c(0.4, 0.8), abs = 0, type = "pass")
  expect_lt(stats::sd(bp[mid] - fast[mid]), 0.05)
  bs <- filter_signal(x, W = c(0.4, 0.8), abs = 0, type = "stop")
  expect_lt(stats::sd(bs[mid] - slow[mid]), 0.05)
  expect_true(all(is.na(filter_signal(x, abs = 5)[c(1:5, 1996:2000)])))
  expect_error(filter_signal(x, W = 0.4, type = "pass"), "two")
  expect_error(filter_signal(x, W = 1.2), "normalized")
  expect_error(filter_signal(c(1, NA, 3, 4)), "missing")
  expect_warning(out <- filter_signal(1:6, abs = 3), "trims")
  expect_true(all(is.na(out)))
})
