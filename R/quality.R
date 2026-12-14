#' Check the quality of a recording
#'
#' Summarises what decides whether a recording can be analysed: its length,
#' missing beats, the share of artifacts and the longest gap between beats,
#' and checks each against limits you set. Use it before HRV analysis, and
#' with [rri_batch()] to screen a whole study (`rri_batch(dir, fun = quality_rri)`).
#'
#' The artifact share is taken from the `artifact` column that [clean_rri()]
#' and [correct_artifacts()] add, and
#' otherwise from [detect_artifacts()] with its default rules (nothing is
#' corrected).
#'
#' @param x An [rri] object, a data frame with RR intervals or a numeric vector
#'   of RR intervals in ms.
#' @param min_duration Shortest acceptable recording, in seconds (default 300,
#'   the 5 minutes of short-term HRV in the Task Force standard).
#' @param max_artifacts Largest acceptable share of artifacts (default 0.05).
#' @param max_gap Longest acceptable time between two beats, in seconds
#'   (default 3).
#'
#' @returns A one-row data frame of class `rri_quality` with `duration_s`,
#'   `n_beats`, `n_missing`, `artifact_pct`, `longest_gap_s`, `mean_hr`, the
#'   checks `ok_duration`, `ok_artifacts` and `ok_gap`, and `ok` (all three
#'   passed). Printing it explains any failed check.
#'
#' @references
#' Task Force of the European Society of Cardiology and the North American
#' Society of Pacing and Electrophysiology (1996). Heart rate variability:
#' standards of measurement, physiological interpretation and clinical use.
#' *Circulation*, 93(5), 1043-1065. \doi{10.1161/01.CIR.93.5.1043}
#'
#' @seealso [clean_rri()], [rri_batch()], [cardio_report()].
#'
#' @examples
#' rr <- simulate_rri(artifacts = 0.03, seed = 1)
#' quality_rri(rr)
#' quality_rri(clean_rri(rr))
#'
#' # a stricter limit on artifacts
#' quality_rri(rr, max_artifacts = 0.01)
#'
#' # Short-term (5 min) recordings: accept 4 min and gaps up to 2 s
#' quality_rri(window_rri(rr, to = 5), min_duration = 240, max_gap = 2)
#'
#' # Screen many recordings at once
#' recs <- lapply(1:3, function(s) simulate_rri(artifacts = 0.02 * s, seed = s))
#' do.call(rbind, lapply(recs, function(r) as.data.frame(quality_rri(r))))
#' @aliases rri_quality
#' @export
quality_rri <- function(x, min_duration = 300, max_artifacts = 0.05, max_gap = 3) {
  .check_scalar(min_duration, "min_duration", lower = 0)
  .check_scalar(max_artifacts, "max_artifacts", lower = 0, upper = 1)
  .check_scalar(max_gap, "max_gap", lower = 0, lower_open = TRUE)
  r <- .as_rri_input(x)
  if (!nrow(r)) stop("The recording has no beats.", call. = FALSE)
  t <- .time_s(r)
  ok_rr <- is.finite(r$RRi)

  cl <- attr(r, "cleaning")
  share <- if ("artifact" %in% names(r)) {
    mean(r$artifact, na.rm = TRUE)
  } else if (!is.null(cl)) {
    cl$share_flagged
  } else if (sum(ok_rr) >= 5L) {
    mean(detect_artifacts(r[ok_rr, ]))
  } else NA_real_

  dur <- if (nrow(r) > 1L) diff(range(t, na.rm = TRUE)) else 0
  gap <- if (nrow(r) > 1L) max(diff(t), na.rm = TRUE) else NA_real_
  out <- data.frame(
    duration_s = dur, n_beats = nrow(r), n_missing = sum(!ok_rr),
    artifact_pct = 100 * share, longest_gap_s = gap,
    mean_hr = if (any(ok_rr)) mean(60000 / r$RRi[ok_rr]) else NA_real_,
    ok_duration = dur >= min_duration,
    ok_artifacts = isTRUE(share <= max_artifacts),
    ok_gap = isTRUE(gap <= max_gap)
  )
  out$ok <- out$ok_duration && out$ok_artifacts && out$ok_gap
  attr(out, "limits") <- list(min_duration = min_duration, max_artifacts = max_artifacts,
                              max_gap = max_gap)
  class(out) <- c("rri_quality", "data.frame")
  out
}

#' @export
print.rri_quality <- function(x, ...) {
  .check_dots(..., .fn = "print")
  lim <- attr(x, "limits")
  if (nrow(x) != 1L || is.null(lim)) {
    print(structure(x, class = "data.frame"))
    return(invisible(x))
  }
  mark <- function(ok) if (isTRUE(ok)) "ok  " else "FAIL"
  cat(sprintf("<rri_quality> %s\n", if (x$ok) "passed all checks" else "check the failed items"))
  cat(sprintf("  %s duration       %.0f s (at least %.0f s)\n", mark(x$ok_duration),
              x$duration_s, lim$min_duration))
  cat(sprintf("  %s artifacts      %s (at most %.1f%%)\n", mark(x$ok_artifacts),
              if (is.na(x$artifact_pct)) "unknown" else sprintf("%.1f%%", x$artifact_pct),
              100 * lim$max_artifacts))
  cat(sprintf("  %s longest gap    %s (at most %.1f s)\n", mark(x$ok_gap),
              if (is.na(x$longest_gap_s)) "unknown" else sprintf("%.2f s", x$longest_gap_s),
              lim$max_gap))
  cat(sprintf("       beats          %d (%d missing), mean HR %.1f bpm\n",
              x$n_beats, x$n_missing, x$mean_hr))
  invisible(x)
}
