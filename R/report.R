#' Write an HTML report of one recording
#'
#' Produces a single, self-contained HTML file that documents a recording from
#' raw data to results: where the data came from, the quality checks, the
#' cleaning, the tachogram, HRV indices, the spectrum and Poincaré plot, an
#' optional model fit with its parameter table, optional changes of regime
#' ([detect_regimes()]), a draft methods paragraph with
#' references, and the R and package versions used. Send it to a colleague,
#' attach it to a lab notebook or keep one per participant.
#'
#' Rendering needs the \pkg{rmarkdown} and \pkg{knitr} packages and pandoc
#' (bundled with RStudio). Sections that cannot be computed for a recording,
#' for example a spectrum of a very short series, say why instead of stopping
#' the report.
#'
#' @param x A file path (read with [read_rri()]), an [rri] object, a data frame
#'   with RR intervals or a numeric vector of RR intervals in ms.
#' @param file Path of the HTML file to write. There is no default, so
#'   nothing is written unless you name a file.
#' @param model Model to fit and report: `"none"` (default), `"dual-logistic"`
#'   ([estimate_RRi_curve()]) or `"hrr"` ([fit_hrr()]).
#' @param regimes Add a section on changes of regime found by
#'   [detect_regimes()] with this method: `"none"` (default), `"pelt"`,
#'   `"binseg"` or `"hmm"`.
#' @param clean Clean the recording with [clean_rri()] first (default `TRUE`).
#' @param clean_args List of arguments for [clean_rri()], such as
#'   `list(detect = "mad", correct = "linear")`; the report states them.
#' @param title Report title; defaults to the file name.
#' @param read_args List of arguments for [read_rri()] when `x` is a path.
#' @param quality_args List of limits for [quality_rri()].
#' @param quiet Suppress rendering messages (default `TRUE`).
#'
#' @returns The path of the report, invisibly.
#'
#' @seealso [quality_rri()], [methods_text()], [fit_table()]; the `report`
#'   command of [cardio_cli()] writes the same report from a terminal.
#'
#' @examples
#' \donttest{
#' if (rmarkdown::pandoc_available()) {
#'   rr <- simulate_rri(seed = 1)
#'   out <- cardio_report(rr, file = file.path(tempdir(), "report.html"),
#'                        model = "dual-logistic", regimes = "hmm",
#'                        title = "Participant 01")
#'   file.exists(out)
#' }
#' }
#'
#' @export
cardio_report <- function(x, file,
                          model = c("none", "dual-logistic", "hrr"),
                          regimes = c("none", "pelt", "binseg", "hmm"), clean = TRUE,
                          clean_args = list(),
                          title = NULL, read_args = list(), quality_args = list(),
                          quiet = TRUE) {
  model <- match.arg(model)
  regimes <- match.arg(regimes)
  .check_flag(clean, "clean")
  .check_flag(quiet, "quiet")
  if (missing(file))
    stop("`file` is required: name the HTML file to write.", call. = FALSE)
  if (!is.character(file) || length(file) != 1L || !nzchar(file))
    stop("`file` must be one file path.", call. = FALSE)
  if (!grepl("\\.html?$", file, ignore.case = TRUE))
    stop("`file` must end in .html.", call. = FALSE)
  if (!is.list(read_args) || !is.list(quality_args) || !is.list(clean_args))
    stop("`read_args`, `quality_args` and `clean_args` must be lists.", call. = FALSE)
  if (length(clean_args) && (is.null(names(clean_args)) || any(!nzchar(names(clean_args)))))
    stop("`clean_args` must be a named list.", call. = FALSE)
  for (p in c("rmarkdown", "knitr"))
    if (!requireNamespace(p, quietly = TRUE))
      stop(sprintf("Package '%s' is needed for reports: install.packages(\"%s\").", p, p),
           call. = FALSE)
  if (!rmarkdown::pandoc_available())
    stop("Pandoc is needed for reports; it comes with RStudio or from https://pandoc.org.",
         call. = FALSE)

  source <- NULL
  if (is.character(x) && length(x) == 1L) {
    if (!file.exists(x)) stop("File not found: ", x, call. = FALSE)
    source <- list(path = normalizePath(x), md5 = unname(tools::md5sum(x)),
                   size = file.size(x))
    rec <- do.call(read_rri, c(list(x), read_args))
    title <- title %||% basename(x)
  } else {
    rec <- .as_rri_input(x)
    title <- title %||% "RR recording"
  }
  if (!is.character(title) || length(title) != 1L)
    stop("`title` must be one character string.", call. = FALSE)

  out_dir <- dirname(file)
  if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)
  work <- tempfile("cardio_report_")
  dir.create(work)
  on.exit(unlink(work, recursive = TRUE), add = TRUE)
  rmd <- file.path(work, "cardio_report.Rmd")
  file.copy(system.file("report", "cardio_report.Rmd", package = "CardioCurveR"), rmd)

  params <- list(rec = rec, clean = clean, model = model, regimes = regimes, title = title,
                 source = source,
                 quality_args = quality_args, clean_args = clean_args)
  out <- rmarkdown::render(rmd, output_file = basename(file), output_dir = work,
                           intermediates_dir = work, params = params, envir = new.env(),
                           quiet = quiet)
  if (!file.copy(out, file, overwrite = TRUE))
    stop("Could not write ", file, call. = FALSE)
  invisible(normalizePath(file))
}
