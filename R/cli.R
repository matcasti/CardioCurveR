# Command-line interface ---------------------------------------------------------

#' Use CardioCurveR from the command line
#'
#' `cardio_cli()` runs CardioCurveR from a terminal, a shell script, a
#' Makefile or a workflow manager (Snakemake, Nextflow, Slurm job arrays),
#' without writing R code. It reads one or more recordings (files or whole
#' folders, in every format [read_rri()] reads), cleans them, runs the chosen
#' analysis and writes a table to the screen or to a file. Errors in one
#' recording never stop the others: each row says whether it worked.
#'
#' Call it from a terminal with the launcher that [install_cli()] puts on your
#' path,
#' \preformatted{cardiocurver hrv recordings/ --out hrv.csv}
#' or, with no installation, through `Rscript`:
#' \preformatted{Rscript -e "CardioCurveR::cardio_cli()" --args hrv recordings/}
#'
#' @section Commands:
#' \describe{
#'   \item{`info <inputs>`}{Beats, duration, mean RR and heart rate, and the
#'     share of artifacts of each recording.}
#'   \item{`quality <inputs>`}{Quality checks of each recording
#'     ([quality_rri()]): duration, artifacts and the longest gap, with
#'     pass/fail columns. Options `--min-duration` and `--max-gap` (seconds)
#'     and `--max-artifacts`.}
#'   \item{`hrv <inputs>`}{Heart rate variability ([hrv_metrics()]); with
#'     `--window` and `--step` (seconds), over sliding windows
#'     ([hrv_windowed()]). `--domains time,frequency,nonlinear` picks the
#'     domains.}
#'   \item{`fit <inputs> --model <name>`}{Fits a model and returns its
#'     parameters with confidence intervals ([tidy_fit()]). Models:
#'     `dual-logistic` ([estimate_RRi_curve()]), `hrr` ([fit_hrr()], option
#'     `--end`), `point-process` ([fit_pointprocess()], options `--order`,
#'     `--window`), `ar` ([psd_ar()], band powers; option `--order`).}
#'   \item{`regimes <inputs>`}{Changes of regime ([detect_regimes()]), one row
#'     per segment with its regime, start, end, beats, mean RR and RMSSD.
#'     Options `--method pelt|binseg|hmm`, `--min-length` (seconds),
#'     `--n-regimes`, `--penalty mbic|bic|aic|<number>`, `--change-in
#'     meanvar|mean` and `--signal rr|hr`.}
#'   \item{`ecg <input>`}{Detects the R peaks of an ECG file (EDF, EDF+, BDF
#'     or text; [read_ecg()], [detect_rpeaks()]) and writes each beat time with
#'     its RR interval. Options `--channel` (EDF channel), `--fs` (sampling
#'     rate of a text file without time) and `--column`.}
#'   \item{`clean <input>`}{Writes the cleaned series (time, RRi) of one
#'     recording ([clean_rri()]).}
#'   \item{`plot <input> --what <name> --out <file>`}{Saves a figure (`.png`,
#'     `.pdf` or `.svg`) of `rri` (the series), `psd` (Welch spectrum), `ar`,
#'     `fit` (dual-logistic), `hrr`, `point-process`, `regimes` (with the
#'     options of `regimes`) or `ecg` (the ECG with its
#'     R peaks and RR intervals; options `--from`, `--to` in seconds). Options `--width`,
#'     `--height` (inches) and `--dpi`.}
#'   \item{`report <inputs> --out <file.html | folder>`}{Writes an HTML report
#'     of each recording ([cardio_report()]); with several inputs `--out` is a
#'     folder and each report takes the name of its file. Options `--model
#'     none|dual-logistic|hrr`, `--regimes none|pelt|binseg|hmm` and `--title`.}
#'   \item{`simulate --model rri|ipfm`}{Writes a simulated recording
#'     ([simulate_rri()], [simulate_ipfm()]); options `--duration`, `--seed`.
#'     With `--protocol <name>` the recording follows one of the
#'     [rri_protocols()] and has a `phase` column ([simulate_protocol()]);
#'     `--artifacts <share>` plants artifacts ([add_artifacts()]) marked in
#'     `true_artifact`.}
#'   \item{`help`, `version`}{Usage, and the package version.}
#' }
#'
#' @section Common options:
#' \describe{
#'   \item{`--out <file>`}{Where to write the result; the format follows the
#'     extension (`.csv`, `.tsv`, `.md`). Without it the table goes to the
#'     screen (standard output) as CSV, ready to pipe.}
#'   \item{`--format csv|tsv|md`}{Format when writing to the screen.}
#'   \item{`--unit auto|ms|s|bpm`, `--type auto|rr|peaks`,
#'     `--column <name>`, `--time-unit s|min`}{How to read the files (see
#'     [read_rri()]).}
#'   \item{`--no-clean`}{Skip artifact cleaning ([clean_rri()] is applied by
#'     default).}
#'   \item{`--max-artifacts <share>`}{Largest share of beats that cleaning may
#'     correct (default 0.05).}
#'   \item{`--recursive`, `--pattern <regex>`, `--workers <n>`}{For folders:
#'     look in subfolders, which files to take, and how many recordings to
#'     process in parallel.}
#'   \item{`--digits <n>`}{Significant digits in the output.}
#'   \item{`--quiet`}{No progress messages.}
#' }
#'
#' Options take their value after a space or an equals sign
#' (`--window 300` or `--window=300`).
#'
#' @section Exit status:
#' 0 when everything worked, 1 when the command could not run (for instance
#' a wrong option), and 3 when some recordings failed and others worked (the
#' failed ones are listed with their error in the `status` and `message`
#' columns). Tables go to standard output and messages to standard error, so
#' the output can be piped safely.
#'
#' @param args Character vector of arguments, as typed after the command name.
#'   By default those given on the command line.
#'
#' @returns The exit status (an integer), invisibly. The launcher passes it to
#'   the shell.
#'
#' @seealso [install_cli()] to put the `cardiocurver` command on your path,
#'   [rri_batch()] for the same batch processing from R.
#'
#' @examples
#' f <- tempfile(fileext = ".csv")
#' cardio_cli(c("simulate", "--model", "ipfm", "--duration", "300",
#'              "--seed", "1", "--out", f, "--quiet"))
#' cardio_cli(c("info", f))
#' cardio_cli(c("hrv", f, "--domains", "time", "--format", "md"))
#' cardio_cli(c("fit", f, "--model", "point-process", "--order", "4"))
#' @export
cardio_cli <- function(args = commandArgs(trailingOnly = TRUE)) {
  status <- tryCatch(.cli_run(as.character(args)), cardio_cli_error = function(e) {
    message("cardiocurver: error: ", conditionMessage(e))
    message("Run `cardiocurver help` for usage.")
    1L
  }, error = function(e) {
    # a reader that closed the pipe early (`| head`) is not an error
    if (grepl("SIGPIPE|broken pipe", conditionMessage(e), ignore.case = TRUE)) return(0L)
    message("cardiocurver: error: ", conditionMessage(e))
    1L
  })
  invisible(as.integer(status))
}

#' Put the `cardiocurver` command on your path
#'
#' Copies a small launcher script into a folder of your choice so that
#' `cardiocurver` can be typed in any terminal. On Windows it writes
#' `cardiocurver.cmd`. The folder must be on your `PATH`.
#'
#' @param dir Folder for the launcher, for example `"~/.local/bin"` on Linux
#'   and macOS.
#' @param overwrite Replace an existing launcher.
#' @returns The path of the launcher, invisibly.
#' @seealso [cardio_cli()].
#' @examples
#' \dontrun{
#' install_cli("~/.local/bin")
#' # then, in a terminal:  cardiocurver help
#' }
#' @export
install_cli <- function(dir, overwrite = FALSE) {
  if (!is.character(dir) || length(dir) != 1L || !nzchar(dir))
    stop("`dir` must be a single folder path.", call. = FALSE)
  .check_flag(overwrite, "overwrite")
  dir <- path.expand(dir)
  if (!dir.exists(dir) && !dir.create(dir, recursive = TRUE))
    stop(sprintf("Could not create the folder %s.", dir), call. = FALSE)
  win <- .Platform$OS.type == "windows"
  dest <- file.path(dir, if (win) "cardiocurver.cmd" else "cardiocurver")
  if (file.exists(dest) && !overwrite)
    stop(sprintf("%s already exists; use `overwrite = TRUE` to replace it.", dest), call. = FALSE)
  if (win) {
    rscript <- file.path(R.home("bin"), "Rscript.exe")
    writeLines(sprintf('@"%s" -e "quit(save = \'no\', status = CardioCurveR::cardio_cli())" --args %%*',
                       rscript), dest)
  } else {
    src <- system.file("bin", "cardiocurver", package = "CardioCurveR")
    if (!nzchar(src)) stop("The launcher was not found in the installed package.", call. = FALSE)
    file.copy(src, dest, overwrite = TRUE)
    Sys.chmod(dest, "755")
  }
  message("Installed ", dest)
  path_dirs <- strsplit(Sys.getenv("PATH"), .Platform$path.sep, fixed = TRUE)[[1]]
  if (!normalizePath(dir, mustWork = FALSE) %in% normalizePath(path_dirs, mustWork = FALSE))
    message("Add ", dir, " to your PATH to call `cardiocurver` from any folder.")
  invisible(dest)
}

# Internals --------------------------------------------------------------------

.cli_abort <- function(...) {
  stop(structure(class = c("cardio_cli_error", "error", "condition"),
                 list(message = paste0(...), call = NULL)))
}

.cli_usage <- function() {
  c("Usage: cardiocurver <command> [inputs] [options]",
    "",
    "Commands:",
    "  info <inputs>                   Beats, duration, mean RR and HR, artifacts",
    "  quality <inputs>                Quality checks (--min-duration, --max-gap)",
    "  hrv <inputs>                    HRV metrics (--domains, --window, --step)",
    "  fit <inputs> --model <name>     Parameters of dual-logistic, hrr,",
    "                                  point-process or ar (--order, --end)",
    "  ecg <input>                     R peaks of an ECG file (--channel, --fs)",
    "  clean <input>                   Cleaned series (time, RRi)",
    "  plot <input> --what <name> --out fig.png",
    "                                  rri, psd, ar, fit, hrr, point-process,",
    "                                  regimes, ecg",
    "  regimes <inputs>                Changes of regime, one row per segment",
    "                                  (--method pelt|binseg|hmm, --min-length)",
    "  report <inputs> --out <html|folder>",
    "                                  HTML report (--model, --regimes)",
    "  simulate --model rri|ipfm       Simulated recording (--duration, --seed,",
    "           --protocol <name>       --artifacts); a teaching protocol with phases",
    "  help [command] | version",
    "",
    "Inputs are files or folders. Main options:",
    "  --out <file>       .csv, .tsv or .md (default: CSV to the screen)",
    "  --format <fmt>     csv, tsv or md, when writing to the screen",
    "  --unit <u>         auto, ms, s or bpm     --type auto|rr|peaks",
    "  --column <name>    column with the data   --time-unit s|min",
    "  --no-clean         skip artifact cleaning --max-artifacts <share>",
    "  --recursive        search subfolders      --pattern <regex>",
    "  --workers <n>      parallel recordings    --digits <n>",
    "  --quiet            no progress messages",
    "",
    "Exit status: 0 ok, 1 usage error, 3 some recordings failed.",
    "More: https://matcasti.github.io/CardioCurveR/articles/command-line.html")
}

# Help for one command: `cardiocurver hrv --help` or `cardiocurver help hrv`.
.cli_help <- list(
  info = c("info <inputs>", "Beats, duration, mean RR and heart rate, and the share of artifacts.",
           character(),
           "cardiocurver info data/ --recursive --out info.csv"),
  quality = c("quality <inputs>", "Quality checks with pass/fail columns.",
              c("--min-duration <s>   shortest usable recording (300)",
                "--max-gap <s>        longest gap between beats (3)",
                "--max-artifacts <p>  largest share of artifacts (0.05)"),
              "cardiocurver quality data/ --min-duration 600 --out quality.csv"),
  hrv = c("hrv <inputs>", "Time, frequency and nonlinear HRV, whole or in sliding windows.",
          c("--domains <list>     time,frequency,nonlinear (all)",
            "--window <s>         window length in seconds, for sliding windows",
            "--step <s>           step between windows in seconds (= window)"),
          c("cardiocurver hrv participant_01.txt",
            "cardiocurver hrv data/ --domains time --workers 4 --out hrv.csv",
            "cardiocurver hrv exercise.csv --window 60 --step 30 --out windows.csv")),
  fit = c("fit <inputs> --model <name>", "Model parameters with 95% confidence intervals.",
          c("--model <name>       dual-logistic, hrr, point-process or ar",
            "--end <s>            end of exercise, for hrr",
            "--order <n>          model order, for point-process and ar",
            "--window <s>         window length, for point-process"),
          c("cardiocurver fit test.csv --model dual-logistic",
            "cardiocurver fit data/ --model hrr --end 600 --out hrr.csv")),
  ecg = c("ecg <input>", "R peaks of an ECG file (EDF, BDF or text), with each RR interval.",
          c("--channel <name>     EDF or BDF channel (the one named ECG or EKG)",
            "--fs <hz>            sampling rate of a text ECG without a time column",
            "--column <name>      column of a text ECG"),
          c("cardiocurver ecg holter.edf --out beats.csv",
            "cardiocurver ecg lead.csv --fs 500")),
  regimes = c("regimes <inputs>",
              "Changes of regime: one row per segment with its regime, times, mean RR and RMSSD.",
              c("--method <name>      pelt, binseg or hmm (pelt)",
                "--min-length <s>     shortest segment in seconds (30)",
                "--penalty <p>        mbic, bic, aic or a number (mbic)",
                "--n-regimes <n>      number of regimes (hmm: states; others: groups)",
                "--change-in <what>   meanvar or mean (meanvar)",
                "--signal <s>         rr or hr (rr)"),
              c("cardiocurver regimes test.csv",
                "cardiocurver regimes data/ --method hmm --n-regimes 3 --out regimes.csv",
                "cardiocurver plot test.csv --what regimes --method hmm --out regimes.png")),
  clean = c("clean <input>", "The cleaned series (time, RRi) of one recording.",
            c("--max-artifacts <p>  refuse recordings with a larger share of artifacts"),
            "cardiocurver clean participant_01.txt --out clean.csv"),
  plot = c("plot <input> --what <name> --out <file>", "A figure saved as .png, .pdf or .svg.",
           c("--what <name>        rri, psd, ar, fit, hrr, point-process, regimes or ecg",
             "--method <name>      pelt, binseg or hmm, for regimes",
             "--from, --to <s>     time range, for ecg",
             "--width, --height    size in inches (8 x 5.5)",
             "--dpi <n>            resolution of a .png (150)"),
           c("cardiocurver plot test.csv --what fit --out fit.png",
             "cardiocurver plot holter.edf --what ecg --from 60 --to 70 --out ecg.svg")),
  report = c("report <inputs> --out <file.html | folder>", "An HTML report of each recording.",
             c("--model <name>       none, dual-logistic or hrr (none)",
               "--regimes <method>   none, pelt, binseg or hmm (none)",
               "--title <text>       report title"),
             c("cardiocurver report test.csv --model dual-logistic --out test.html",
               "cardiocurver report data/ --regimes hmm --out reports/")),
  simulate = c("simulate --model rri|ipfm | --protocol <name>",
               "A simulated recording, to try things out or to teach.",
               c("--duration <n>       minutes for rri (20), seconds for ipfm (300)",
                 "--protocol <name>    rest, orthostatic, paced_breathing, exercise,",
                 "                     incremental or mental_stress (adds a phase column)",
                 "--artifacts <share>  share of beats turned into artifacts (marked in",
                 "                     true_artifact)",
                 "--seed <n>           random seed"),
               c("cardiocurver simulate --model rri --seed 1 --out sim.csv",
                 "cardiocurver simulate --protocol orthostatic --artifacts 0.02 --out stand.csv"))
)

.cli_command_usage <- function(cmd) {
  h <- .cli_help[[cmd]]
  opts <- h[-(1:2)]
  ex <- opts[startsWith(opts, "cardiocurver ")]
  opts <- setdiff(opts, ex)
  c(paste("Usage: cardiocurver", h[1]), "", h[2],
    if (length(opts)) c("", "Options:", paste0("  ", opts)),
    "", "Also: --out, --format, --unit, --column, --recursive, --workers and --quiet",
    "(see `cardiocurver help`).",
    "", "Examples:", paste0("  ", ex))
}

.cli_flags <- c("no-clean", "recursive", "quiet", "help")
.cli_known <- c("out", "format", "unit", "type", "column", "time-unit", "max-artifacts",
                "pattern", "workers", "digits", "domains", "window", "step", "model",
                "order", "end", "what", "width", "height", "dpi", "duration", "seed",
                "min-duration", "max-gap", "title", "channel", "fs", "from", "to",
                "method", "min-length", "penalty", "n-regimes", "change-in", "signal",
                "regimes", "protocol", "artifacts", .cli_flags)

#' Split arguments into the command, positional inputs and named options.
#' @noRd
.cli_parse <- function(args) {
  opts <- list(); pos <- character(0); i <- 1L
  while (i <= length(args)) {
    a <- args[i]
    if (a %in% c("-h", "--help")) { opts$help <- TRUE; i <- i + 1L; next }
    if (a %in% c("-v", "--version")) { opts$version <- TRUE; i <- i + 1L; next }
    if (startsWith(a, "--")) {
      key <- sub("^--", "", a); val <- NULL
      if (grepl("=", key, fixed = TRUE)) {
        val <- sub("^[^=]*=", "", key); key <- sub("=.*$", "", key)
      }
      if (!key %in% .cli_known) .cli_abort("unknown option `--", key, "`.")
      if (key %in% .cli_flags) {
        if (!is.null(val)) .cli_abort("`--", key, "` takes no value.")
        opts[[key]] <- TRUE; i <- i + 1L; next
      }
      if (is.null(val)) {
        if (i == length(args) || startsWith(args[i + 1L], "--"))
          .cli_abort("`--", key, "` needs a value.")
        val <- args[i + 1L]; i <- i + 1L
      }
      opts[[key]] <- val
    } else pos <- c(pos, a)
    i <- i + 1L
  }
  list(command = if (length(pos)) pos[1] else "help", inputs = pos[-1], opts = opts)
}

.cli_num <- function(opts, key, default = NULL, integer = FALSE) {
  v <- opts[[key]]
  if (is.null(v)) return(default)
  n <- suppressWarnings(as.numeric(v))
  if (length(n) != 1L || !is.finite(n) || (integer && n != round(n)))
    .cli_abort("`--", key, "` must be ", if (integer) "a whole number" else "a number",
               ", not `", v, "`.")
  n
}

.cli_choice <- function(opts, key, choices, default = choices[1]) {
  v <- opts[[key]] %||% default
  if (!v %in% choices)
    .cli_abort("`--", key, "` must be one of ", paste(choices, collapse = ", "), ", not `", v, "`.")
  v
}

.cli_read_args <- function(o) {
  ra <- list(unit = .cli_choice(o, "unit", c("auto", "ms", "s", "bpm")),
             type = .cli_choice(o, "type", c("auto", "rr", "peaks")),
             time_unit = .cli_choice(o, "time-unit", c("s", "min")))
  if (!is.null(o$column)) ra$column <- o$column
  ra
}

.cli_say <- function(o, ...) if (!isTRUE(o$quiet)) message(...)

.cli_run <- function(args) {
  p <- .cli_parse(args); o <- p$opts; cmd <- p$command
  if (isTRUE(o$help) || cmd %in% c("help", "-h")) {
    topic <- if (cmd %in% c("help", "-h")) p$inputs[1] else cmd
    writeLines(if (!is.na(topic %||% NA) && topic %in% names(.cli_help))
                 .cli_command_usage(topic) else .cli_usage())
    return(0L)
  }
  if (isTRUE(o$version) || cmd == "version") {
    writeLines(paste("CardioCurveR", as.character(utils::packageVersion("CardioCurveR"))))
    return(0L)
  }
  cmds <- c("info", "quality", "hrv", "fit", "regimes", "ecg", "clean", "plot", "report",
            "simulate")
  if (!cmd %in% cmds)
    .cli_abort("unknown command `", cmd, "`. Commands: ", paste(cmds, collapse = ", "), ".")
  if (cmd != "simulate" && !length(p$inputs)) .cli_abort("`", cmd, "` needs at least one input.")
  if (cmd %in% c("clean", "plot", "ecg") && length(p$inputs) != 1L)
    .cli_abort("`", cmd, "` takes exactly one input file.")
  if (cmd == "simulate" && length(p$inputs)) .cli_abort("`simulate` takes no inputs.")
  switch(cmd,
         info = .cli_batch(p, function(r) .cli_info_row(r)),
         quality = .cli_quality(p),
         report = .cli_report(p),
         hrv = .cli_hrv(p),
         fit = .cli_fit(p),
         regimes = .cli_regimes(p),
         ecg = .cli_ecg(p),
         clean = .cli_clean(p),
         plot = .cli_plot(p),
         simulate = .cli_simulate(p))
}

.cli_quality <- function(p) {
  o <- p$opts
  lim <- list(min_duration = .cli_num(o, "min-duration", 300),
              max_artifacts = .cli_num(o, "max-artifacts", 0.05),
              max_gap = .cli_num(o, "max-gap", 3))
  q <- function(r) do.call(quality_rri, c(list(r), lim))
  tryCatch(q(c(800, 810, 790)), error = function(e) .cli_abort(conditionMessage(e)))
  .cli_batch(p, q)
}

.cli_report <- function(p) {
  o <- p$opts
  if (is.null(o$out)) .cli_abort("`report` needs `--out` (an .html file, or a folder for several inputs).")
  model <- .cli_choice(o, "model", c("none", "dual-logistic", "hrr"), default = "none")
  regimes <- .cli_choice(o, "regimes", c("none", "pelt", "binseg", "hmm"), default = "none")
  read_args <- .cli_read_args(o)
  pattern <- o$pattern %||% "\\.(txt|csv|tsv|dat|rr|hrm|xlsx?|gz|fit|edf|bdf)$"
  missing <- p$inputs[!file.exists(p$inputs)]
  if (length(missing)) .cli_abort("file not found: ", paste(missing, collapse = ", "), ".")
  items <- .batch_items(p$inputs, pattern, isTRUE(o$recursive))
  if (!length(items)) .cli_abort("no recordings found in the inputs.")
  single <- length(items) == 1L && grepl("\\.html?$", o$out, ignore.case = TRUE)
  if (!single && grepl("\\.html?$", o$out, ignore.case = TRUE))
    .cli_abort("with several recordings `--out` must be a folder, not an .html file.")
  if (!single && !dir.exists(o$out)) dir.create(o$out, recursive = TRUE)
  qa <- list()
  if (!is.null(o[["min-duration"]])) qa$min_duration <- .cli_num(o, "min-duration")
  if (!is.null(o[["max-gap"]])) qa$max_gap <- .cli_num(o, "max-gap")
  if (!is.null(o[["max-artifacts"]])) qa$max_artifacts <- .cli_num(o, "max-artifacts")
  n_bad <- 0L
  for (id in names(items)) {
    out <- if (single) o$out else file.path(o$out, paste0(id, ".html"))
    ok <- tryCatch({
      cardio_report(items[[id]], file = out, model = model, regimes = regimes,
                    clean = !isTRUE(o[["no-clean"]]),
                    title = if (single) o$title else NULL, read_args = read_args,
                    quality_args = qa)
      TRUE
    }, error = function(e) {
      message(sprintf("cardiocurver: %s failed: %s", id, conditionMessage(e)))
      FALSE
    })
    if (ok) .cli_say(o, sprintf("cardiocurver: wrote %s", out)) else n_bad <- n_bad + 1L
  }
  if (n_bad == length(items)) 1L else if (n_bad) 3L else 0L
}

.cli_info_row <- function(r) {
  rr <- r$RRi[is.finite(r$RRi)]
  t <- .time_s(r)
  data.frame(beats = length(rr), duration_s = max(t, na.rm = TRUE) - min(t, na.rm = TRUE),
             mean_rr = mean(rr), sd_rr = stats::sd(rr), mean_hr = mean(60000 / rr))
}

#' Run a function over all inputs with rri_batch() and write the table.
#' @noRd
.cli_batch <- function(p, fun) {
  o <- p$opts
  clean <- !isTRUE(o[["no-clean"]])
  clean_args <- list()
  if (!is.null(o[["max-artifacts"]]))
    clean_args$max_artifacts <- .cli_num(o, "max-artifacts")
  workers <- .cli_num(o, "workers", 1, integer = TRUE)
  pattern <- o$pattern %||% "\\.(txt|csv|tsv|dat|rr|hrm|xlsx?|gz|fit|edf|bdf)$"
  read_args <- .cli_read_args(o)   # checked before any file is read
  .cli_say(o, sprintf("cardiocurver: %s on %d input(s)", p$command, length(p$inputs)))
  res <- rri_batch(p$inputs, fun = fun, pattern = pattern, recursive = isTRUE(o$recursive),
                   read_args = read_args, clean = clean, clean_args = clean_args,
                   workers = workers, progress = FALSE)
  .cli_write(res, o)
  n_bad <- length(unique(res$id[res$status != "ok"])); n <- length(unique(res$id))
  if (n_bad) return(if (n_bad == n) 1L else 3L)   # rri_batch() has already said which
  .cli_say(o, sprintf("cardiocurver: done, %d recording(s)", n))
  0L
}

.cli_hrv <- function(p) {
  o <- p$opts
  domains <- strsplit(o$domains %||% "time,frequency,nonlinear", ",", fixed = TRUE)[[1]]
  domains <- trimws(domains)
  bad <- setdiff(domains, c("time", "frequency", "nonlinear"))
  if (length(bad)) .cli_abort("unknown domain(s) in `--domains`: ", paste(bad, collapse = ", "), ".")
  window <- .cli_num(o, "window")
  if (is.null(window)) {
    if (!is.null(o$step)) .cli_abort("`--step` needs `--window`.")
    return(.cli_batch(p, function(r) hrv_metrics(r, domains = domains)))
  }
  step <- .cli_num(o, "step", window)
  .cli_batch(p, function(r) hrv_windowed(r, window = window, step = step, domains = domains))
}

.cli_models <- c("dual-logistic", "hrr", "point-process", "ar")

.cli_fit <- function(p) {
  o <- p$opts
  if (is.null(o$model)) .cli_abort("`fit` needs `--model` (", paste(.cli_models, collapse = ", "), ").")
  model <- .cli_choice(o, "model", .cli_models)
  order <- .cli_num(o, "order", integer = TRUE)
  end <- .cli_num(o, "end")
  window <- .cli_num(o, "window")
  fun <- switch(model,
    "dual-logistic" = function(r) tidy_fit(estimate_RRi_curve(r)),
    "hrr" = function(r) tidy_fit(fit_hrr(r, end = end)),
    "point-process" = function(r) tidy_fit(fit_pointprocess(r, order = order %||% 8,
                                                            window = window)),
    "ar" = function(r) {
      a <- psd_ar(r, order = order); s <- summary(a)
      data.frame(term = c(paste0(tolower(s$band), "_power"), paste0(tolower(s$band), "_peak"),
                                 "lf_hf", "order"),
                        estimate = c(s$power, s$peak,
                                     s$power[s$band == "LF"] / s$power[s$band == "HF"],
                                     attr(a, "order")))
    })
  .cli_batch(p, fun)
}

# Arguments of detect_regimes() from the command line.
.cli_regime_args <- function(o) {
  pen <- o$penalty %||% "mbic"
  if (!pen %in% c("mbic", "bic", "aic")) pen <- .cli_num(o, "penalty")
  a <- list(method = .cli_choice(o, "method", c("pelt", "binseg", "hmm")),
            change_in = .cli_choice(o, "change-in", c("meanvar", "mean")),
            signal = .cli_choice(o, "signal", c("rr", "hr")),
            penalty = pen, min_length = .cli_num(o, "min-length", 30))
  if (!is.null(o[["n-regimes"]])) a$n_regimes <- .cli_num(o, "n-regimes", integer = TRUE)
  if (a$min_length <= 0) .cli_abort("`--min-length` must be positive.")
  a
}

.cli_regimes <- function(p) {
  a <- .cli_regime_args(p$opts)
  .cli_batch(p, function(r) {
    s <- do.call(detect_regimes, c(list(r), a))$segments
    s$segment <- as.character(s$segment); s$regime <- as.character(s$regime)
    s
  })
}

.cli_read_ecg <- function(o, f) {
  if (!file.exists(f)) .cli_abort("file not found: ", f, ".")
  ch <- o$channel
  if (!is.null(ch) && grepl("^[0-9]+$", ch)) ch <- as.integer(ch)
  tryCatch(read_ecg(f, channel = ch, fs = .cli_num(o, "fs"), column = o$column),
           error = function(e) .cli_abort(conditionMessage(e)))
}

.cli_ecg <- function(p) {
  o <- p$opts
  e <- .cli_read_ecg(o, p$inputs)
  pk <- tryCatch(detect_rpeaks(e), error = function(err) .cli_abort(conditionMessage(err)))
  rr <- c(NA_real_, diff(pk$time) * 1000)
  .cli_say(o, sprintf("cardiocurver: %d R peaks, mean HR %.1f bpm", nrow(pk),
                      60000 / mean(rr, na.rm = TRUE)))
  .cli_write(data.frame(time = pk$time, RRi = rr), o)
  0L
}

.cli_clean <- function(p) {
  o <- p$opts
  f <- p$inputs
  if (!file.exists(f)) .cli_abort("file not found: ", f, ".")
  r <- do.call(read_rri, c(list(f), .cli_read_args(o)))
  if (!isTRUE(o[["no-clean"]])) {
    ca <- list()
    if (!is.null(o[["max-artifacts"]])) ca$max_artifacts <- .cli_num(o, "max-artifacts")
    r <- do.call(clean_rri, c(list(r), ca))
    .cli_say(o, sprintf("cardiocurver: %.1f%% of beats corrected",
                        100 * attr(r, "cleaning")$share_flagged))
  }
  .cli_write(data.frame(time = r$time, RRi = r$RRi), o)
  0L
}

.cli_plot <- function(p) {
  o <- p$opts
  if (is.null(o$out)) .cli_abort("`plot` needs `--out` with a .png, .pdf or .svg file.")
  ext <- tolower(tools::file_ext(o$out))
  if (!ext %in% c("png", "pdf", "svg")) .cli_abort("`--out` must end in .png, .pdf or .svg.")
  what <- .cli_choice(o, "what", c("rri", "psd", "ar", "fit", "hrr", "point-process", "regimes",
                                   "ecg"), "rri")
  f <- p$inputs
  if (!file.exists(f)) .cli_abort("file not found: ", f, ".")
  r <- if (what == "ecg") .cli_read_ecg(o, f) else do.call(read_rri, c(list(f), .cli_read_args(o)))
  if (!isTRUE(o[["no-clean"]]) && !what %in% c("rri", "ecg")) r <- clean_rri(r)
  order <- .cli_num(o, "order", integer = TRUE)
  g <- switch(what,
    rri = plot(r),
    psd = plot(psd_rri(r)),
    ar = plot(psd_ar(r, order = order)),
    fit = plot(estimate_RRi_curve(r)),
    regimes = plot(do.call(detect_regimes, c(list(r), .cli_regime_args(o)))),
    hrr = plot(fit_hrr(r, end = .cli_num(o, "end"))),
    "point-process" = plot(fit_pointprocess(r, order = order %||% 8, window = .cli_num(o, "window"))),
    ecg = plot_ecg(r, from = .cli_num(o, "from"), to = .cli_num(o, "to"), tachogram = TRUE))
  w <- .cli_num(o, "width", 8); h <- .cli_num(o, "height", 5.5); dpi <- .cli_num(o, "dpi", 150)
  if (w <= 0 || h <= 0 || dpi <= 0) .cli_abort("`--width`, `--height` and `--dpi` must be positive.")
  # svglite when installed, otherwise the base (cairo) svg device
  device <- if (ext == "svg" && !requireNamespace("svglite", quietly = TRUE)) grDevices::svg
  ggplot2::ggsave(o$out, g, width = w, height = h, dpi = dpi, device = device)
  if (!file.exists(o$out) || file.size(o$out) == 0)
    .cli_abort(sprintf("Could not write `%s`; this R has no working %s device.", o$out, ext))
  .cli_say(o, "cardiocurver: saved ", o$out)
  0L
}

.cli_simulate <- function(p) {
  o <- p$opts
  seed <- .cli_num(o, "seed", integer = TRUE)
  art <- .cli_num(o, "artifacts")
  if (!is.null(o$protocol)) {
    if (!is.null(o$model)) .cli_abort("give `--model` or `--protocol`, not both.")
    pr <- .cli_choice(o, "protocol", names(rri_protocols()))
    r <- tryCatch(simulate_protocol(pr, artifacts = art %||% 0, seed = seed),
                  error = function(e) .cli_abort(conditionMessage(e)))
  } else {
    model <- .cli_choice(o, "model", c("rri", "ipfm"), "rri")
    r <- tryCatch(if (model == "rri") {
      simulate_rri(duration = .cli_num(o, "duration", 20), seed = seed, artifacts = art %||% 0.01)
    } else add_artifacts(simulate_ipfm(duration = .cli_num(o, "duration", 300), seed = seed),
                         rate = art %||% 0), error = function(e) .cli_abort(conditionMessage(e)))
  }
  t <- r$time
  if (identical(attr(r, "time_unit"), "min")) t <- t * 60
  out <- data.frame(time = t, RRi = r$RRi)
  if (!is.null(r$phase)) out$phase <- as.character(r$phase)
  if (!is.null(art)) out$true_artifact <- r$true_artifact
  .cli_write(out, o)
  .cli_say(o, sprintf("cardiocurver: simulated %d beats (time in seconds)", nrow(r)))
  0L
}

#' Write a table to --out or to standard output.
#' @noRd
.cli_write <- function(d, o) {
  digits <- .cli_num(o, "digits", 6, integer = TRUE)
  fmt <- if (!is.null(o$out)) {
    e <- tolower(tools::file_ext(o$out))
    if (!e %in% c("csv", "tsv", "md", "txt"))
      .cli_abort("`--out` must end in .csv, .tsv or .md.")
    if (e == "txt") "tsv" else e
  } else .cli_choice(o, "format", c("csv", "tsv", "md"))
  # round measured values, never counts
  num <- vapply(d, function(v) is.numeric(v) && any(v != round(v), na.rm = TRUE), logical(1))
  d[num] <- lapply(d[num], signif, digits = digits)
  con <- if (is.null(o$out)) stdout() else o$out
  if (fmt == "md") {
    cells <- as.data.frame(lapply(d, function(v) { v <- as.character(v); v[is.na(v)] <- ""; v }))
    lines <- c(paste0("| ", paste(names(d), collapse = " | "), " |"),
               paste0("|", paste(rep("---", ncol(d)), collapse = "|"), "|"),
               apply(cells, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
    writeLines(lines, con)
  } else {
    utils::write.table(d, con, sep = if (fmt == "csv") "," else "\t", row.names = FALSE,
                       quote = fmt == "csv", na = "")
  }
  if (!is.null(o$out)) .cli_say(o, "cardiocurver: wrote ", o$out)
  invisible(NULL)
}
