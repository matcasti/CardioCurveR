#' Read RR intervals from a file
#'
#' Reads RR intervals from the export formats of chest straps, watches, ECG
#' software and spreadsheets, and returns an [rri] object. Nothing is removed
#' or corrected on reading; use [clean_rri()] afterwards so every step stays
#' explicit. To read and process many files at once, see [rri_batch()].
#'
#' Supported layouts, detected automatically:
#' * one value per line, with or without a header (the plain RR export of most
#'   chest straps and HRV apps);
#' * all values on one line separated by commas, semicolons or spaces;
#' * delimited tables (comma, semicolon, tab or space) with several columns; the
#'   RR column is found by name (`RR`, `RRi`, `IBI`, `NN`, `RR-interval [ms]`,
#'   ...) or given in `column`;
#' * Polar `.hrm` files (the `[HRData]` section) and the RR export of Polar
#'   Sensor Logger;
#' * Garmin `.fit` files with HRV (beat-to-beat) logging turned on;
#' * ECG in EDF, EDF+ or BDF files: the R peaks are detected with
#'   [detect_rpeaks()] and turned into RR intervals ([ecg_to_rri()]), with
#'   `column` naming the ECG channel if needed;
#' * decimal commas (`0,812`), as written by spreadsheets in many locales;
#' * gzip-compressed files (`.gz`) and, if the `readxl` package is installed,
#'   Excel files (`.xlsx`, `.xls`).
#'
#' Values can be RR intervals in milliseconds or seconds, beat-to-beat heart
#' rate (bpm) or R-peak times (an increasing series of beat times, as written by
#' ECG peak detectors), see `unit` and `type`. A unit written in the column
#' header (`[ms]`, `(s)`, `bpm`) is used when `unit = "auto"`.
#'
#' @param file Path to the file.
#' @param column Name or position of the RR column. Detected when `NULL`.
#' @param time_column Name or position of a column with beat times or
#'   timestamps (numbers in seconds, or date-times). When `NULL` a column named
#'   `time` or `t`, or whose name contains "time" or "stamp", is used if
#'   present; otherwise times are the cumulative sum of the intervals.
#' @param unit Unit of the values: `"auto"`, `"ms"`, `"s"` or `"bpm"`.
#' @param type `"rr"` for intervals, `"peaks"` for R-peak times, or `"auto"`
#'   (a strictly increasing series of at least 10 values is read as peak times).
#' @param time_unit Unit of the `time` column of the result: `"s"` or `"min"`.
#' @param sheet Sheet of an Excel file.
#' @param ... Further arguments passed to [data.table::fread()].
#'
#' @returns An [rri] object. The attribute `source` holds the file path and, when
#'   the file had date-time stamps, `start_time` holds the first one. Columns
#'   named `phase`, `segment`, `regime` or `true_artifact` (as written by
#'   [simulate_protocol()], [segment_rri()] or [detect_regimes()]) are kept.
#'
#' @seealso [rri_batch()] for many files, [clean_rri()] to correct artifacts.
#'
#' @examples
#' path <- tempfile(fileext = ".txt")
#' writeLines(as.character(round(sim_RRi$RRi_simulated[1:200])), path)
#' read_rri(path)
#'
#' # Semicolon table with a header unit and decimal commas
#' path2 <- tempfile(fileext = ".csv")
#' writeLines(c("beat;RR-interval [s]", "1;0,812", "2;0,798", "3;0,805"), path2)
#' read_rri(path2)
#'
#' @export
read_rri <- function(file, column = NULL, time_column = NULL,
                     unit = c("auto", "ms", "s", "bpm"), type = c("auto", "rr", "peaks"),
                     time_unit = c("s", "min"), sheet = 1, ...) {
  if (!is.character(file) || length(file) != 1L)
    stop("`file` must be a single path.", call. = FALSE)
  if (!file.exists(file)) stop(sprintf("File not found: %s", file), call. = FALSE)
  unit <- match.arg(unit); type <- match.arg(type); time_unit <- match.arg(time_unit)

  if (grepl("\\.fit$", file, ignore.case = TRUE)) {
    out <- as_rri(.read_fit_rr(file), unit = "ms", time_unit = time_unit)
    attr(out, "source") <- normalizePath(file)
    return(out)
  }
  if (.is_edf(file)) {
    return(ecg_to_rri(read_ecg(file, channel = column), time_unit = time_unit))
  }

  df <- .read_table(file, sheet, ...)
  if (!ncol(df) || !nrow(df)) stop("The file holds no data.", call. = FALSE)
  if (is.numeric(column)) column <- names(df)[column]
  if (is.numeric(time_column)) time_column <- names(df)[time_column]
  column <- column %||% .detect_rr_column(df)
  if (!column %in% names(df)) stop(sprintf("Column `%s` not found.", column), call. = FALSE)
  if (is.null(time_column)) {
    cand <- setdiff(names(df), column)
    tc <- c(intersect(c("time", "t", "Time", "TIME"), cand),
            cand[grepl("time|stamp", cand, ignore.case = TRUE)])
    if (length(tc)) time_column <- tc[1]
  }

  v <- .as_num(df[[column]])
  tm <- if (is.null(time_column)) NULL else .as_seconds(df[[time_column]], time_column)
  keep <- is.finite(v) & (if (is.null(tm)) TRUE else is.finite(tm))
  v <- v[keep]; if (!is.null(tm)) tm <- tm[keep]
  if (!length(v)) stop("No numeric RR values were found in the file.", call. = FALSE)

  if (unit == "auto") unit <- .unit_from_name(column) %||% "auto"
  if (type == "auto") type <- if (length(v) >= 10L && all(diff(v) > 0)) "peaks" else "rr"
  if (type == "peaks") {
    pk <- v
    if (unit == "auto") unit <- .guess_unit(diff(pk))
    pk <- switch(unit, ms = pk / 1000, s = pk,
                 bpm = stop("Peak times cannot be in bpm.", call. = FALSE))
    v <- diff(pk) * 1000; unit <- "ms"
    tm <- pk[-1] - pk[1] + v[1] / 1000
  } else if (!is.null(tm)) {
    rr_s <- switch(if (unit == "auto") .guess_unit(v) else unit,
                   ms = v / 1000, s = v, bpm = 60 / v)
    if (is.numeric(df[[time_column]]) && is.null(.time_unit_from_name(time_column)))
      tm <- tm * switch(.guess_time_unit(tm, rr_s * 1000), min = 60, ms = 1 / 1000, 1)
    tm <- tm - tm[1] + rr_s[1]
  }
  if (!is.null(tm) && time_unit == "min") tm <- tm / 60

  out <- as_rri(v, time = tm, unit = unit, time_unit = time_unit)
  if (type == "rr") {
    # Labels written by simulate_protocol(), segment_rri() or detect_regimes() come back
    for (nm in intersect(c("phase", "segment", "regime", "true_artifact"),
                         setdiff(names(df), c(column, time_column)))) {
      val <- df[[nm]][keep]
      if (nm == "true_artifact") val <- as.logical(val)
      else val <- factor(val, levels = unique(val[!is.na(val)]))
      out[[nm]] <- val
    }
  }
  attr(out, "source") <- normalizePath(file)
  attr(out, "start_time") <- attr(df, "start_time")
  if (!is.null(time_column) && inherits(df[[time_column]], "POSIXct"))
    attr(out, "start_time") <- min(df[[time_column]][keep])
  out
}

#' Read any supported file into a data frame.
#' @noRd
.read_table <- function(file, sheet, ...) {
  if (grepl("\\.xlsx?$", file, ignore.case = TRUE)) {
    if (!requireNamespace("readxl", quietly = TRUE))
      stop("Reading Excel files needs the 'readxl' package: install.packages(\"readxl\").",
           call. = FALSE)
    return(as.data.frame(readxl::read_excel(file, sheet = sheet)))
  }
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  lines[1] <- sub("^\ufeff", "", lines[1])
  lines <- trimws(lines)
  lines <- lines[nzchar(lines) & !grepl("^[#%]", lines)]

  # Polar .hrm: RR values are the first field of the [HRData] section
  hr <- grep("^\\[HRData\\]", lines, ignore.case = TRUE)
  if (length(hr)) {
    rest <- lines[-seq_len(hr[1])]
    nxt <- grep("^\\[", rest)
    if (length(nxt)) rest <- rest[seq_len(nxt[1] - 1L)]
    return(data.frame(RR = as.numeric(sub("[[:space:]].*$", "", rest))))
  }
  if (!length(lines)) return(data.frame())

  # Decimal commas: no dots in the data and every data line has a digit,digit pair
  has_header <- length(lines) > 1L && !grepl("[0-9]", lines[1])
  body <- if (has_header) lines[-1] else lines
  semi_tab <- any(grepl(";|\t", body))
  # "812,5" is one decimal number, but "1,800" lines whose first field counts
  # up are a time column and an RR column, as is any file whose header splits
  # on commas
  one_field <- all(grepl("^-?[0-9]+,[0-9]+$", body)) &&
    !(has_header && grepl(",", lines[1], fixed = TRUE)) &&
    !(length(body) > 2L && !is.unsorted(as.numeric(sub(",.*$", "", body)), strictly = TRUE))
  dec_comma <- !any(grepl(".", body, fixed = TRUE)) &&
    mean(grepl("[0-9],[0-9]", body)) > 0.9 && (semi_tab || one_field)
  args <- list(text = paste(lines, collapse = "\n"), header = "auto", ...)
  if (dec_comma) {
    args$dec <- ","
    if (!semi_tab) args$sep <- ";"   # one column: commas are decimals
  }
  df <- as.data.frame(do.call(data.table::fread, args))
  # All values on a single line
  if (nrow(df) == 1L && ncol(df) > 2L && all(vapply(df, is.numeric, logical(1))))
    df <- data.frame(RR = unlist(df, use.names = FALSE))
  if (ncol(df) == 1L && !is.numeric(df[[1]])) df[[1]] <- .as_num(df[[1]])
  df
}

#' Numeric from numbers or text (decimal commas allowed).
#' @noRd
.as_num <- function(x) {
  if (is.numeric(x)) return(as.numeric(x))
  suppressWarnings(as.numeric(sub(",", ".", as.character(x), fixed = TRUE)))
}

#' Seconds from a numeric time column or date-time stamps.
#' @noRd
.as_seconds <- function(x, name) {
  if (inherits(x, "POSIXt")) return(as.numeric(x))
  k <- switch(.time_unit_from_name(name) %||% "s", min = 60, ms = 1 / 1000, 1)
  if (is.numeric(x)) return(x * k)
  num <- .as_num(x)
  if (mean(is.finite(num)) > 0.9) return(num * k)
  tt <- tryCatch(as.POSIXct(as.character(x), tz = "UTC",
                            tryFormats = c("%Y-%m-%dT%H:%M:%OS", "%Y-%m-%d %H:%M:%OS",
                                           "%Y/%m/%d %H:%M:%OS", "%d-%m-%Y %H:%M:%OS",
                                           "%d/%m/%Y %H:%M:%OS", "%H:%M:%OS")),
                 error = function(e) NULL)
  if (is.null(tt)) stop(sprintf("Could not read the times in column `%s`.", name), call. = FALSE)
  as.numeric(tt)
}

#' Unit written in a column header, if any.
#' @noRd
.unit_from_name <- function(name) {
  n <- tolower(name)
  if (grepl("bpm|heart.?rate|(^|[^a-z])hr([^a-z]|$)", n)) return("bpm")
  if (grepl("(\\[|\\(|_|\\s)ms(\\]|\\)|$)", n)) return("ms")
  if (grepl("(\\[|\\(|_|\\s)(s|sec)(\\]|\\)|$)", n)) return("s")
  NULL
}
