# detect_regimes() across the command line, the report, the methods text and the app

reg_cli <- function(...) {
  out <- NULL
  msg <- capture.output(out <- utils::capture.output(st <- cardio_cli(c(...))), type = "message")
  list(status = st, out = out, msg = msg)
}
reg_out <- function(x) utils::read.csv(text = paste(x$out, collapse = "\n"))

reg_files <- function() {
  d <- tempfile("reg"); dir.create(d)
  r <- as_rri(sim_RRi, time_unit = "min")
  utils::write.csv(data.frame(time = r$time, RRi = r$RRi), file.path(d, "exercise.csv"),
                   row.names = FALSE)
  set.seed(3)
  rr <- c(rnorm(300, 900, 25), rnorm(300, 650, 25))
  utils::write.csv(data.frame(RRi = rr), file.path(d, "step.csv"), row.names = FALSE)
  d
}

test_that("the regimes command lists segments for one or many recordings", {
  d <- reg_files()
  x <- reg_cli("regimes", file.path(d, "step.csv"), "--method", "pelt", "--quiet")
  expect_identical(x$status, 0L)
  s <- reg_out(x)
  expect_identical(nrow(s), 2L)
  expect_true(all(c("id", "segment", "regime", "start", "end", "duration_s", "n_beats",
                    "mean_rr", "rmssd") %in% names(s)))
  first <- sum(utils::read.csv(file.path(d, "step.csv"))$RRi[1:300]) / 1000
  expect_lt(abs(s$end[1] - first), 5)

  both <- reg_out(reg_cli("regimes", d, "--method", "hmm", "--quiet"))
  expect_setequal(unique(both$id), c("exercise", "step"))
  expect_gte(sum(both$id == "exercise"), 3)

  three <- reg_out(reg_cli("regimes", file.path(d, "exercise.csv"), "--method=hmm",
                           "--n-regimes=3", "--quiet"))
  expect_lte(length(unique(three$regime)), 3)
  long <- reg_out(reg_cli("regimes", file.path(d, "exercise.csv"), "--method", "binseg",
                          "--min-length", "240", "--quiet"))
  expect_true(all(long$duration_s >= 239))
  hr <- reg_out(reg_cli("regimes", file.path(d, "step.csv"), "--signal", "hr",
                        "--change-in", "mean", "--penalty", "bic", "--quiet"))
  expect_identical(nrow(hr), 2L)
})

test_that("the regimes command checks its options", {
  d <- reg_files(); f <- file.path(d, "step.csv")
  expect_identical(reg_cli("regimes", f, "--method", "kmeans")$status, 1L)
  expect_identical(reg_cli("regimes", f, "--penalty", "-3")$status, 1L)
  expect_identical(reg_cli("regimes", f, "--min-length", "abc")$status, 1L)
  expect_identical(reg_cli("regimes", "--help")$status, 0L)
  expect_match(paste(reg_cli("help")$out, collapse = " "), "regimes")
})

test_that("plot --what regimes saves the figure", {
  d <- reg_files(); f <- file.path(d, "reg.png")
  x <- reg_cli("plot", file.path(d, "step.csv"), "--what", "regimes", "--out", f,
               "--width", "6", "--height", "4", "--dpi", "72", "--quiet")
  expect_identical(x$status, 0L)
  expect_gt(file.size(f), 1000)
})

test_that("methods_text describes every regime method", {
  r <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
  p <- methods_text(detect_regimes(r, method = "pelt"))
  expect_match(p$text, "pruned exact linear time", ignore.case = TRUE)
  set.seed(4)
  ar <- 800 + 30 * as.numeric(stats::arima.sim(list(ar = 0.6), 600))
  pa <- methods_text(detect_regimes(ar, method = "pelt"))
  expect_match(pa$text, "autocorrelation")
  expect_true(any(grepl("Killick", p$references)))
  h <- methods_text(detect_regimes(r, method = "hmm"))
  expect_match(h$text, "hidden Markov", ignore.case = TRUE)
  expect_true(any(grepl("Hamilton", h$references)))
  b <- methods_text(detect_regimes(r, method = "binseg", penalty = 50))
  expect_match(b$text, "binary segmentation", ignore.case = TRUE)
  expect_match(b$text, "50")
})

test_that("cardio_report adds a regimes section when asked", {
  skip_on_cran()
  skip_if_not_installed("rmarkdown")
  skip_if_not(rmarkdown::pandoc_available())
  f <- tempfile(fileext = ".html")
  out <- suppressMessages(cardio_report(as_rri(sim_RRi, time_unit = "min"), file = f,
                                        clean = TRUE, regimes = "hmm", quiet = TRUE))
  html <- paste(readLines(out, warn = FALSE), collapse = "\n")
  expect_match(html, "Regimes")
  expect_match(html, "hidden Markov", ignore.case = TRUE)
  expect_match(html, "regimes = &quot;hmm&quot;|regimes = \"hmm\"")
  f2 <- tempfile(fileext = ".html")
  out2 <- suppressMessages(cardio_report(as_rri(sim_RRi, time_unit = "min"), file = f2,
                                         quiet = TRUE))
  expect_false(grepl("<h2[^>]*>Regimes", paste(readLines(out2, warn = FALSE), collapse = "\n")))
  expect_error(cardio_report(sim_RRi, file = tempfile(fileext = ".html"), regimes = "kmeans"))
})

test_that("the app shows regimes and adds them to the methods text on request", {
  skip_if_not_installed("shiny")
  skip_if_not_installed("bslib")
  html <- as.character(CardioCurveR:::.app_ui())
  expect_match(html, "Regimes", fixed = TRUE)
  shiny::testServer(CardioCurveR:::.app_server(), {
    session$setInputs(source = "sim", clean = FALSE, model = "none",
                      reg_method = "pelt", reg_min = 30, reg_n = "auto", reg_include = FALSE)
    expect_s3_class(regimes(), "rri_regimes")
    expect_type(output$plot_regimes, "list")
    expect_match(output$regimes, "segment")
    expect_false(grepl("change point", output$methods$html, ignore.case = TRUE))
    session$setInputs(reg_method = "hmm", reg_n = "2", reg_include = TRUE)
    expect_lte(nrow(regimes()$regimes), 2L)
    expect_match(output$methods$html, "hidden Markov", ignore.case = TRUE)
    suppressWarnings(session$setInputs(reg_min = 1e5))
    expect_identical(nrow(suppressWarnings(regimes())$segments), 1L)
    session$setInputs(reg_min = -1)
    expect_error(regimes())
  })
})
