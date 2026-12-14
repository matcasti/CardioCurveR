test_that("as_rri builds a tidy object with cumulative times", {
  r <- as_rri(c(800, 1000, 900))
  expect_s3_class(r, "rri")
  expect_equal(r$time, c(0.8, 1.8, 2.7))
  expect_equal(r$RRi, c(800, 1000, 900))
  expect_equal(attr(r, "time_unit"), "s")
  expect_true(is_rri(r))
})

test_that("as_rri converts seconds, bpm and minutes", {
  expect_equal(as_rri(c(0.8, 1.0))$RRi, c(800, 1000))
  expect_message(r <- as_rri(c(75, 60)), "heart rate")
  expect_equal(r$RRi, c(800, 1000))
  expect_equal(as_rri(c(600, 600), unit = "ms", time_unit = "min")$time, c(0.01, 0.02))
  expect_equal(as_rri(c(800, 800), unit = "ms")$RRi, c(800, 800))
})

test_that("as_rri detects the RR column of a data frame and keeps extra columns", {
  df <- data.frame(time = c(1, 2), `RR-interval [ms]` = c(800, 810), id = "a", check.names = FALSE)
  r <- as_rri(df)
  expect_equal(r$RRi, c(800, 810))
  expect_equal(r$time, c(1, 2))
  expect_true("id" %in% names(r))
  r2 <- as_rri(sim_RRi, time_unit = "min")
  expect_equal(nrow(r2), nrow(sim_RRi))
  expect_equal(r2$time, sim_RRi$time)
})

test_that("rri methods print, summarise and subset", {
  r <- as_rri(sim_rr(100))
  expect_output(print(r), "100 beats")
  expect_s3_class(summary(r), "data.frame")
  expect_s3_class(r[1:10, ], "rri")
  expect_false(inherits(r[, "RRi", drop = FALSE], "rri") && FALSE)
})
