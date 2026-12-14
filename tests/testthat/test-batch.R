dir <- file.path(tempdir(), "batch_test")
unlink(dir, recursive = TRUE); dir.create(dir)
for (i in 1:3) writeLines(as.character(sim_rr(300, seed = i)), file.path(dir, sprintf("s%d.txt", i)))
writeLines("broken", file.path(dir, "s4.txt"))

test_that("rri_batch processes a folder and keeps going after errors", {
  expect_message(b <- rri_batch(dir, hrv_time, progress = FALSE), "1 of 4")
  expect_equal(nrow(b), 4)
  expect_equal(b$status, c("ok", "ok", "ok", "error"))
  expect_equal(b$id, paste0("s", 1:4))
  expect_true(all(c("rmssd", "artifact_pct", "n_total") %in% names(b)))
  ref <- hrv_time(clean_rri(read_rri(file.path(dir, "s1.txt"))))
  expect_equal(b$rmssd[1], ref$rmssd)
})

test_that("rri_batch accepts lists, vectors and multi-row results", {
  recs <- list(a = sim_rr(200, seed = 1), b = sim_rr(200, seed = 2))
  b <- rri_batch(recs, function(r) c(m = mean(r$RRi)), clean = FALSE)
  expect_equal(b$m, vapply(recs, mean, 0), ignore_attr = TRUE)
  long <- rri_batch(recs, NULL, clean = FALSE)
  expect_equal(nrow(long), 400)
  w <- rri_batch(recs["a"], hrv_windowed, window = 40, step = 40, clean = FALSE)
  expect_gt(nrow(w), 1)
  expect_true(all(w$id == "a"))
  expect_false(anyDuplicated(names(w)) > 0)
  expect_error(rri_batch(character(0)), "No recordings")
})

test_that("rri_batch gives the same answer in parallel", {
  skip_on_cran()
  skip_on_os("windows")
  a <- suppressMessages(rri_batch(dir, hrv_time, progress = FALSE))
  b <- suppressMessages(rri_batch(dir, hrv_time, workers = 2))
  expect_equal(a, b)
})

test_that("rri_batch rejects results it cannot tabulate", {
  expect_message(b <- rri_batch(list(a = sim_rr(100)), function(r) list(1:3), clean = FALSE), "1 of 1")
  expect_equal(b$status, "error")
})
