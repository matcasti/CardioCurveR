# tidy_fit, fit_table, compare_fits -----------------------------------------------

fit_a <- function(seed = 1, ...) estimate_RRi_curve(clean_rri(simulate_rri(seed = seed)), ...)
tidy_cols <- c("term", "estimate", "std_error", "conf_low", "conf_high")

test_that("tidy_fit gives one format for every model", {
  f <- fit_a()
  t1 <- tidy_fit(f)
  expect_named(t1, tidy_cols)
  expect_identical(t1$term, names(coef(f)))
  expect_equal(t1$conf_low, unname(confint(f)[, 1]), tolerance = 1e-6)
  expect_true(all(t1$conf_low < t1$estimate & t1$estimate < t1$conf_high))
  narrow <- tidy_fit(f, conf_level = 0.5)
  expect_true(all(narrow$conf_high - narrow$conf_low < t1$conf_high - t1$conf_low))

  b <- boot_RRi_parameters(f, nboot = 15)
  tb <- tidy_fit(b)
  expect_named(tb, tidy_cols)
  expect_false("nboot" %in% tb$term)

  h <- fit_hrr(clean_rri(simulate_rri(seed = 1), max_artifacts = 1))
  th <- tidy_fit(h)
  expect_true(all(c("tau", "hrr60", "t30") %in% th$term))
  expect_true(all(is.na(th$std_error[th$term == "hrr60"])))

  pp <- fit_pointprocess(simulate_ipfm(seed = 1), order = 2)
  expect_identical(tidy_fit(pp)$term, names(coef(pp)))
})

test_that("tidy_fit refuses unknown objects and bad levels", {
  expect_error(tidy_fit(lm(dist ~ speed, cars)), "does not know")
  expect_error(tidy_fit(fit_a(), conf_level = 1), "conf_level")
  expect_error(tidy_fit(fit_a(), conf_level = 0), "conf_level")
})

test_that("fit_table builds wide, long and Markdown tables", {
  fits <- list(`Participant 1` = fit_a(1), `Participant 2` = fit_a(2))
  w <- fit_table(fits)
  expect_named(w, c("term", "Participant 1", "Participant 2"))
  expect_identical(nrow(w), 7L)
  expect_match(w[["Participant 1"]][1], "^[0-9.]+ \\[[0-9.]+, [0-9.]+\\]$")
  expect_equal(fit_table(fits$`Participant 1`, fits$`Participant 2`)[, 2:3],
               unname(w[, 2:3]), ignore_attr = TRUE)
  l <- fit_table(fits, format = "long")
  expect_named(l, c("model", tidy_cols))
  expect_identical(nrow(l), 14L)
  md <- fit_table(fits, format = "markdown", digits = 2)
  expect_type(md, "character")
  expect_match(md[1], "^\\| Parameter \\| Participant 1 \\| Participant 2 \\|$")
  expect_match(md[length(md)], "95% CI")
  sub <- fit_table(fits, terms = c("tau", "alpha"))
  expect_identical(sub$term, c("tau", "alpha"))
  expect_error(fit_table(fits, terms = "nope"), "Unknown")
  expect_error(fit_table(), "at least one")
  expect_error(fit_table(fits, digits = 0), "digits")
})

test_that("fit_table mixes models with different parameters", {
  h <- fit_hrr(clean_rri(simulate_rri(seed = 1), max_artifacts = 1))
  pp <- fit_pointprocess(simulate_ipfm(seed = 1), order = 2)
  w <- fit_table(h, pp)
  expect_named(w, c("term", "Model 1", "Model 2"))
  expect_identical(w$`Model 2`[w$term == "tau"], "")
  expect_identical(w$`Model 1`[w$term == "lambda"], "")
  expect_false(grepl("\\[", w$`Model 1`[w$term == "hrr60"]))
})

test_that("compare_fits ranks models and warns about different data", {
  rr <- simulate_ipfm(duration = 300, seed = 1)
  fits <- lapply(c(1, 3, 6), function(p) fit_pointprocess(rr, order = p, burn_in = 6))
  names(fits) <- paste0("p", c(1, 3, 6))
  cmp <- compare_fits(fits)
  expect_named(cmp, c("model", "nobs", "df", "logLik", "AIC", "BIC", "delta_AIC", "weight", "rmse"))
  expect_false(is.unsorted(cmp$AIC))
  expect_identical(cmp$delta_AIC[1], 0)
  expect_equal(sum(cmp$weight), 1)
  expect_equal(cmp$AIC, vapply(fits[cmp$model], AIC, numeric(1)), ignore_attr = TRUE)
  expect_warning(compare_fits(fit_pointprocess(rr, order = 1), fit_pointprocess(rr, order = 6)),
                 "different numbers")
  expect_error(compare_fits(fits[[1]]), "at least two")
  expect_error(compare_fits(a = fits[[1]], b = boot_RRi_parameters(fit_a(), nboot = 5)),
               "No log-likelihood")
})

test_that("compare_fits works for dual-logistic, heart rate recovery and other R models", {
  r <- clean_rri(simulate_rri(seed = 1))
  cmp <- compare_fits(huber = estimate_RRi_curve(r), l2 = estimate_RRi_curve(r, loss = "l2"))
  expect_true(all(is.finite(cmp$rmse)))
  expect_identical(cmp$df, c(8, 8))
  m <- compare_fits(lin = lm(dist ~ speed, cars), quad = lm(dist ~ poly(speed, 2), cars))
  expect_identical(nrow(m), 2L)
})

# Command line --------------------------------------------------------------------

cli <- function(...) {
  out <- NULL
  msg <- capture.output(out <- utils::capture.output(st <- cardio_cli(c(...))), type = "message")
  list(status = st, out = out, msg = msg)
}
read_out <- function(x) utils::read.csv(text = paste(x$out, collapse = "\n"))

tmp_dir <- function() {
  d <- tempfile("cli"); dir.create(d)
  cli("simulate", "--model", "ipfm", "--duration", "300", "--seed", "1",
      "--out", file.path(d, "a.csv"), "--quiet")
  dir.create(file.path(d, "sub"))
  cli("simulate", "--seed", "2", "--out", file.path(d, "sub", "b.csv"), "--quiet")
  d
}

test_that("help and version print and succeed", {
  h <- cli("help")
  expect_identical(h$status, 0L)
  expect_match(h$out[1], "Usage: cardiocurver")
  expect_identical(cli()$status, 0L)
  expect_identical(cli("hrv", "--help")$status, 0L)
  expect_identical(cli("-h")$status, 0L)
  v <- cli("version")
  expect_match(v$out, paste("CardioCurveR", utils::packageVersion("CardioCurveR")), fixed = TRUE)
  expect_identical(cli("--version")$status, 0L)
})

test_that("simulate writes a readable recording", {
  d <- tempfile(); dir.create(d); f <- file.path(d, "s.csv")
  x <- cli("simulate", "--model", "ipfm", "--duration", "120", "--seed", "1", "--out", f)
  expect_identical(x$status, 0L)
  expect_match(paste(x$msg, collapse = " "), "simulated")
  r <- read_rri(f)
  expect_gt(nrow(r), 140)
  q <- cli("simulate", "--duration", "5", "--seed", "1", "--quiet")
  expect_identical(q$status, 0L)
  expect_length(q$msg, 0L)
  expect_named(read_out(q), c("time", "RRi"))
})

test_that("info and hrv process files and folders", {
  d <- tmp_dir()
  i <- cli("info", file.path(d, "a.csv"), file.path(d, "sub"), "--quiet")
  expect_identical(i$status, 0L)
  t <- read_out(i)
  expect_identical(t$id, c("a", "b"))
  expect_true(all(c("beats", "duration_s", "mean_rr", "mean_hr", "artifact_pct") %in% names(t)))
  h <- read_out(cli("hrv", d, "--recursive", "--domains", "time", "--quiet"))
  expect_identical(nrow(h), 2L)
  expect_true("rmssd" %in% names(h))
  expect_false("lf_power" %in% names(h))
  w <- read_out(cli("hrv", file.path(d, "a.csv"), "--window=120", "--step=60",
                    "--domains=time,frequency", "--quiet"))
  expect_gt(nrow(w), 2)
  expect_true(all(c("start", "end", "rmssd", "lf_power") %in% names(w)))
  n <- read_out(cli("info", file.path(d, "a.csv"), "--no-clean", "--quiet"))
  expect_false("artifact_pct" %in% names(n))
})

test_that("a failing recording is reported without stopping the others", {
  d <- tmp_dir()
  writeLines("not,data", file.path(d, "sub", "bad.csv"))
  x <- cli("info", d, "--recursive", "--quiet")
  expect_identical(x$status, 3L)
  t <- read_out(x)
  expect_identical(sort(t$status), c("error", "ok", "ok"))
  expect_match(paste(x$msg, collapse = " "), "failed")
  only_bad <- cli("info", file.path(d, "sub", "bad.csv"), "--quiet")
  expect_identical(only_bad$status, 1L)
})

test_that("fit returns tidy parameters for every model", {
  d <- tmp_dir(); a <- file.path(d, "a.csv"); b <- file.path(d, "sub", "b.csv")
  pp <- read_out(cli("fit", a, "--model", "point-process", "--order", "3", "--quiet"))
  expect_identical(pp$term, c(paste0("theta", 0:3), "lambda"))
  expect_true(all(c("conf_low", "conf_high") %in% names(pp)))
  ar <- read_out(cli("fit", a, "--model", "ar", "--order", "10", "--quiet"))
  expect_true(all(c("lf_power", "hf_peak", "lf_hf", "order") %in% ar$term))
  expect_identical(ar$estimate[ar$term == "order"], 10)
  dl <- read_out(cli("fit", b, "--model", "dual-logistic", "--quiet"))
  expect_identical(dl$term, names(dl_truth))
  hr <- read_out(cli("fit", b, "--model", "hrr", "--quiet"))
  expect_true(all(c("tau", "hrr60") %in% hr$term))
  hr_end <- read_out(cli("fit", b, "--model", "hrr", "--end", "450", "--quiet"))
  expect_false(identical(hr$estimate, hr_end$estimate))
  pw <- cli("fit", a, "--model", "point-process", "--order", "2", "--window", "90", "--quiet")
  expect_identical(pw$status, 0L)
})

test_that("outputs go to csv, tsv and Markdown files or the screen", {
  d <- tmp_dir(); a <- file.path(d, "a.csv")
  for (ext in c("csv", "tsv", "md")) {
    f <- file.path(d, paste0("out.", ext))
    expect_identical(cli("hrv", a, "--domains", "time", "--out", f, "--quiet")$status, 0L)
    expect_true(file.exists(f))
  }
  expect_match(readLines(file.path(d, "out.md"))[2], "^\\|---")
  expect_match(readLines(file.path(d, "out.tsv"))[1], "\t")
  md <- cli("info", a, "--format", "md", "--quiet")
  expect_match(md$out[1], "^\\| id \\|")
  ts <- cli("info", a, "--format", "tsv", "--digits", "3", "--quiet")
  expect_match(ts$out[2], "\t800\t")
  d2 <- utils::read.delim(text = paste(cli("info", file.path(d, "sub", "b.csv"), "--digits", "2",
                                           "--format", "tsv", "--quiet")$out, collapse = "\n"))
  expect_identical(d2$beats, nrow(utils::read.csv(file.path(d, "sub", "b.csv"))))   # counts are never rounded
  expect_identical(cli("info", a, "--out", file.path(d, "x.json"), "--quiet")$status, 1L)
})

test_that("clean writes the cleaned series", {
  d <- tmp_dir(); b <- file.path(d, "sub", "b.csv")
  x <- cli("clean", b)
  expect_identical(x$status, 0L)
  expect_match(paste(x$msg, collapse = " "), "corrected")
  r <- read_out(x)
  expect_named(r, c("time", "RRi"))
  raw <- read_out(cli("clean", b, "--no-clean", "--quiet"))
  expect_false(isTRUE(all.equal(r$RRi, raw$RRi)))
  f <- file.path(d, "clean.csv")
  expect_identical(cli("clean", b, "--max-artifacts", "0.2", "--out", f, "--quiet")$status, 0L)
  expect_true(file.exists(f))
})

test_that("plot saves figures in several formats", {
  d <- tmp_dir(); a <- file.path(d, "a.csv"); b <- file.path(d, "sub", "b.csv")
  svg_ok <- requireNamespace("svglite", quietly = TRUE)
  jobs <- list(c(a, "rri", "png"), c(a, "psd", "pdf"), c(a, "ar", if (svg_ok) "svg" else "pdf"),
               c(b, "fit", "png"), c(b, "hrr", "pdf"), c(a, "point-process", "pdf"))
  for (j in jobs) {
    f <- file.path(d, paste0(j[2], ".", j[3]))
    x <- cli("plot", j[1], "--what", j[2], "--out", f, "--order", "4", "--width", "6",
             "--height", "4", "--dpi", "72", "--quiet")
    expect_identical(x$status, 0L, info = j[2])
    expect_gt(file.size(f), 1000, label = paste("size of", basename(f)))
  }
  expect_identical(cli("plot", a, "--quiet")$status, 1L)
  expect_identical(cli("plot", a, "--out", file.path(d, "x.gif"))$status, 1L)
  expect_identical(cli("plot", a, "--what", "x", "--out", file.path(d, "x.png"))$status, 1L)
  expect_identical(cli("plot", a, "--width", "-1", "--out", file.path(d, "x.png"))$status, 1L)
})

test_that("usage errors return status 1 with a clear message", {
  d <- tmp_dir(); a <- file.path(d, "a.csv")
  cases <- list(
    list(c("foo"), "unknown command"),
    list(c("info"), "at least one input"),
    list(c("info", a, "--bogus", "1"), "unknown option"),
    list(c("info", a, "--window"), "needs a value"),
    list(c("info", a, "--quiet=yes"), "takes no value"),
    list(c("hrv", a, "--window", "abc"), "must be a number"),
    list(c("hrv", a, "--step", "10"), "needs `--window`"),
    list(c("hrv", a, "--domains", "time,foo"), "unknown domain"),
    list(c("fit", a), "needs `--model`"),
    list(c("fit", a, "--model", "x"), "must be one of"),
    list(c("fit", a, "--model", "ar", "--order", "2.5"), "whole number"),
    list(c("info", a, "--unit", "furlongs"), "must be one of"),
    list(c("clean", a, a), "exactly one"),
    list(c("clean", file.path(d, "none.csv")), "not found"),
    list(c("simulate", a), "takes no inputs"),
    list(c("simulate", "--model", "spark"), "must be one of"))
  for (k in cases) {
    x <- cli(k[[1]])
    expect_identical(x$status, 1L, info = paste(k[[1]], collapse = " "))
    expect_match(paste(x$msg, collapse = " "), k[[2]], info = paste(k[[1]], collapse = " "))
  }
})

test_that("the reading options reach read_rri", {
  d <- tempfile(); dir.create(d); f <- file.path(d, "sec.txt")
  writeLines(as.character(round(simulate_ipfm(seed = 1)$RRi / 1000, 4)), f)
  ms <- read_out(cli("info", f, "--quiet"))
  s <- read_out(cli("info", f, "--unit", "s", "--quiet"))
  expect_equal(ms$mean_rr, s$mean_rr, tolerance = 1e-6)
  expect_equal(s$mean_rr, 800, tolerance = 0.01)
})

test_that("the launcher is installed and runs", {
  skip_on_os("windows")
  skip_on_cran()
  d <- tempfile("bin")
  msg <- capture.output(p <- install_cli(d), type = "message")
  expect_match(msg[1], "Installed")
  expect_match(msg[2], "PATH")
  expect_true(file.exists(p))
  expect_error(install_cli(d), "already exists")
  msg2 <- capture.output(install_cli(d, overwrite = TRUE), type = "message")
  expect_match(msg2[1], "Installed")
  expect_error(install_cli(c("a", "b")), "single folder")
  expect_match(readLines(p)[1], "^#!/usr/bin/env Rscript")
  # run the launcher with this R's Rscript (R CMD check hides a bare `Rscript`)
  rscript <- file.path(R.home("bin"), "Rscript")
  out <- system2(rscript, c(shQuote(p), "version"), stdout = TRUE, stderr = TRUE)
  expect_match(out[1], "CardioCurveR")
  st <- system2(rscript, c(shQuote(p), "foo"), stdout = FALSE, stderr = FALSE)
  expect_identical(as.integer(st), 1L)
})
