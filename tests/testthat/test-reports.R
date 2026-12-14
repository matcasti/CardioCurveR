# quality_rri ---------------------------------------------------------------------

test_that("quality_rri measures duration, artifacts and gaps against limits", {
  rr <- simulate_rri(seed = 1, artifacts = 0.03)
  q <- quality_rri(rr)
  expect_s3_class(q, "rri_quality")
  expect_identical(nrow(q), 1L)
  expect_named(q, c("duration_s", "n_beats", "n_missing", "artifact_pct", "longest_gap_s",
                    "mean_hr", "ok_duration", "ok_artifacts", "ok_gap", "ok"))
  expect_equal(q$duration_s, 60 * diff(range(rr$time)))      # time in minutes -> seconds
  expect_identical(q$n_beats, nrow(rr))
  expect_equal(q$artifact_pct, 100 * mean(detect_artifacts(rr)))
  expect_true(q$ok)

  cl <- clean_rri(rr, max_artifacts = 1)
  expect_equal(quality_rri(cl)$artifact_pct, 100 * mean(cl$artifact))

  strict <- quality_rri(rr, max_artifacts = 0.001)
  expect_false(strict$ok_artifacts)
  expect_false(strict$ok)
  short <- quality_rri(rr[1:50, ])
  expect_false(short$ok_duration)
  expect_true(short$ok_artifacts)
})

test_that("quality_rri finds gaps and missing beats", {
  rr <- as_rri(data.frame(time = c(0, 0.8, 1.6, 6.6, 7.4, 8.2), RRi = c(800, 800, 800, NA, 800, 800)))
  q <- quality_rri(rr, min_duration = 5)
  expect_equal(q$longest_gap_s, 5)
  expect_false(q$ok_gap)
  expect_identical(q$n_missing, 1L)
  expect_true(q$ok_duration)
  expect_true(quality_rri(rr, max_gap = 6)$ok_gap)
  # a numeric vector and a single beat
  expect_s3_class(quality_rri(c(800, 810, 790)), "rri_quality")
  one <- quality_rri(800)
  expect_identical(one$duration_s, 0)
  expect_true(is.na(one$artifact_pct))
  expect_false(one$ok)
})

test_that("quality_rri prints its checks and validates limits", {
  q <- quality_rri(simulate_rri(seed = 2)[1:100, ])
  out <- capture.output(print(q))
  expect_match(out[1], "check the failed items")
  expect_true(any(grepl("FAIL duration", out)))
  expect_true(any(grepl("ok   artifacts", out)))
  expect_match(capture.output(print(quality_rri(simulate_rri(seed = 2))))[1], "passed all checks")
  expect_error(quality_rri(simulate_rri(seed = 2), min_duration = -1), "min_duration")
  expect_error(quality_rri(simulate_rri(seed = 2), max_artifacts = 2), "max_artifacts")
  expect_error(quality_rri(simulate_rri(seed = 2), max_gap = 0), "max_gap")
  expect_error(quality_rri(numeric()), "at least 1|no beats")
})

test_that("quality_rri works inside rri_batch", {
  recs <- list(long = simulate_rri(seed = 1), short = simulate_rri(seed = 2)[1:40, ])
  res <- rri_batch(recs, fun = quality_rri, progress = FALSE)
  expect_identical(res$ok, c(TRUE, FALSE))
  expect_false(anyDuplicated(names(res)) > 0)
})

# cohort_summary and plot_cohort ---------------------------------------------------

cohort_recs <- function(n = 6) {
  set.seed(3)
  grp <- rep(c("A", "B"), length.out = n)
  recs <- lapply(grp, function(g) {
    p <- c(alpha = rnorm(1, 820, 20), beta = if (g == "A") -300 else -400, c = 0.85,
           lambda = -3, phi = -2, tau = 6, delta = 3)
    simulate_rri(duration = 15, params = p, artifacts = 0)
  })
  list(recs = stats::setNames(recs, paste0("S", seq_len(n))), grp = grp)
}

test_that("cohort_summary averages recordings on a common grid", {
  d <- cohort_recs()
  s <- cohort_summary(d$recs, group = d$grp)
  expect_s3_class(s, "cohort_summary")
  expect_named(s$summary, c("group", "time", "n", "mean", "sd", "lower", "upper"))
  expect_setequal(unique(s$summary$group), c("A", "B"))
  expect_true(all(s$summary$n <= 3))
  ok <- is.finite(s$summary$lower)
  expect_true(all(s$summary$lower[ok] <= s$summary$mean[ok] &
                  s$summary$mean[ok] <= s$summary$upper[ok]))
  # group B dips deeper during exercise (beta -400 vs -300)
  mid <- s$summary[abs(s$summary$time - 7.5) < 0.5, ]
  expect_lt(mean(mid$mean[mid$group == "B"]), mean(mid$mean[mid$group == "A"]) - 50)
  # each grid mean is the mean of the recordings at that time
  one <- s$curves[s$curves$group == "A" & s$curves$time == s$curves$time[10], ]
  row <- s$summary[s$summary$group == "A" & s$summary$time == s$curves$time[10], ]
  expect_equal(row$mean, mean(one$value))
  expect_identical(row$n, nrow(one))
})

test_that("cohort_summary handles heart rate, steps, fits and long data frames", {
  d <- cohort_recs(4)
  hr <- cohort_summary(d$recs, y = "hr", step = 0.5)
  expect_true(all(hr$summary$mean > 50 & hr$summary$mean < 150))
  expect_equal(diff(unique(hr$summary$time))[1], 0.5)
  expect_identical(unique(hr$summary$group), "All")

  fits <- lapply(d$recs[1:3], estimate_RRi_curve)
  sf <- cohort_summary(fits)
  expect_identical(sf$time_unit, "min")
  expect_identical(fits$S1$settings$time_unit, "min")
  expect_null(estimate_RRi_curve(fits$S1$data$time, fits$S1$data$RRi)$settings$time_unit)
  expect_true(all(sf$summary$n == 3))
  expect_equal(sf$curves$value[sf$curves$id == "S1"],
               as.numeric(predict(fits$S1, newdata = unique(sf$curves$time))))

  long <- do.call(rbind, lapply(names(d$recs), function(i)
    data.frame(id = i, arm = d$grp[match(i, names(d$recs))],
               time = as.numeric(d$recs[[i]]$time), RRi = as.numeric(d$recs[[i]]$RRi), row.names = NULL)))
  sl <- cohort_summary(long, group = "arm")
  expect_setequal(unique(sl$summary$group), c("A", "B"))
  expect_equal(sl$summary$mean, cohort_summary(d$recs, group = d$grp)$summary$mean)
  # mixing recordings and fits works
  expect_s3_class(cohort_summary(list(a = d$recs[[1]], b = fits[[2]])), "cohort_summary")
})

test_that("cohort_summary validates its input", {
  d <- cohort_recs(4)
  expect_error(cohort_summary(d$recs, group = c("A", "B")), "one value per recording")
  expect_error(cohort_summary(d$recs, group = c("A", NA, "B", "A")), "missing values")
  expect_error(cohort_summary(d$recs, conf_level = 1), "conf_level")
  expect_error(cohort_summary(d$recs, step = 0), "step")
  expect_error(cohort_summary(d$recs, step = 1e6), "too large")
  expect_error(cohort_summary(list()), "no recordings")
  expect_error(cohort_summary(d$recs[[1]]), "list of recordings")
  expect_error(cohort_summary(data.frame(time = 1:3, RRi = 800)), "no `id` column")
  expect_error(cohort_summary(data.frame(id = 1, time = 1:3, RRi = 800), group = "arm"),
               "name one of its columns")
  dup <- d$recs[1:2]; names(dup) <- c("x", "x")
  expect_error(cohort_summary(dup), "unique names")
  mixed <- list(a = d$recs[[1]], b = as_rri(data.frame(time = d$recs[[2]]$time * 60,
                                                       RRi = d$recs[[2]]$RRi), time_unit = "s"))
  expect_error(cohort_summary(mixed), "different time units")
  unnamed <- unname(d$recs[1:2])
  expect_setequal(unique(cohort_summary(unnamed)$curves$id), c("rec1", "rec2"))
})

test_that("plot_cohort draws groups or a pooled mean", {
  d <- cohort_recs(4)
  p <- plot_cohort(d$recs, group = d$grp)
  expect_s3_class(p, "ggplot")
  expect_match(p$labels$title, "4 recordings")
  expect_silent(ggplot2::ggplot_build(p))
  p2 <- plot_cohort(d$recs, individual = FALSE, y = "hr")
  expect_identical(length(p2$layers), 2L)
  expect_match(p2$labels$y, "Heart rate")
  p3 <- plot_cohort(cohort_summary(d$recs, conf_level = 0.9))
  expect_match(p3$labels$subtitle, "90%")
  expect_error(plot_cohort(d$recs, individual = NA), "individual")
})

# methods_text ----------------------------------------------------------------------

test_that("methods_text describes the objects it is given", {
  rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
  fit <- estimate_RRi_curve(rr)
  m <- methods_text(rr, quality_rri(rr), fit, psd_rri(rr), analyses = c("time", "comparison"))
  expect_s3_class(m, "cardio_methods")
  expect_match(m$text, "R version")
  expect_match(m$text, sprintf("%d flagged beats", attr(rr, "cleaning")$n_flagged))
  expect_match(m$text, "at least 300 s")
  expect_match(m$text, "dual-logistic model \\(Castillo-Aguilar et al., 2025\\)")
  expect_match(m$text, "Huber loss")
  expect_match(m$text, "Welch")
  expect_match(m$text, "Akaike")
  expect_true(any(grepl("10.1038/s41598-025-93654-6", m$references, fixed = TRUE)))
  expect_true(any(grepl("10.1177/0049124104268644", m$references, fixed = TRUE)))
  # each reference once, cited in the text
  expect_false(anyDuplicated(m$references) > 0)
  expect_identical(sum(grepl("Task Force", m$references)), 1L)
})

test_that("methods_text covers every model and analysis", {
  rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
  ip <- simulate_ipfm(duration = 200, seed = 1)
  objs <- list(boot_RRi_parameters(estimate_RRi_curve(rr), nboot = 5),
               fit_hrr(rr), fit_pointprocess(ip, order = 2), psd_ar(ip, order = 6),
               psd_rri(ip, method = "lomb"), estimate_RRi_curve(rr, loss = "l2"))
  m <- methods_text(objs, analyses = c("frequency", "nonlinear", "cohort"), software = FALSE)
  for (pat in c("5 bootstrap", "Heart rate recovery", "inverse Gaussian", "order 6",
                "Lomb-Scargle", "least squares", "SD1", "sample entropy", "common time grid"))
    expect_match(m$text, pat)
  expect_false(grepl("R version", m$text))
  for (doi in c("10.1056/NEJM199910283411804", "10.1016/0735-1097(94)90150-3",
                "10.1152/ajpheart.00482.2003", "10.1161/01.RES.59.2.178", "10.1007/BF00648343",
                "10.1109/10.959330", "10.1152/ajpheart.2000.278.6.H2039", "10.1063/1.166141"))
    expect_true(any(grepl(doi, m$references, fixed = TRUE)), info = doi)
})

test_that("methods_text formats text and markdown", {
  fit <- estimate_RRi_curve(clean_rri(simulate_rri(seed = 1), max_artifacts = 1))
  txt <- capture.output(print(methods_text(fit)))
  expect_true("References" %in% txt)
  md <- as.character(methods_text(fit, format = "markdown"))
  expect_length(md, 1L)
  expect_match(md, "\\*\\*References\\*\\*")
  expect_match(md, "\\[https://doi.org/10.1038/s41598-025-93654-6\\]")
  expect_match(md, "N&#250;&#241;ez-Espinosa")      # accents as entities
  expect_match(as.character(methods_text(fit)), "Núñez-Espinosa")
  none <- clean_rri(c(800, 805, 798, 802, 801, 799), max_artifacts = 1)
  expect_match(methods_text(none, software = FALSE)$text, "none of the 6 beats")
})

test_that("methods_text refuses what it cannot describe", {
  expect_error(methods_text(software = FALSE), "Nothing to describe")
  expect_error(methods_text(analyses = "wavelets"), "analyses")
  expect_error(methods_text(lm(dist ~ speed, cars), software = FALSE), "None of the objects")
  expect_error(methods_text(format = "latex"), "arg")
})

# cardio_report ---------------------------------------------------------------------

test_that("cardio_report writes a complete HTML report", {
  skip_on_cran()
  skip_if_not(rmarkdown::pandoc_available())
  d <- tempfile("rep"); dir.create(d)
  f <- file.path(d, "p01.csv")
  write.csv(data.frame(RRi = simulate_rri(seed = 4)$RRi), f, row.names = FALSE)
  out <- cardio_report(f, file = file.path(d, "sub", "p01.html"), model = "dual-logistic",
                       title = "Participant 01")
  expect_true(file.exists(out))
  html <- paste(readLines(out, warn = FALSE), collapse = "\n")
  for (pat in c("Participant 01", "Quality", "Tachogram", "Time domain", "Frequency domain",
                "Model: dual-logistic", "Methods", "References", "Reproducibility",
                unname(tools::md5sum(f)), "data:image/png;base64"))
    expect_true(grepl(pat, html, fixed = TRUE), info = pat)
  expect_false(grepl("not computed", html, fixed = TRUE))
})

test_that("cardio_report explains sections it could not compute", {
  skip_on_cran()
  skip_if_not(rmarkdown::pandoc_available())
  out <- cardio_report(c(800, 810, 790, 805, 800, 795, 812, 808),
                       file = tempfile(fileext = ".html"), clean = FALSE, model = "hrr")
  html <- paste(readLines(out, warn = FALSE), collapse = "\n")
  expect_true(grepl("not computed", html, fixed = TRUE))
  expect_true(grepl("FAIL", html, fixed = TRUE))
  expect_true(grepl("clean = FALSE", html, fixed = TRUE))
})

test_that("cardio_report validates its arguments", {
  rr <- simulate_rri(seed = 1)
  expect_error(cardio_report(rr), "required")
  expect_error(cardio_report(rr, file = "x.pdf"), ".html")
  expect_error(cardio_report(rr, file = c("a.html", "b.html")), "one file path")
  expect_error(cardio_report(rr, file = "a.html", model = "spark"), "arg")
  expect_error(cardio_report(rr, file = "a.html", clean = "yes"), "clean")
  expect_error(cardio_report(rr, file = "a.html", read_args = "x"), "lists")
  expect_error(cardio_report("no_such_file.csv", file = tempfile(fileext = ".html")),
               "not found")
})

# command line ------------------------------------------------------------------------

cli2 <- function(...) {
  out <- NULL
  msg <- capture.output(out <- utils::capture.output(st <- cardio_cli(c(...))), type = "message")
  list(status = st, out = out, msg = msg)
}

test_that("the quality command screens recordings", {
  d <- tempfile("q"); dir.create(d)
  cli2("simulate", "--out", file.path(d, "long.csv"), "--seed", "1", "--quiet")
  cli2("simulate", "--model", "ipfm", "--duration", "100", "--out", file.path(d, "short.csv"),
       "--quiet")
  x <- cli2("quality", d, "--quiet")
  expect_identical(x$status, 0L)
  res <- utils::read.csv(text = paste(x$out, collapse = "\n"))
  expect_identical(res$id, c("long", "short"))
  expect_identical(res$ok, c(TRUE, FALSE))
  expect_false(anyDuplicated(names(res)) > 0)
  x2 <- cli2("quality", file.path(d, "short.csv"), "--min-duration", "60", "--quiet")
  expect_true(utils::read.csv(text = paste(x2$out, collapse = "\n"))$ok)
  expect_identical(cli2("quality", d, "--max-gap", "0")$status, 1L)
  expect_identical(cli2("quality", d, "--min-duration", "x")$status, 1L)
})

test_that("the report command writes one or many reports", {
  skip_on_cran()
  skip_if_not(rmarkdown::pandoc_available())
  d <- tempfile("r"); dir.create(d)
  a <- file.path(d, "a.csv"); b <- file.path(d, "b.csv")
  cli2("simulate", "--out", a, "--seed", "2", "--quiet")
  cli2("simulate", "--model", "ipfm", "--duration", "200", "--out", b, "--quiet")
  one <- file.path(d, "one.html")
  expect_identical(cli2("report", a, "--out", one, "--title", "P01", "--model", "hrr")$status, 0L)
  expect_true(grepl("P01", paste(readLines(one, warn = FALSE), collapse = ""), fixed = TRUE))
  x <- cli2("report", a, b, "--out", file.path(d, "reports"))
  expect_identical(x$status, 0L)
  expect_true(all(file.exists(file.path(d, "reports", c("a.html", "b.html")))))
  expect_true(any(grepl("wrote", x$msg)))
})

test_that("the report command checks its options", {
  d <- tempfile("r"); dir.create(d)
  a <- file.path(d, "a.csv")
  cli2("simulate", "--out", a, "--quiet")
  expect_identical(cli2("report", a)$status, 1L)
  expect_identical(cli2("report", a, a, "--out", file.path(d, "x.html"))$status, 1L)
  expect_identical(cli2("report", a, "--out", file.path(d, "x.html"), "--model", "spark")$status, 1L)
  expect_identical(cli2("report", file.path(d, "nope.csv"), "--out", file.path(d, "x.html"))$status, 1L)
  expect_identical(cli2("report", tempfile("empty_dir"), "--out", d)$status, 1L)
  expect_true(any(grepl("report <inputs>", cli2("help")$out)))
  expect_true(any(grepl("quality <inputs>", cli2("help")$out)))
})
