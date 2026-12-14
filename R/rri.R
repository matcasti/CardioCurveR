#' Create an RR interval (`rri`) object
#'
#' `as_rri()` turns a numeric vector of RR intervals (or a data frame holding
#' them) into a tidy `rri` object: a data frame with one row per beat and the
#' columns `time` and `RRi`. Every preprocessing, HRV and modeling function in
#' CardioCurveR accepts an `rri` object, so creating one first gives a single,
#' predictable starting point for any workflow.
#'
#' @param x A numeric vector of RR intervals, or a data frame containing them.
#'   For a data frame the RR column is taken from `column`, or detected by name
#'   (`RRi`, `RR`, `rr`, `rri`, `rr_ms`, `ibi`, `nn`), or else the last numeric
#'   column is used.
#' @param time Optional numeric vector of beat times, in `time_unit`. If `NULL`
#'   (the default) times are the cumulative sum of the RR intervals. For a data
#'   frame a column named `time` or `t` is used when present, or else one whose
#'   name starts with `time`, `seconds` or `minutes` (such as `time_min` or
#'   `Time (s)`).
#' @param unit Unit of the values: `"auto"` (default), `"ms"`, `"s"` or
#'   `"bpm"` (beat-to-beat heart rate, converted with \eqn{60000/HR}). With
#'   `"auto"` a unit written in the column name (`rr_ms`, `RR (s)`, `HR [bpm]`)
#'   is used first; otherwise a median below 10 is read as seconds, a median between 25 and
#'   250 as beat-to-beat heart rate (with a message) and anything else as
#'   milliseconds. Intervals are always stored in milliseconds.
#' @param time_unit Unit of the `time` column: `"s"` (default) or `"min"`.
#'   When it is left out and times are given, the unit is read from the time
#'   column's name (`time_min`, `t_ms`, `Time (s)`) or, failing that, from
#'   how the span of the times compares with the sum of the intervals: times
#'   in minutes are kept in minutes and times in milliseconds are converted to
#'   seconds, with a message. Set it to skip the check.
#' @param column Name of the RR column when `x` is a data frame.
#'
#' @returns An object of class `c("rri", "data.frame")` with columns:
#'   \describe{
#'     \item{time}{Beat time, in `time_unit`.}
#'     \item{RRi}{RR interval in milliseconds.}
#'   }
#'   Extra columns of a data frame input (for instance an `artifact` flag) are
#'   kept. The attribute `time_unit` records the time unit.
#'
#' @seealso [read_rri()] to read a file, [clean_rri()] to correct artifacts and
#'   [hrv_metrics()] for standard HRV indices.
#'
#' @examples
#' rr <- as_rri(c(800, 810, 790, 805, 795))
#' rr
#'
#' # Intervals in seconds are detected and converted to milliseconds
#' as_rri(c(0.80, 0.81, 0.79))
#'
#' # Heart rate in bpm, said explicitly
#' as_rri(c(75, 74, 76, 75), unit = "bpm")
#'
#' # From a data frame
#' as_rri(sim_RRi, time = sim_RRi$time, time_unit = "min")
#'
#' # Units written in the column names are used
#' d <- data.frame(time_min = c(0, 0.0133, 0.0268), `RR (s)` = c(0.80, 0.81, 0.79),
#'                 check.names = FALSE)
#' as_rri(d)
#'
#' # Times in minutes are recognised from their span
#' as_rri(sim_RRi)
#'
#' # Name the column when it is not obvious
#' d <- data.frame(beat = 1:4, ibi_ms = c(812, 798, 805, 820))
#' as_rri(d, column = "ibi_ms")
#' is_rri(as_rri(d, column = "ibi_ms"))
#' @aliases rri
#' @export
as_rri <- function(x, time = NULL, unit = c("auto", "ms", "s", "bpm"),
                   time_unit = c("s", "min"), column = NULL) {
  unit <- match.arg(unit)
  tu_given <- !missing(time_unit)
  time_unit <- match.arg(time_unit)
  extra <- NULL
  t_hint <- NULL

  if (is.data.frame(x)) {
    df <- as.data.frame(x)
    rr_col <- column %||% .detect_rr_column(df)
    if (!rr_col %in% names(df))
      stop(sprintf("Column `%s` not found in `x`.", rr_col), call. = FALSE)
    if (unit == "auto") unit <- .unit_from_name(rr_col) %||% "auto"
    t_col <- .detect_time_column(df, rr_col)
    if (is.null(time) && !is.null(t_col)) {
      time <- df[[t_col]]
      t_hint <- .time_unit_from_name(t_col)
    }
    extra <- df[setdiff(names(df), c(rr_col, t_col, "time", "t"))]
    x <- df[[rr_col]]
  }

  .check_numeric(x, "x", min_len = 1L)
  rr <- as.numeric(x)
  if (unit == "auto") unit <- .guess_unit(rr)
  if (unit == "s") rr <- rr * 1000
  if (unit == "bpm") rr <- 60000 / rr
  bad <- is.finite(rr) & rr <= 0
  if (any(bad)) {
    warning(sprintf("%d non-positive interval(s) set to NA.", sum(bad)), call. = FALSE)
    rr[bad] <- NA_real_
  }

  if (is.null(time)) {
    time <- cumsum(ifelse(is.na(rr), 0, rr)) / 1000
    if (time_unit == "min") time <- time / 60
  } else {
    .check_numeric(time, "time", len = length(rr))
    time <- as.numeric(time)
    if (!tu_given) {
      found <- t_hint %||% .guess_time_unit(time, rr)
      if (identical(found, "ms")) time <- time / 1000
      if (identical(found, "min")) time_unit <- "min"
    }
  }

  out <- data.frame(time = time, RRi = rr)
  if (!is.null(extra) && ncol(extra) > 0L) out <- cbind(out, extra)
  .new_rri(out, time_unit)
}

#' Time column of a data frame: `time`, `t`, or a name such as `time_min`,
#' `Time (s)`, `t_ms`, `seconds` or `minutes`.
#' @noRd
.detect_time_column <- function(df, rr_col) {
  nm <- setdiff(names(df), rr_col)
  hit <- intersect(c("time", "t"), nm)
  if (length(hit)) return(hit[1])
  rx <- grepl("^\\s*(time|t|seconds|secs|minutes|mins|elapsed)([^a-z]|$)", nm, ignore.case = TRUE)
  rx <- rx & vapply(df[nm], is.numeric, logical(1))
  if (any(rx)) nm[rx][1] else NULL
}

#' Unit written in a time column header, if any.
#' @noRd
.time_unit_from_name <- function(name) {
  n <- tolower(name)
  if (grepl("(^|[^a-z])min(s|ute|utes)?([^a-z]|$)|minute", n)) return("min")
  if (grepl("(\\[|\\(|_|\\s|^t)ms(\\]|\\)|$)|milli", n)) return("ms")
  if (grepl("(\\[|\\(|_|\\s)(s|sec|secs|seconds)(\\]|\\)|$)|^sec", n)) return("s")
  NULL
}

#' Guess whether beat times are in seconds, minutes or milliseconds by comparing
#' their span with the sum of the RR intervals.
#' @noRd
.guess_time_unit <- function(time, rr) {
  ok <- is.finite(time) & is.finite(rr)
  if (sum(ok) < 10L || is.unsorted(time[ok])) return("s")
  span <- diff(range(time[ok]))
  total <- sum(rr[ok]) / 1000
  if (!is.finite(span) || span <= 0 || total <= 0) return("s")
  ratio <- span / total
  unit <- if (ratio > 1 / 200 && ratio < 1 / 18) "min" else
    if (ratio > 300 && ratio < 3500) "ms" else "s"
  if (unit != "s")
    message(sprintf("Beat times look like %s; set `time_unit` to override.",
                    c(min = "minutes", ms = "milliseconds (converted to seconds)")[[unit]]))
  unit
}

#' @rdname as_rri
#' @returns `is_rri()` returns `TRUE` for `rri` objects.
#' @export
is_rri <- function(x) inherits(x, "rri")

#' Construct an `rri` object without validation (internal).
#' @noRd
.new_rri <- function(df, time_unit = "s") {
  attr(df, "time_unit") <- time_unit
  class(df) <- c("rri", "data.frame")
  df
}

#' Guess the unit of RR-like values from their median.
#' @noRd
.guess_unit <- function(v) {
  m <- stats::median(v, na.rm = TRUE)
  if (!is.finite(m)) return("ms")
  if (m < 10) return("s")
  if (m >= 25 && m <= 250) {
    message("Values look like beat-to-beat heart rate (bpm); converting to RR intervals. ",
            "Set `unit` to override.")
    return("bpm")
  }
  "ms"
}

#' Guess which column holds the RR intervals.
#' @noRd
.detect_rr_column <- function(df) {
  candidates <- c("RRi", "RR", "rr", "rri", "RRI", "rr_ms", "RR_ms", "ibi", "IBI",
                  "nn", "NN", "RRi_simulated")
  hit <- intersect(candidates, names(df))
  if (length(hit)) return(hit[1])
  # Export headers such as "RR-interval [ms]", "RR (s)", "IBI_ms", "NN intervals"
  rx <- grepl("^\\s*(rr|rri|ibi|nn|r-r|inter.?beat)([^a-z]|$)", names(df), ignore.case = TRUE)
  if (any(rx)) return(names(df)[rx][1])
  num <- names(df)[vapply(df, is.numeric, logical(1))]
  num <- setdiff(num, c("time", "t", .detect_time_column(df, "")))
  if (!length(num)) stop("No numeric RR column found in `x`.", call. = FALSE)
  num[length(num)]
}

#' Coerce any supported input to an `rri` object (internal).
#'
#' Accepts an `rri`, a data frame or a numeric vector, so every user-facing
#' function can be called with whatever the user has at hand.
#' @noRd
.as_rri_input <- function(x, time = NULL) {
  if (is_rri(x)) return(x)
  as_rri(x, time = time)
}

#' Time of an `rri` object in seconds.
#' @noRd
.time_s <- function(x) {
  if (identical(attr(x, "time_unit"), "min")) x$time * 60 else x$time
}

#' @export
print.rri <- function(x, ...) {
  rr <- x$RRi[is.finite(x$RRi)]
  t_unit <- attr(x, "time_unit") %||% "s"
  dur <- diff(range(x$time, na.rm = TRUE))
  cat(sprintf("<rri> %d beats over %.2f %s\n", nrow(x), dur, t_unit))
  if (length(rr)) {
    cat(sprintf("  RR  : mean %.1f ms (SD %.1f), range %.0f-%.0f ms\n",
                mean(rr), stats::sd(rr), min(rr), max(rr)))
    cat(sprintf("  HR  : mean %.1f bpm\n", mean(60000 / rr)))
  }
  n_na <- sum(is.na(x$RRi))
  if (n_na) cat(sprintf("  NA  : %d missing interval(s)\n", n_na))
  if ("artifact" %in% names(x))
    cat(sprintf("  Artifacts flagged: %d (%.1f%%)\n", sum(x$artifact, na.rm = TRUE),
                100 * mean(x$artifact, na.rm = TRUE)))
  print(utils::head(as.data.frame(x), 6L), row.names = FALSE)
  if (nrow(x) > 6L) cat(sprintf("  ... %d more rows\n", nrow(x) - 6L))
  invisible(x)
}

#' @export
summary.rri <- function(object, ...) {
  .check_dots(..., .fn = "summary")
  hrv_time(object)
}

#' @export
`[.rri` <- function(x, i, j, ...) {
  out <- NextMethod()
  if (is.data.frame(out) && all(c("time", "RRi") %in% names(out)))
    return(.new_rri(out, attr(x, "time_unit") %||% "s"))
  if (is.data.frame(out)) class(out) <- "data.frame"
  out
}
