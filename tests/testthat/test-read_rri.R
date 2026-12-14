rr <- sim_rr(300)
tmp <- function(ext) tempfile(fileext = ext)

test_that("read_rri reads the common layouts identically", {
  files <- list()
  files$plain <- tmp(".txt"); writeLines(as.character(rr), files$plain)
  files$header <- tmp(".txt"); writeLines(c("RR", rr), files$header)
  files$oneline <- tmp(".csv"); writeLines(paste(rr, collapse = ","), files$oneline)
  files$hrm <- tmp(".hrm"); writeLines(c("[Params]", "Version=106", "[HRData]", rr, "[End]"), files$hrm)
  files$tsv <- tmp(".tsv"); writeLines(c("time\tibi_s", paste(cumsum(rr) / 1000, rr / 1000, sep = "\t")), files$tsv)
  files$deccomma <- tmp(".txt"); writeLines(format(rr / 1000, decimal.mark = ","), files$deccomma)
  files$gz <- tmp(".txt.gz"); con <- gzfile(files$gz, "w"); writeLines(as.character(rr), con); close(con)
  for (nm in names(files)) {
    r <- read_rri(files[[nm]])
    expect_equal(r$RRi, rr, tolerance = 1e-8, info = nm)
    expect_equal(r$time, cumsum(rr) / 1000, tolerance = 1e-8, info = nm)
  }
})

test_that("read_rri reads semicolon tables with timestamps and header units", {
  f <- tmp(".csv")
  ts <- as.POSIXct("2026-01-01 10:00:00", tz = "UTC") + cumsum(rr) / 1000
  writeLines(c("Phone timestamp;RR-interval [ms]",
               paste0(format(ts, "%Y-%m-%dT%H:%M:%OS3"), ";", rr)), f)
  r <- read_rri(f)
  expect_equal(r$RRi, rr)
  expect_equal(r$time, cumsum(rr) / 1000, tolerance = 1e-3)
  expect_s3_class(attr(r, "start_time"), "POSIXct")
})

test_that("read_rri converts R-peak times and heart rate", {
  f <- tmp(".txt"); writeLines(as.character(cumsum(rr) / 1000), f)
  r <- read_rri(f)
  expect_equal(r$RRi, rr[-1], tolerance = 1e-8)
  f2 <- tmp(".txt"); writeLines(as.character(60000 / rr), f2)
  expect_message(r2 <- read_rri(f2), "heart rate")
  expect_equal(r2$RRi, rr, tolerance = 1e-8)
  expect_equal(read_rri(f2, unit = "bpm")$RRi, rr, tolerance = 1e-8)
})

test_that("read_rri reports bad input clearly", {
  expect_error(read_rri("does-not-exist.txt"), "not found")
  expect_error(read_rri(c("a", "b")), "single path")
  f <- tmp(".txt"); writeLines("no numbers here", f)
  expect_error(read_rri(f))
  f2 <- tmp(".csv"); writeLines(c("a,b", "1,2"), f2)
  expect_error(read_rri(f2, column = "zz"), "not found")
})
