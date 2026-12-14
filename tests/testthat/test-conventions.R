# The style guide, checked. See vignettes/articles/style-guide.Rmd: every
# exported function is documented with a value, examples and related
# functions, is tested and listed on the website, and every result can be
# printed, plotted, turned into a table and described for a methods section.

exports <- sort(getNamespaceExports("CardioCurveR"))
src_root <- function() {
  for (p in c(test_path("..", ".."), test_path("..", "..", "00_pkg_src", "CardioCurveR")))
    if (file.exists(file.path(p, "DESCRIPTION")) && dir.exists(file.path(p, "R"))) return(p)
  NULL
}

rd_info <- function() {
  db <- tools::Rd_db("CardioCurveR")
  if (!length(db) && !is.null(src_root()) && dir.exists(file.path(src_root(), "man")))
    db <- tools::Rd_db(dir = src_root())
  skip_if(!length(db), "help pages are not available")
  do.call(rbind, lapply(names(db), function(f) {
    rd <- db[[f]]
    tags <- vapply(rd, function(x) attr(x, "Rd_tag"), "")
    data.frame(file = f, alias = unlist(lapply(rd[tags == "\\alias"], as.character)),
               value = "\\value" %in% tags, examples = "\\examples" %in% tags,
               seealso = "\\seealso" %in% tags)
  }))
}

test_that("every export has a help page with a value and examples", {
  info <- rd_info()
  m <- info[match(exports, info$alias), ]
  expect_false(anyNA(m$file), label = paste("undocumented:", paste(exports[is.na(m$file)], collapse = ", ")))
  expect_true(all(m$value), label = paste("no value:", paste(exports[!m$value], collapse = ", ")))
  expect_true(all(m$examples), label = paste("no examples:", paste(exports[!m$examples], collapse = ", ")))
})

test_that("every help page of a function points to related functions", {
  info <- rd_info()
  m <- info[match(exports, info$alias), ]
  expect_true(all(m$seealso), label = paste("no seealso:", paste(unique(m$file[!m$seealso]), collapse = ", ")))
})

test_that("every export is called in the tests", {
  files <- list.files(test_path(), "^test-.*\\.R$", full.names = TRUE)
  code <- paste(unlist(lapply(files, readLines, warn = FALSE)), collapse = "\n")
  called <- vapply(exports, function(e) grepl(paste0("\\b", e, "\\("), code), NA)
  expect_true(all(called), label = paste("never called in a test:", paste(exports[!called], collapse = ", ")))
})

test_that("exported names are snake_case, apart from the names kept from version 1", {
  legacy <- c("estimate_RRi_curve", "boot_RRi_parameters", "import_RRi_txt")
  bad <- setdiff(grep("^[a-z][a-z0-9_]*$", exports, value = TRUE, invert = TRUE), legacy)
  expect_identical(bad, character(), label = "names that are not snake_case")
})

test_that("the code is ASCII only (outside comments), with non-ASCII text written as \\u escapes", {
  root <- src_root()
  skip_if(is.null(root), "source files not available")
  files <- list.files(file.path(root, "R"), "\\.R$", full.names = TRUE)
  code_lines <- function(f) grep("^\\s*#", readLines(f, warn = FALSE), value = TRUE, invert = TRUE)
  bad <- files[vapply(files, function(f)
    any(grepl("[^\\x01-\\x7F]", code_lines(f), perl = TRUE)), NA)]
  expect_identical(basename(bad), character())
})

test_that("every export and article is on the website", {
  root <- src_root()
  skip_if(is.null(root) || !file.exists(file.path(root, "_pkgdown.yml")), "_pkgdown.yml not available")
  yml <- readLines(file.path(root, "_pkgdown.yml"), warn = FALSE)
  listed <- trimws(sub("^\\s*-\\s*", "", grep("^\\s{6}- ", yml, value = TRUE)))
  info <- rd_info()
  topics <- unique(info$file[info$alias %in% exports])
  topics <- sub("\\.Rd$", "", topics)
  aliases <- split(info$alias, sub("\\.Rd$", "", info$file))
  on_site <- vapply(topics, function(t) any(c(t, aliases[[t]]) %in% listed), NA)
  expect_true(all(on_site), label = paste("not in the reference index:", paste(topics[!on_site], collapse = ", ")))
  arts <- sub("\\.Rmd$", "", list.files(file.path(root, "vignettes", "articles"), "\\.Rmd$"))
  arts <- setdiff(arts, "CardioCurveR")  # the "Get started" page, linked as the intro
  linked <- vapply(arts, function(a) any(grepl(paste0("articles/", a, ".html"), yml, fixed = TRUE)), NA)
  expect_true(all(linked), label = paste("articles missing from the menu:", paste(arts[!linked], collapse = ", ")))
})

test_that("every command of the command line has help and appears in the usage", {
  usage <- paste(utils::capture.output(cardio_cli("help")), collapse = "\n")
  for (cmd in c("info", "quality", "hrv", "fit", "ecg", "clean", "plot", "regimes", "report",
                "simulate")) {
    expect_match(usage, paste0("\n  ", cmd, " "), label = cmd)
    h <- paste(utils::capture.output(st <- cardio_cli(c("help", cmd))), collapse = "\n")
    expect_identical(st, 0L, label = cmd)
    expect_match(h, cmd, label = cmd)
  }
})

# The result contract ------------------------------------------------------------
# Each row builds one result. `table` is how it becomes a data frame (tidy_fit()
# or it already is one); `exempt` names the checks a class is excused from and why.

contract <- function() {
  x <- simulate_rri(seed = 1)
  cl <- clean_rri(x)
  fit <- estimate_RRi_curve(cl)
  ecg <- simulate_ecg(rep(800, 25), seed = 1)
  st <- simulate_study(2, duration = 10, seed = 1)
  cf <- fit_cohort(st$data, st$design, progress = FALSE)
  list(
    rri = list(x, exempt = c(methods = "raw data: the steps applied to it are described instead")),
    cleaned_rri = list(cl),
    simulated_protocol = list(simulate_protocol("orthostatic", artifacts = 0.01, seed = 1)),
    ecg = list(ecg, exempt = c(methods = "raw data: the R-peak detection is described instead")),
    rpeaks = list(detect_rpeaks(ecg)),
    quality = list(quality_rri(x)),
    psd = list(psd_rri(cl)),
    ar = list(psd_ar(cl)),
    cwt = list(cwt_rri(cl)),
    hrv = list(hrv_metrics(cl, domains = "time")),
    hrv_windowed = list(hrv_windowed(cl, window = 120, step = 60)),
    dual_logistic = list(fit),
    boot = list(boot_RRi_parameters(fit, nboot = 10)),
    state = list(state_recovery(fit)),
    hrr = list(fit_hrr(cl, end = 7.5)),
    point_process = list(fit_pointprocess(window_rri(cl, 0, 3))),
    regimes = list(detect_regimes(cl)),
    study = list(st),
    cohort = list(cf),
    cohort_summary = list(cohort_summary(st$data, group = "group")),
    groups = list(compare_groups(cf, ~ group * session, random = ~ 1 | participant,
                                 parameters = "alpha")),
    state_sim = list(simulate_state(seed = 1)),
    landscape = list(state_landscape(),
                     exempt = c(methods = "a property of the model, described with the model")),
    fit_table = list(fit_table(fit), exempt = c(plot = "a table for the paper",
                                                 methods = "a table for the paper")),
    compare_fits = list(suppressWarnings(compare_fits(fit, fit_hrr(cl, end = 7.5))),
                        exempt = c(plot = "a table for the paper",
                                   methods = "described by analyses = \"comparison\""))
  )
}

check_result <- function(name, o, exempt = character()) {
  cls <- class(o)[1]
  lab <- sprintf("%s <%s>", name, cls)
  out <- utils::capture.output(print(o))
  expect_gt(length(out), 0, label = paste(lab, "prints"))
  if (!"plot" %in% names(exempt)) {
    p <- suppressMessages(plot(o))
    expect_true(inherits(p, "ggplot") || inherits(p, "patchwork"), label = paste(lab, "plots"))
  }
  if (!"table" %in% names(exempt)) {
    tb <- if (is.data.frame(o)) o else tidy_fit(o)
    expect_true(is.data.frame(tb) && nrow(tb) > 0, label = paste(lab, "gives a table"))
  }
  if (!"methods" %in% names(exempt)) {
    mt <- methods_text(o, software = FALSE)
    expect_true(nzchar(mt$text), label = paste(lab, "is described by methods_text()"))
  }
}

test_that("every result prints, plots, tabulates and is described", {
  rows <- suppressWarnings(suppressMessages(contract()))
  for (nm in names(rows)) check_result(nm, rows[[nm]][[1]], rows[[nm]]$exempt %||% character())
})

test_that("the Bayesian and latent-state results meet the contract too", {
  skip_on_cran()
  cl <- clean_rri(simulate_rri(seed = 1))
  fit <- estimate_RRi_curve(cl)
  check_result("band", fit_band(fit))
  sp <- fit_spark(window_rri(cl, 0, 5))
  check_result("spark", sp)
  check_result("spark_diagnostics", spark_diagnostics(sp))
  check_result("mixed_curve", {
    st <- simulate_study(2, sessions = "only", duration = 10, seed = 2)
    suppressWarnings(fit_mixed_curve(st$data, st$design, fixed = ~ group))
  })
})

test_that("plots follow the package theme and colours, which users can change", {
  old <- options(CardioCurveR.theme = ggplot2::theme_bw(base_size = 7),
                 CardioCurveR.colors = list(fit = "#00AA00"))
  on.exit(options(old))
  p <- plot(hrv_metrics(clean_rri(simulate_rri(seed = 1)), domains = "time"))
  expect_identical(p$theme$text$size, 7)
  expect_identical(p$layers[[2]]$aes_params$colour, "#00AA00")
  p2 <- plot(estimate_RRi_curve(clean_rri(simulate_rri(seed = 1))), which = "fit")
  expect_identical(p2$theme$text$size, 7)
})

test_that("misspelled arguments are caught by every plot, print, summary and tidy_fit method", {
  rr <- clean_rri(simulate_rri(seed = 1))
  fit <- estimate_RRi_curve(rr)
  expect_warning(plot(fit, whcih = "fit"), "did you mean `which`")
  expect_warning(tidy_fit(fit, conf_levl = 0.9), "conf_level")
  expect_warning(plot(hrv_metrics(rr, domains = "time"), metricz = "rmssd"), "metrics")
  expect_warning(plot(detect_regimes(rr), colour = 1), "ignored")
  expect_warning(summary(fit, digts = 2), "ignored")
  expect_true(inherits(theme_cardio(), "theme"))
})
