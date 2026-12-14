test_that("detect_artifacts finds planted ectopic beats", {
  rr <- sim_rr(500, sd = 15)
  bad <- c(50, 200, 350)
  rr[bad] <- c(400, 1500, 250)
  f <- detect_artifacts(rr)
  expect_type(f, "logical")
  expect_true(all(f[bad]))
  expect_lt(sum(f), 15)
  expect_true(detect_artifacts(rr, methods = "range")[bad[3]])
  for (m in c("percent", "quotient", "mad", "loess"))
    expect_true(detect_artifacts(rr, methods = m)[bad[2]], info = m)
  # the normal beat after an ectopic one is kept
  for (m in c("percent", "quotient")) expect_false(detect_artifacts(rr, methods = m)[bad[2] + 1], info = m)
})

test_that("correct_artifacts keeps beat count and records the originals", {
  rr <- sim_rr(300, sd = 15); rr[100] <- 1600
  r <- correct_artifacts(as_rri(rr))
  expect_equal(nrow(r), 300)
  expect_true(r$artifact[100])
  expect_equal(r$RRi_raw[100], 1600)
  expect_lt(abs(r$RRi[100] - 800), 100)
  expect_equal(nrow(correct_artifacts(as_rri(rr), method = "remove")), 299)
  for (m in c("linear", "median")) expect_lt(abs(correct_artifacts(as_rri(rr), method = m)$RRi[100] - 800), 100)
})

test_that("clean_rri warns when too many beats are flagged", {
  rr <- sim_rr(200, sd = 15); rr[seq(5, 200, 5)] <- 1800
  expect_warning(clean_rri(rr), "artifacts")
  r <- clean_rri(rr, max_artifacts = 0.5)
  expect_equal(attr(r, "cleaning")$n_flagged, 40)
})

test_that("the percent rule survives an artifact on the first beat and level changes", {
  rr <- c(1500, rep(800, 20), rep(1000, 20))
  f <- detect_artifacts(rr, methods = "percent")
  expect_true(f[1])
  expect_false(any(f[2:21]))
  expect_lte(sum(f[22:41]), 5)
})

test_that("artifact detection handles missing values, edges and bad arguments", {
  rr <- c(NA, 800, 810, NA, 805, 1600, 800, 790)
  f <- detect_artifacts(rr)
  expect_true(f[1] && f[4] && f[6])
  expect_length(f, length(rr))
  expect_equal(colnames(attr(f, "by_method")), c("range", "percent", "mad"))
  expect_false(any(detect_artifacts(rep(800, 50))))
  expect_error(detect_artifacts(rr, quotient = 2))
  expect_error(detect_artifacts(rr, range = c(2000, 300)))
  expect_error(detect_artifacts(rr, methods = "nope"))
  short <- correct_artifacts(as_rri(c(800, 1900, 810)), flags = c(FALSE, TRUE, FALSE), method = "linear")
  expect_equal(short$RRi[2], 805)
})
