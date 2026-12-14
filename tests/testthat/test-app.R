skip_if_not_installed("shiny")
skip_if_not_installed("bslib")

app_server <- CardioCurveR:::.app_server

test_that("cardio_app builds an app with or without a recording", {
  app <- cardio_app()
  expect_s3_class(app, "shiny.appobj")
  expect_s3_class(cardio_app(simulate_rri(seed = 2)), "shiny.appobj")
  expect_s3_class(cardio_app(simulate_ecg(seed = 1)), "shiny.appobj")
  expect_s3_class(cardio_app(system.file("extdata", "example_hrv.fit", package = "CardioCurveR")),
                  "shiny.appobj")
  expect_error(cardio_app("no-such-file.csv"), "File not found")
  html <- as.character(CardioCurveR:::.app_ui())
  for (tab in c("Recording", "HRV", "Model", "ECG", "Methods and downloads"))
    expect_match(html, tab, fixed = TRUE)
  expect_false(grepl("The recording you opened", html, fixed = TRUE))
  expect_match(as.character(CardioCurveR:::.app_ui(has_data = TRUE)), "The recording you opened")
})

test_that("the app reads the example, cleans it and shows every result", {
  shiny::testServer(app_server(), {
    session$setInputs(source = "sim", clean = TRUE, detect = c("range", "percent", "mad"),
                      correct = "spline", model = "none")
    expect_identical(nrow(rec()), nrow(simulate_rri(seed = 1)))
    expect_false(is.null(attr(rec(), "cleaning")))
    expect_identical(output$vb_beats, format(nrow(simulate_rri(seed = 1)), big.mark = ","))
    expect_match(output$vb_duration, "min$")
    expect_match(output$vb_hr, "bpm$")
    expect_match(output$vb_artifacts, "%$")
    expect_match(output$quality, "Duration")
    expect_match(output$cleaning$html, "beats .* were flagged and replaced")
    expect_match(output$hrv, "rmssd")
    expect_match(output$hrv, "Frequency domain")
    expect_match(output$methods$html, "Analyses were performed in R")
    expect_match(tryCatch(output$params, error = conditionMessage), "No model fitted")
    for (p in c("plot_rri", "plot_psd", "plot_poincare")) expect_type(output[[p]], "list")
    # an RR-only recording has no ECG to show
    expect_match(tryCatch(output$plot_ecg, error = conditionMessage), "Open an ECG")

    session$setInputs(clean = FALSE)
    expect_null(attr(rec(), "cleaning"))
    expect_identical(output$vb_artifacts, "not cleaned")
    expect_match(output$cleaning$html, "Cleaning is off")

    session$setInputs(clean = TRUE, detect = character(), correct = "remove")
    expect_lt(nrow(rec()), nrow(simulate_rri(seed = 1)))
    expect_match(output$cleaning$html, "removed")
  })
})

test_that("the app fits models and downloads every result", {
  skip_on_cran()
  shiny::testServer(app_server(), {
    session$setInputs(source = "sim", clean = TRUE, detect = "range", correct = "spline",
                      model = "dual-logistic")
    expect_s3_class(fit(), "RRi_fit")
    expect_match(output$params, "alpha")
    expect_type(output$plot_fit, "list")
    expect_match(output$methods$html, "dual-logistic")

    f <- output$dl_clean
    d <- utils::read.csv(f)
    expect_identical(names(d), c("time", "RRi"))
    expect_equal(nrow(d), nrow(rec()))
    expect_match(basename(f), "exercise-example_rr\\.csv$")
    expect_match(paste(readLines(output$dl_params), collapse = ""), "alpha")
    expect_match(paste(readLines(output$dl_hrv), collapse = ""), "sdnn")
    m <- readLines(output$dl_methods)
    expect_match(m[1], "Analyses were performed")
    expect_true("References" %in% m)

    session$setInputs(model = "hrr")
    expect_s3_class(fit(), "hrr_fit")
    expect_match(output$params, "hrr60")
  })
})

test_that("the app writes the HTML report with the chosen cleaning", {
  skip_on_cran()
  skip_if_not_installed("rmarkdown")
  skip_if_not(rmarkdown::pandoc_available())
  shiny::testServer(app_server(), {
    session$setInputs(source = "sim", clean = TRUE, detect = "mad", correct = "linear",
                      model = "none")
    html <- paste(readLines(output$dl_report, warn = FALSE), collapse = "\n")
    expect_match(html, "exercise-example")
    expect_match(html, "detect = &quot;mad&quot;|detect = \"mad\"")
    expect_match(html, "correct = &quot;linear&quot;|correct = \"linear\"")
  })
})

test_that("the app reads ECG and FIT examples and uploaded files", {
  shiny::testServer(app_server(), {
    session$setInputs(source = "edf", clean = FALSE, model = "none")
    expect_false(is.null(data()$ecg))
    expect_s3_class(attr(rec(), "rpeaks"), "rpeaks")
    session$setInputs(ecg_window = c(0, 8))
    expect_type(output$plot_ecg, "list")
    expect_identical(data()$name, "example_ecg")

    session$setInputs(source = "fit")
    expect_equal(nrow(rec()), 375)

    # uploads keep their own name
    f <- file.path(tempdir(), "participant 07.csv")
    utils::write.csv(data.frame(RRi = simulate_rri(seed = 4)$RRi), f, row.names = FALSE)
    session$setInputs(source = "upload", kind = "rr",
                      file = data.frame(name = "participant 07.csv", datapath = f))
    expect_identical(data()$name, "participant 07")
    expect_equal(nrow(rec()), nrow(simulate_rri(seed = 4)))

    e <- simulate_ecg(seed = 2, fs = 200)
    g <- file.path(tempdir(), "lead.csv")
    writeLines(as.character(round(e$ecg, 4)), g)
    session$setInputs(kind = "ecg", fs = 200,
                      file = data.frame(name = "lead.csv", datapath = g))
    expect_equal(attr(data()$ecg, "fs"), 200)
    expect_equal(rpeak_agreement(attr(rec(), "rpeaks"), attr(e, "r_peaks"))$sensitivity, 1)
  })
})

test_that("the app opens with the recording given to cardio_app", {
  start <- CardioCurveR:::.app_input(simulate_rri(seed = 9))
  shiny::testServer(app_server(start), {
    session$setInputs(source = "start", clean = FALSE, model = "none")
    expect_equal(rec()$RRi, simulate_rri(seed = 9)$RRi)
  })
  e <- CardioCurveR:::.app_input(simulate_ecg(seed = 1))
  expect_s3_class(e$ecg, "ecg")
  expect_s3_class(e$rec, "rri")
})

test_that("the HRV and quality tables are readable", {
  r <- simulate_rri(seed = 1)
  h <- CardioCurveR:::.app_hrv(r)
  expect_identical(names(h), c("domain", "index", "value"))
  expect_setequal(unique(h$domain), c("Time domain", "Frequency domain", "Nonlinear"))
  # a short series still gives the time domain
  expect_true("Time domain" %in% CardioCurveR:::.app_hrv(r[1:40, ])$domain)
  q <- CardioCurveR:::.app_quality_table(quality_rri(r[1:100, ]))
  expect_identical(q$check, c("Duration", "Artifacts", "Longest gap", "Beats"))
  expect_match(q$result[1], "check")
  expect_match(q$limit[1], "at least 5 min")
})
