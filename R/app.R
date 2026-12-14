#' Analyse a recording in an interactive app
#'
#' Opens a point-and-click app for colleagues who do not write R code. Load a
#' recording (any file [read_rri()] reads, an ECG in EDF, BDF or text, or one
#' of the examples), choose how to clean it, and look at the quality checks,
#' the tachogram, HRV indices, the spectrum, the Poincaré plot and a model fit.
#' Everything shown can be downloaded: the cleaned series, the HRV table, the
#' model parameters, a draft methods paragraph and the full HTML report of
#' [cardio_report()].
#'
#' The app runs on your own computer; files are never uploaded anywhere. It
#' needs the \pkg{shiny} and \pkg{bslib} packages, and the HTML report also
#' needs \pkg{rmarkdown} and pandoc.
#'
#' @param x Optional recording to open with: a file path, an [rri] object, an
#'   [ecg] object, a data frame with RR intervals or a numeric vector of RR
#'   intervals in ms.
#' @param ... Further arguments passed to [shiny::shinyApp()], such as
#'   `options = list(port = 4321)`.
#'
#' @returns A Shiny app object. It opens when printed, which is what happens
#'   when you call `cardio_app()` at the console; pass it to [shiny::runApp()]
#'   to run it from a script.
#'
#' @seealso [cardio_report()] writes the same report without the app;
#'   [cardio_cli()] runs the analysis from a terminal.
#'
#' @examples
#' if (interactive() && requireNamespace("shiny", quietly = TRUE) &&
#'     requireNamespace("bslib", quietly = TRUE)) {
#'   cardio_app()
#'   # open it with your own data
#'   cardio_app(simulate_rri(seed = 2))
#' }
#'
#' @export
cardio_app <- function(x = NULL, ...) {
  for (p in c("shiny", "bslib"))
    if (!requireNamespace(p, quietly = TRUE))
      stop(sprintf("Package '%s' is needed for the app: install.packages(\"%s\").", p, p),
           call. = FALSE)
  start <- if (!is.null(x)) .app_input(x) else NULL
  shiny::shinyApp(.app_ui(has_data = !is.null(start)), .app_server(start), ...)
}

#' Turn the argument of cardio_app() into a recording.
#' @noRd
.app_input <- function(x) {
  if (is.character(x) && length(x) == 1L) {
    if (!file.exists(x)) stop("File not found: ", x, call. = FALSE)
    return(.app_read(x, basename(x)))
  }
  if (inherits(x, "ecg"))
    return(list(rec = ecg_to_rri(x), ecg = x, name = "ECG"))
  list(rec = .as_rri_input(x), ecg = NULL, name = "Recording")
}

#' Read a file for the app: an ECG becomes RR intervals, anything else goes to
#' read_rri().
#' @noRd
.app_read <- function(path, name, kind = "rr", fs = NULL) {
  stem <- tools::file_path_sans_ext(name)
  if (.is_edf(path) || identical(kind, "ecg")) {
    e <- read_ecg(path, fs = fs)
    return(list(rec = ecg_to_rri(e), ecg = e, name = stem))
  }
  list(rec = read_rri(path), ecg = NULL, name = stem)
}

#' The example recordings offered in the app.
#' @noRd
.app_examples <- function() {
  c("Exercise test (simulated RR)" = "sim",
    "Garmin FIT file (rest)" = "fit",
    "ECG in an EDF file" = "edf",
    "Teaching: rest" = "p_rest",
    "Teaching: active standing" = "p_orthostatic",
    "Teaching: paced breathing" = "p_paced_breathing",
    "Teaching: incremental exercise" = "p_incremental",
    "Teaching: mental stress" = "p_mental_stress")
}

.app_example <- function(which) {
  if (startsWith(which, "p_")) {
    p <- sub("^p_", "", which)
    return(list(rec = simulate_protocol(p, artifacts = 0.01, seed = 1), ecg = NULL,
                name = paste0(gsub("_", "-", p), "-example")))
  }
  switch(which,
         sim = list(rec = simulate_rri(seed = 1), ecg = NULL, name = "exercise-example"),
         fit = .app_read(system.file("extdata", "example_hrv.fit", package = "CardioCurveR"),
                         "example_hrv.fit"),
         edf = .app_read(system.file("extdata", "example_ecg.edf", package = "CardioCurveR"),
                         "example_ecg.edf"))
}

#' User interface of cardio_app().
#' @noRd
.app_ui <- function(has_data = FALSE) {
  col <- cardio_colors()
  theme <- bslib::bs_theme(version = 5, primary = col[["fit"]], secondary = col[["signal"]],
                           danger = col[["artifact"]], info = col[["hf"]],
                           warning = col[["lf"]], "navbar-bg" = col[["fit"]],
                           base_font = bslib::font_collection("system-ui", "-apple-system",
                                                              "Segoe UI", "Roboto",
                                                              "Helvetica Neue", "Arial",
                                                              "sans-serif"))
  choices <- c(if (has_data) c("The recording you opened" = "start"), .app_examples(),
               "Upload a file" = "upload")
  sidebar <- bslib::sidebar(
    width = 300,
    shiny::selectInput("source", "Data", choices = choices),
    shiny::conditionalPanel(
      "input.source == 'upload'",
      shiny::fileInput("file", NULL, buttonLabel = "Choose file",
                       placeholder = "RR text, Excel, FIT, EDF, ECG"),
      shiny::radioButtons("kind", "The file holds", inline = TRUE,
                          c("RR intervals" = "rr", "an ECG" = "ecg")),
      shiny::conditionalPanel(
        "input.kind == 'ecg'",
        shiny::numericInput("fs", "Sampling rate (Hz), if the file has no time column",
                            value = NA, min = 50, step = 1)
      )
    ),
    shiny::checkboxInput("clean", "Clean artifacts", TRUE),
    shiny::conditionalPanel(
      "input.clean",
      shiny::checkboxGroupInput("detect", "Detect with",
                                c("Physiological range" = "range",
                                  "Change from neighbours" = "percent",
                                  "Robust deviation (MAD)" = "mad"),
                                selected = c("range", "percent", "mad")),
      shiny::selectInput("correct", "Replace flagged beats by",
                         c("Spline interpolation" = "spline", "Linear interpolation" = "linear",
                           "Local median" = "median", "Removing them" = "remove"))
    ),
    shiny::selectInput("model", "Model",
                       c("None" = "none", "Dual-logistic (exercise and recovery)" = "dual-logistic",
                         "Heart rate recovery" = "hrr")),
    shiny::hr(),
    shiny::downloadButton("dl_report", "HTML report", class = "btn-primary w-100"),
    shiny::helpText("Files stay on this computer.")
  )
  card <- function(title, ...) bslib::card(full_screen = TRUE, bslib::card_header(title), ...)
  bslib::page_navbar(
    title = "CardioCurveR", theme = theme, sidebar = sidebar, fillable = FALSE,
    bslib::nav_panel(
      "Recording",
      bslib::layout_columns(
        fill = FALSE, col_widths = c(3, 3, 3, 3),
        bslib::value_box("Beats", shiny::textOutput("vb_beats")),
        bslib::value_box("Duration", shiny::textOutput("vb_duration")),
        bslib::value_box("Mean heart rate", shiny::textOutput("vb_hr")),
        bslib::value_box("Beats corrected", shiny::textOutput("vb_artifacts"))
      ),
      card("Tachogram", shiny::plotOutput("plot_rri", height = "360px")),
      bslib::layout_columns(
        col_widths = c(6, 6),
        card("Quality checks", shiny::tableOutput("quality")),
        card("Cleaning", shiny::uiOutput("cleaning"))
      )
    ),
    bslib::nav_panel(
      "HRV",
      bslib::layout_columns(
        col_widths = c(6, 6),
        card("Power spectrum", shiny::plotOutput("plot_psd", height = "320px")),
        card("Poincar\u00e9 plot", shiny::plotOutput("plot_poincare", height = "320px"))
      ),
      card("HRV indices", shiny::tableOutput("hrv"),
           shiny::downloadButton("dl_hrv", "Download table (CSV)", class = "btn-sm"))
    ),
    bslib::nav_panel(
      "Model",
      card("Fitted curve", shiny::plotOutput("plot_fit", height = "380px")),
      card("Parameters", shiny::tableOutput("params"),
           shiny::downloadButton("dl_params", "Download parameters (CSV)", class = "btn-sm"))
    ),
    bslib::nav_panel(
      "Regimes",
      bslib::layout_columns(
        fill = FALSE, col_widths = c(4, 4, 4),
        shiny::selectInput("reg_method", "Method",
                           c("Recurring states (hidden Markov)" = "hmm",
                             "Exact search (PELT)" = "pelt",
                             "Binary segmentation" = "binseg")),
        shiny::numericInput("reg_min", "Shortest segment (s)", value = 30, min = 5, step = 5),
        shiny::selectInput("reg_n", "Number of regimes",
                           c("Chosen from the data" = "auto", "2" = "2", "3" = "3", "4" = "4"))
      ),
      shiny::checkboxInput("reg_include", "Add the regimes to the methods text and the report", FALSE),
      card("Changes of regime", shiny::plotOutput("plot_regimes", height = "380px")),
      card("Segments", shiny::tableOutput("regimes"),
           shiny::downloadButton("dl_regimes", "Download segments (CSV)", class = "btn-sm"))
    ),
    bslib::nav_panel(
      "ECG",
      card("ECG and detected R peaks",
           shiny::sliderInput("ecg_window", "Seconds shown", min = 0, max = 30,
                              value = c(0, 10), step = 1, width = "100%"),
           shiny::plotOutput("plot_ecg", height = "420px"))
    ),
    bslib::nav_panel(
      "Methods and downloads",
      card("Draft methods paragraph", shiny::uiOutput("methods"),
           shiny::downloadButton("dl_methods", "Download text", class = "btn-sm")),
      card("Downloads",
           shiny::p("The cleaned series, ready for any other program, and the full",
                    "report with every table and figure."),
           shiny::div(class = "d-flex gap-2 flex-wrap",
                      shiny::downloadButton("dl_clean", "Cleaned RR intervals (CSV)"),
                      shiny::downloadButton("dl_report2", "HTML report")))
    ),
    bslib::nav_spacer(),
    bslib::nav_item(shiny::a("Help", href = "https://matcasti.github.io/CardioCurveR/",
                             target = "_blank"))
  )
}

#' Server of cardio_app(); `start` is a recording given to cardio_app().
#' @noRd
.app_server <- function(start = NULL) {
  force(start)
  function(input, output, session) {
    if (!is.null(start)) shiny::updateSelectInput(session, "source", selected = "start")

    data <- shiny::reactive({
      src <- input$source %||% if (is.null(start)) "sim" else "start"
      if (src == "start") return(start)
      if (src != "upload") return(.app_example(src))
      shiny::req(input$file)
      fs <- input$fs
      if (is.null(fs) || is.na(fs)) fs <- NULL
      tryCatch(.app_read(input$file$datapath, input$file$name, input$kind %||% "rr", fs),
               error = function(e) {
                 shiny::showNotification(paste("Could not read the file:", conditionMessage(e)),
                                         type = "error", duration = NULL)
                 shiny::req(FALSE)
               })
    })
    raw <- shiny::reactive(data()$rec)
    clean_args <- shiny::reactive({
      if (!isTRUE(input$clean)) return(NULL)
      det <- input$detect
      if (!length(det)) det <- c("range", "percent", "mad")
      list(detect = det, correct = input$correct %||% "spline")
    })
    rec <- shiny::reactive({
      a <- clean_args()
      if (is.null(a)) return(raw())
      withCallingHandlers(
        do.call(clean_rri, c(list(raw(), max_artifacts = 1), a)),
        warning = function(w) {
          shiny::showNotification(conditionMessage(w), type = "warning")
          invokeRestart("muffleWarning")
        })
    })
    quality <- shiny::reactive(quality_rri(raw()))
    psd <- shiny::reactive(tryCatch(psd_rri(rec()), error = function(e) NULL))
    hrv <- shiny::reactive(.app_hrv(rec()))
    fit <- shiny::reactive({
      m <- input$model %||% "none"
      if (m == "none") return(NULL)
      tryCatch(switch(m, "dual-logistic" = estimate_RRi_curve(rec()), hrr = fit_hrr(rec())),
               error = function(e) structure(list(message = conditionMessage(e)),
                                             class = "app_error"))
    })
    regimes <- shiny::reactive({
      n <- input$reg_n %||% "auto"
      m <- input$reg_min %||% 30
      shiny::validate(shiny::need(is.numeric(m) && is.finite(m) && m > 0,
                                  "Set a shortest segment above 0 s."))
      # A short recording or a hint about artifacts is no reason to warn in the app
      tryCatch(suppressWarnings(suppressMessages(
        detect_regimes(rec(), method = input$reg_method %||% "hmm", min_length = m,
                       n_regimes = if (n == "auto") NULL else as.integer(n)))),
               error = function(e) structure(list(message = conditionMessage(e)),
                                             class = "app_error"))
    })
    params <- shiny::reactive({
      f <- fit()
      if (is.null(f) || inherits(f, "app_error")) return(NULL)
      tidy_fit(f)
    })
    methods <- shiny::reactive({
      f <- fit()
      objs <- list(if (!is.null(clean_args())) rec() else raw(), quality(), psd(),
                   if (!is.null(f) && !inherits(f, "app_error")) f,
                   if (isTRUE(input$reg_include) && !inherits(regimes(), "app_error")) regimes())
      do.call(methods_text, Filter(Negate(is.null), objs))
    })
    name <- shiny::reactive(data()$name %||% "recording")

    # value boxes
    output$vb_beats <- shiny::renderText(format(nrow(raw()), big.mark = ","))
    output$vb_duration <- shiny::renderText(.fmt_duration(quality()$duration_s))
    output$vb_hr <- shiny::renderText(sprintf("%.0f bpm", quality()$mean_hr))
    output$vb_artifacts <- shiny::renderText({
      cl <- attr(rec(), "cleaning")
      if (is.null(cl)) "not cleaned" else sprintf("%.1f%%", 100 * cl$share_flagged)
    })

    output$plot_rri <- shiny::renderPlot(plot(rec()), res = 96)
    output$quality <- shiny::renderTable(.app_quality_table(quality()), striped = TRUE)
    output$cleaning <- shiny::renderUI({
      cl <- attr(rec(), "cleaning")
      if (is.null(cl)) return(shiny::p("Cleaning is off: the series is shown as recorded."))
      shiny::tagList(
        shiny::p(sprintf("%d of %d beats (%.1f%%) were flagged and %s.", cl$n_flagged,
                         cl$n_beats, 100 * cl$share_flagged,
                         if (identical(clean_args()$correct, "remove")) "removed" else
                           "replaced")),
        shiny::p(class = "text-muted",
                 "In the tachogram, crosses mark the original values and dots their corrections.")
      )
    })

    output$plot_psd <- shiny::renderPlot({
      p <- psd()
      shiny::validate(shiny::need(!is.null(p), "The recording is too short for a spectrum."))
      plot(p)
    }, res = 96)
    output$plot_poincare <- shiny::renderPlot(plot_poincare(rec()), res = 96)
    output$hrv <- shiny::renderTable(hrv(), striped = TRUE, digits = 2)

    output$plot_fit <- shiny::renderPlot({
      f <- fit()
      shiny::validate(shiny::need(!is.null(f), "Choose a model in the sidebar."))
      shiny::validate(shiny::need(!inherits(f, "app_error"),
                                  paste("The model could not be fitted:", f$message)))
      plot(f)
    }, res = 96)
    output$params <- shiny::renderTable({
      p <- params()
      shiny::validate(shiny::need(!is.null(p), "No model fitted."))
      p
    }, striped = TRUE, digits = 3)

    output$plot_regimes <- shiny::renderPlot({
      r <- regimes()
      shiny::validate(shiny::need(!inherits(r, "app_error"),
                                  paste("Regimes could not be detected:", r$message)))
      plot(r)
    }, res = 96)
    regime_table <- shiny::reactive({
      r <- regimes()
      if (inherits(r, "app_error")) return(data.frame(note = r$message))
      st <- r$segments
      st$segment <- as.character(st$segment); st$regime <- as.character(st$regime)
      st
    })
    output$regimes <- shiny::renderTable(regime_table(), striped = TRUE, digits = 1)

    shiny::observe({
      e <- data()$ecg
      if (is.null(e)) return()
      end <- max(e$time)
      shiny::updateSliderInput(session, "ecg_window", max = ceiling(end),
                               value = c(0, min(10, ceiling(end))))
    })
    output$plot_ecg <- shiny::renderPlot({
      e <- data()$ecg
      shiny::validate(shiny::need(!is.null(e),
                                  "Open an ECG (EDF, BDF or text) to see the detected R peaks."))
      w <- input$ecg_window %||% c(0, 10)
      w[2] <- min(w[2], max(e$time))
      if (w[2] <= w[1]) w <- c(0, max(e$time))
      plot_ecg(e, peaks = attr(data()$rec, "rpeaks"), from = w[1], to = w[2], tachogram = TRUE)
    }, res = 96)

    output$methods <- shiny::renderUI({
      m <- methods()
      shiny::tagList(shiny::p(m$text),
                     shiny::tags$ol(class = "small text-muted", lapply(m$references, shiny::tags$li)))
    })

    # downloads
    csv <- function(stub, value) shiny::downloadHandler(
      filename = function() sprintf("%s_%s.csv", name(), stub),
      content = function(file) utils::write.csv(value(), file, row.names = FALSE))
    output$dl_clean <- csv("rr", function() as.data.frame(rec())[, c("time", "RRi")])
    output$dl_hrv <- csv("hrv", hrv)
    output$dl_regimes <- csv("regimes", regime_table)
    output$dl_params <- csv("parameters", function() {
      p <- params()
      if (is.null(p)) data.frame(note = "No model fitted") else p
    })
    output$dl_methods <- shiny::downloadHandler(
      filename = function() sprintf("%s_methods.txt", name()),
      content = function(file) {
        m <- methods()
        writeLines(c(m$text, "", "References", m$references), file)
      })
    report <- shiny::downloadHandler(
      filename = function() sprintf("%s_report.html", name()),
      content = function(file) {
        model <- input$model %||% "none"
        if (inherits(fit(), "app_error")) model <- "none"
        shiny::withProgress(message = "Writing the report", value = 0.3, {
          cardio_report(raw(), file = file, model = model, clean = !is.null(clean_args()),
                        clean_args = clean_args() %||% list(), title = name(),
                        regimes = if (isTRUE(input$reg_include)) input$reg_method %||% "hmm" else "none")
        })
      })
    output$dl_report <- report
    output$dl_report2 <- report

    # values that tests (and curious users) can reach
    invisible(list(data = data, rec = rec, fit = fit, regimes = regimes))
  }
}

#' HRV indices as a two-column table, grouped by domain.
#' @noRd
.app_hrv <- function(rec) {
  doms <- c(time = "Time domain", frequency = "Frequency domain", nonlinear = "Nonlinear")
  rows <- lapply(names(doms), function(d) {
    v <- tryCatch(hrv_metrics(rec, domains = d), error = function(e) NULL)
    if (is.null(v)) return(NULL)
    v <- unlist(v[1, vapply(v, is.numeric, logical(1)), drop = FALSE])
    data.frame(domain = doms[[d]], index = names(v), value = unname(v))
  })
  do.call(rbind, rows)
}

#' Quality checks as a readable table.
#' @noRd
.app_quality_table <- function(q) {
  lim <- attr(q, "limits")
  mark <- function(ok) if (isTRUE(ok)) "\u2713 ok" else "\u2717 check"
  data.frame(
    check = c("Duration", "Artifacts", "Longest gap", "Beats"),
    value = c(.fmt_duration(q$duration_s), sprintf("%.1f%%", q$artifact_pct),
              sprintf("%.2f s", q$longest_gap_s),
              sprintf("%d (%d missing)", q$n_beats, q$n_missing)),
    limit = c(sprintf("at least %s", .fmt_duration(lim$min_duration)),
              sprintf("at most %.1f%%", 100 * lim$max_artifacts),
              sprintf("at most %.1f s", lim$max_gap), ""),
    result = c(mark(q$ok_duration), mark(q$ok_artifacts), mark(q$ok_gap), "")
  )
}
