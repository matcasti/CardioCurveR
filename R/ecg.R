# From the ECG to RR intervals ---------------------------------------------------

#' ECG signal
#'
#' An `ecg` object is a data frame with `time` (seconds) and `ecg` (the
#' signal, usually in mV) and the attributes `fs` (sampling rate in Hz),
#' `unit`, `label` and, when read from a file, `source`. It is what
#' [read_ecg()] and [simulate_ecg()] return and what [detect_rpeaks()],
#' [ecg_to_rri()] and [plot_ecg()] take. Any numeric vector with a sampling
#' rate, or a data frame with a time and a signal column, works as well.
#'
#' @param x Numeric vector, or a data frame with a signal column.
#' @param fs Sampling rate in Hz. Needed for a vector; for a data frame it is
#'   taken from the time column when not given.
#' @param column Name of the signal column of a data frame (default: one named
#'   like `ecg` or `ekg`, else the first numeric column that is not time).
#' @param unit Unit of the signal, used for axis labels.
#'
#' @returns An `ecg` object.
#' @seealso [read_ecg()], [detect_rpeaks()].
#' @examples
#' # A numeric signal and its sampling rate (Hz)
#' e <- as_ecg(sin(seq(0, 20, by = 0.01)), fs = 100)
#' e
#'
#' # A data frame with a time column (s); the rate is taken from the times
#' sim <- simulate_ecg(seed = 1)
#' d <- data.frame(t = sim$time, lead_ii = sim$ecg)
#' as_ecg(d, column = "lead_ii")
#'
#' # The result goes straight to the detector
#' detect_rpeaks(as_ecg(d, column = "lead_ii"))
#' @aliases ecg
#' @export
as_ecg <- function(x, fs = NULL, column = NULL, unit = "mV") {
  if (inherits(x, "ecg")) {
    if (!is.null(fs) && !isTRUE(all.equal(fs, attr(x, "fs"))))
      stop("`fs` differs from the sampling rate of the ECG.", call. = FALSE)
    return(x)
  }
  if (is.data.frame(x)) {
    d <- as.data.frame(x)
    num <- names(d)[vapply(d, is.numeric, logical(1))]
    tcol <- intersect(c("time", "t", "Time"), names(d))
    tcol <- c(tcol, setdiff(grep("time|stamp", names(d), ignore.case = TRUE, value = TRUE), tcol))
    tcol <- intersect(tcol, num)
    if (is.null(column)) {
      cand <- grep("ecg|ekg", names(d), ignore.case = TRUE, value = TRUE)
      cand <- intersect(cand, num)
      column <- if (length(cand)) cand[1] else setdiff(num, tcol)[1]
    }
    if (is.na(column) || !column %in% names(d))
      stop("No signal column found; name it in `column`.", call. = FALSE)
    if (!is.numeric(d[[column]])) stop(sprintf("Column `%s` is not numeric.", column), call. = FALSE)
    if (is.null(fs)) {
      if (!length(tcol))
        stop("Give the sampling rate in `fs`, or a time column.", call. = FALSE)
      t <- d[[tcol[1]]] * .time_scale(tcol[1])
      dt <- stats::median(diff(t))
      if (!is.finite(dt) || dt <= 0) stop("The time column is not increasing.", call. = FALSE)
      fs <- 1 / dt
    }
    sig <- d[[column]]
    unit <- .ecg_unit(column) %||% unit
  } else {
    if (!is.numeric(x)) stop("`x` must be a numeric vector or a data frame.", call. = FALSE)
    if (is.null(fs)) stop("Give the sampling rate in `fs`.", call. = FALSE)
    sig <- as.numeric(x)
    column <- "ecg"
  }
  .check_scalar(fs, "fs", 0, lower_open = TRUE)
  if (length(sig) < 2L) stop("The ECG needs at least 2 samples.", call. = FALSE)
  if (anyNA(sig)) {
    ok <- which(!is.na(sig))
    if (length(ok) < 2L) stop("The ECG has no values.", call. = FALSE)
    sig <- stats::approx(ok, sig[ok], seq_along(sig), rule = 2)$y
  }
  .new_ecg(sig, fs, unit, column)
}

.new_ecg <- function(sig, fs, unit = "mV", label = "ecg") {
  structure(data.frame(time = (seq_along(sig) - 1) / fs, ecg = as.numeric(sig)),
            class = c("ecg", "data.frame"), fs = fs, unit = unit, label = label)
}

#' @export
print.ecg <- function(x, ...) {
  .check_dots(..., .fn = "print")
  fs <- attr(x, "fs")
  cat(sprintf("<ecg> %d samples at %s Hz (%s), %s\n", nrow(x), format(signif(fs, 4)),
              .fmt_duration(nrow(x) / fs), attr(x, "label") %||% "ecg"))
  if (!is.null(attr(x, "source"))) cat("  source: ", basename(attr(x, "source")), "\n", sep = "")
  print(utils::head(as.data.frame(unclass(x)[c("time", "ecg")])), row.names = FALSE)
  invisible(x)
}

#' @export
plot.ecg <- function(x, y, ...) plot_ecg(x, ...)

#' Simulate an ECG
#'
#' Builds a synthetic ECG from a series of RR intervals, with P, Q, R, S and
#' T waves made of Gaussian bumps whose timing scales with the heart rate,
#' plus baseline wander, power-line interference and white noise. Useful to
#' try [detect_rpeaks()] and to test pipelines, since the true R-peak times
#' are known (attribute `r_peaks`).
#'
#' @param rr RR intervals in ms, or an [rri] object (default: 60 s of
#'   [simulate_rri()]).
#' @param fs Sampling rate in Hz.
#' @param noise Standard deviation of white noise, in mV.
#' @param baseline Amplitude of baseline wander (0.25 Hz), in mV.
#' @param powerline Amplitude of 50 Hz interference, in mV.
#' @param invert Flip the polarity, as with reversed electrodes.
#' @param seed Random seed.
#'
#' @returns An `ecg` object (see [as_ecg()]) with the attribute `r_peaks`
#'   (true R-peak times in seconds).
#' @seealso [detect_rpeaks()], [rpeak_agreement()], [simulate_rri()].
#'
#' @examples
#' e <- simulate_ecg(fs = 250, seed = 1)
#' plot_ecg(e, to = 10)
#'
#' # From your own RR intervals, at the 130 Hz of a Polar H10
#' rr <- simulate_rri(duration = 2, seed = 1, artifacts = 0)
#' e2 <- simulate_ecg(rr, fs = 130, seed = 1)
#' head(attr(e2, "r_peaks"))   # the true peak times
#'
#' # A hard signal: inverted, with baseline wander and mains noise
#' plot_ecg(simulate_ecg(invert = TRUE, baseline = 0.5, powerline = 0.1, seed = 3), to = 5)
#' @export
simulate_ecg <- function(rr = NULL, fs = 250, noise = 0.02, baseline = 0.1,
                         powerline = 0, invert = FALSE, seed = NULL) {
  .check_scalar(fs, "fs", 50)
  .check_scalar(noise, "noise", lower = 0); .check_scalar(baseline, "baseline", lower = 0)
  .check_scalar(powerline, "powerline", lower = 0); .check_flag(invert, "invert")
  if (!is.null(seed)) {
    old <- if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv())
    on.exit(if (is.null(old)) rm(".Random.seed", envir = globalenv())
            else assign(".Random.seed", old, envir = globalenv()), add = TRUE)
    set.seed(seed)
  }
  if (is.null(rr)) rr <- simulate_rri(duration = 1, artifacts = 0,
                                      params = c(alpha = 850, beta = -1, c = 1, lambda = -3,
                                                 phi = -3, tau = 10, delta = 3))
  rr <- if (inherits(rr, "rri") || is.data.frame(rr)) .as_rri_input(rr)$RRi else as.numeric(rr)
  if (!length(rr) || any(!is.finite(rr)) || any(rr <= 0))
    stop("`rr` must be positive RR intervals in ms.", call. = FALSE)
  rs <- rr / 1000
  peaks <- 0.5 + cumsum(c(0, rs[-length(rs)]))
  dur <- peaks[length(peaks)] + rs[length(rs)]
  t <- seq(0, dur, by = 1 / fs)
  sig <- numeric(length(t))
  # waves: offset (s, scaled by sqrt(RR)), amplitude (mV), width (s)
  waves <- list(P = c(-0.20, 0.12, 0.025), Q = c(-0.035, -0.12, 0.010),
                R = c(0, 1.2, 0.010), S = c(0.035, -0.25, 0.012), T = c(0.28, 0.32, 0.045))
  for (i in seq_along(peaks)) {
    sc <- sqrt(rs[i] / 0.85)
    lo <- max(1L, floor((peaks[i] - 0.4 * sc) * fs)); hi <- min(length(t), ceiling((peaks[i] + 0.6 * sc) * fs))
    idx <- lo:hi
    for (w in waves) {
      off <- if (abs(w[1]) > 0.1) w[1] * sc else w[1]
      sig[idx] <- sig[idx] + w[2] * exp(-0.5 * ((t[idx] - peaks[i] - off) / w[3])^2)
    }
  }
  sig <- sig + baseline * sin(2 * pi * 0.25 * t + stats::runif(1, 0, 2 * pi)) +
    powerline * sin(2 * pi * 50 * t) + stats::rnorm(length(t), 0, noise)
  if (invert) sig <- -sig
  out <- .new_ecg(sig, fs)
  attr(out, "r_peaks") <- peaks
  out
}

#' Detect R peaks in an ECG
#'
#' Finds the R peaks of an ECG with the Pan-Tompkins algorithm (Pan and
#' Tompkins, 1985): a 5-15 Hz band-pass filter, a derivative, squaring and a
#' 150 ms moving-window integration, then adaptive signal and noise
#' thresholds with a 200 ms refractory period, rejection of T waves within
#' 360 ms of a beat, and a search back with a lower threshold when no beat is
#' found for 1.66 times the recent RR interval. Each peak is then placed on
#' the maximum of the ECG (filtered 0.5-40 Hz) within 60 ms, whatever the
#' polarity of the leads.
#'
#' @param x An ECG: an `ecg` object, a numeric vector (with `fs`) or a data
#'   frame (see [as_ecg()]).
#' @param fs Sampling rate in Hz (for a numeric vector).
#' @param min_rr Shortest allowed interval between peaks, in seconds.
#' @param search_back Look back for missed beats with a lower threshold.
#'
#' @returns A data frame of class `rpeaks` with `time` (s), `index` (sample)
#'   and `amplitude` of each peak, and the attributes `fs`, `n_searchback`
#'   (beats found by the search back) and `ecg` (the input). Turn it into RR
#'   intervals with [ecg_to_rri()].
#'
#' @references
#' Pan, J., & Tompkins, W. J. (1985). A real-time QRS detection algorithm.
#' *IEEE Transactions on Biomedical Engineering*, BME-32(3), 230--236.
#' \doi{10.1109/TBME.1985.325532}
#'
#' @seealso [ecg_to_rri()], [plot_ecg()], [rpeak_agreement()].
#' @examples
#' e <- simulate_ecg(fs = 250, seed = 1)
#' pk <- detect_rpeaks(e)
#' pk
#' rpeak_agreement(pk, attr(e, "r_peaks"))
#'
#' # An inverted lead with baseline wander and mains noise
#' bad <- simulate_ecg(fs = 250, invert = TRUE, baseline = 0.4, powerline = 0.1, seed = 2)
#' detect_rpeaks(bad)
#'
#' # A plain vector needs its sampling rate
#' detect_rpeaks(e$ecg, fs = 250)
#'
#' # Look at the peaks, and the RR intervals under them
#' plot_ecg(e, pk, tachogram = TRUE)
#' @aliases rpeaks
#' @export
detect_rpeaks <- function(x, fs = NULL, min_rr = 0.25, search_back = TRUE) {
  e <- as_ecg(x, fs = fs)
  fs <- attr(e, "fs")
  .check_scalar(min_rr, "min_rr", 0.1, 2)
  .check_flag(search_back, "search_back")
  if (fs < 50) stop("R-peak detection needs a sampling rate of at least 50 Hz.", call. = FALSE)
  sig <- e$ecg
  n <- length(sig)
  if (n < 2 * fs) stop("The ECG must last at least 2 s.", call. = FALSE)
  pad <- function(v) { v[is.na(v)] <- 0; v }
  nyq <- fs / 2
  bp <- signal::butter(2, c(5, min(15, 0.9 * nyq)) / nyq, type = "pass")
  xb <- as.numeric(signal::filtfilt(bp, sig - stats::median(sig)))
  der <- pad(as.numeric(stats::filter(xb, c(2, 1, 0, -1, -2) * fs / 8, sides = 2)))
  w <- max(1L, round(0.15 * fs))
  mwi <- pad(as.numeric(stats::filter(der^2, rep(1 / w, w), sides = 2)))

  # candidate peaks of the integrated signal: local maxima at least 200 ms apart
  ref <- round(0.2 * fs)
  cand <- which(diff(sign(diff(mwi))) == -2) + 1L
  cand <- cand[mwi[cand] > 0]
  cand <- .refractory(cand, mwi[cand], ref)
  if (length(cand) < 2L) stop("No QRS complexes were found in the ECG.", call. = FALSE)

  init <- mwi[seq_len(min(n, round(2 * fs)))]
  spki <- 0.25 * max(init); npki <- 0.5 * mean(init)
  thr <- function() npki + 0.25 * (spki - npki)
  slope_at <- function(i) {
    r <- max(1L, i - round(0.075 * fs)):min(n, i + round(0.075 * fs))
    max(abs(der[r]))
  }
  qrs <- integer(); last_slope <- NA_real_; rr_avg <- NA_real_; n_sb <- 0L
  for (k in seq_along(cand)) {
    i <- cand[k]; pk <- mwi[i]
    last <- if (length(qrs)) qrs[length(qrs)] else NA_integer_
    if (search_back && length(qrs) >= 2L && is.finite(rr_avg) && i - last > 1.66 * rr_avg) {
      found <- .search_back(cand, mwi, last, i, ref, 0.5 * thr(), 1.66 * rr_avg)
      if (length(found)) {
        qrs <- c(qrs, found); n_sb <- n_sb + length(found)
        for (b in found) spki <- 0.25 * mwi[b] + 0.75 * spki
        last <- max(found); last_slope <- slope_at(last)
      }
    }
    if (pk > thr() && (is.na(last) || i - last > ref)) {
      s <- slope_at(i)
      if (!is.na(last) && i - last < 0.36 * fs && is.finite(last_slope) && s < 0.5 * last_slope) {
        npki <- 0.125 * pk + 0.875 * npki       # a T wave
        next
      }
      qrs <- c(qrs, i); spki <- 0.125 * pk + 0.875 * spki; last_slope <- s
      if (length(qrs) >= 2L) {
        d <- diff(utils::tail(qrs, 9))
        rr_avg <- mean(d)
      }
    } else {
      npki <- 0.125 * pk + 0.875 * npki
    }
  }
  qrs <- sort(unique(qrs))

  # place each beat on the maximum of the ECG, with the dominant polarity
  lo_hi <- signal::butter(2, c(0.5, min(40, 0.9 * nyq)) / nyq, type = "pass")
  xr <- as.numeric(signal::filtfilt(lo_hi, sig - stats::median(sig)))
  half <- round(0.06 * fs)
  win <- function(i) max(1L, i - half):min(n, i + half)
  pos <- vapply(qrs, function(i) max(xr[win(i)]), 0)
  neg <- vapply(qrs, function(i) -min(xr[win(i)]), 0)
  pol <- if (stats::median(pos) >= stats::median(neg)) 1 else -1
  idx <- vapply(qrs, function(i) { r <- win(i); r[which.max(pol * xr[r])] }, 0L)
  idx <- sort(unique(idx))
  idx <- .refractory(idx, pol * xr[idx], round(min_rr * fs))
  out <- data.frame(time = (idx - 1) / fs, index = idx, amplitude = sig[idx])
  structure(out, class = c("rpeaks", "data.frame"), fs = fs, n_searchback = n_sb,
            polarity = pol, ecg = e)
}

#' Missed beats in a gap: the highest candidate above `thr`, then the same on
#' each side while the remaining gaps are still too long.
#' @noRd
.search_back <- function(cand, mwi, a, b, ref, thr, max_gap) {
  between <- cand[cand > a + ref & cand < b - ref]
  between <- between[mwi[between] > thr]
  if (!length(between)) return(integer())
  k <- between[which.max(mwi[between])]
  left <- if (k - a > max_gap) .search_back(cand, mwi, a, k, ref, thr, max_gap) else integer()
  right <- if (b - k > max_gap) .search_back(cand, mwi, k, b, ref, thr, max_gap) else integer()
  sort(c(left, k, right))
}

#' Keep the highest of peaks closer than `gap` samples.
#' @noRd
.refractory <- function(idx, height, gap) {
  if (length(idx) < 2L) return(idx)
  keep <- logical(length(idx))
  ord <- order(height, decreasing = TRUE)
  taken <- integer()
  for (j in ord) {
    if (!length(taken) || all(abs(idx[j] - taken) >= gap)) {
      keep[j] <- TRUE; taken <- c(taken, idx[j])
    }
  }
  idx[keep]
}

#' @export
print.rpeaks <- function(x, ...) {
  .check_dots(..., .fn = "print")
  rr <- diff(x$time)
  cat(sprintf("<rpeaks> %d R peaks at %s Hz, mean HR %s bpm%s\n", nrow(x),
              format(signif(attr(x, "fs"), 4)),
              if (length(rr)) format(round(60 / mean(rr), 1)) else "NA",
              if (isTRUE(attr(x, "n_searchback") > 0))
                sprintf(" (%d found by search back)", attr(x, "n_searchback")) else ""))
  print(utils::head(as.data.frame(unclass(x)[c("time", "index", "amplitude")])), row.names = FALSE)
  invisible(x)
}

#' @export
plot.rpeaks <- function(x, y, ...) plot_ecg(attr(x, "ecg"), peaks = x, ...)

#' RR intervals from an ECG
#'
#' Detects the R peaks of an ECG with [detect_rpeaks()] (or takes peaks
#' already detected) and returns the RR intervals as an [rri] object, ready
#' for [clean_rri()] and the rest of the package.
#'
#' @param x An ECG (`ecg` object, numeric vector with `fs`, or data frame) or
#'   an `rpeaks` object.
#' @param fs Sampling rate in Hz (for a numeric vector).
#' @param ... Arguments passed to [detect_rpeaks()].
#' @param time_unit Unit of the `time` column of the result.
#'
#' @returns An [rri] object, with the R peaks in the attribute `rpeaks`.
#' @seealso [read_ecg()], [detect_rpeaks()]. [read_rri()] does the same in
#'   one step for EDF files.
#' @examples
#' rr <- ecg_to_rri(simulate_ecg(seed = 1))
#' rr
#'
#' # From an EDF file, ready for HRV
#' f <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
#' rr <- ecg_to_rri(read_ecg(f))
#' hrv_time(rr)[, c("mean_rr", "sdnn", "rmssd")]
#'
#' # Times in minutes, as the curve models expect
#' head(ecg_to_rri(simulate_ecg(seed = 1), time_unit = "min"))
#'
#' # Arguments of detect_rpeaks() pass through
#' ecg_to_rri(simulate_ecg(seed = 1)$ecg, fs = 250, min_rr = 0.3)
#' @export
ecg_to_rri <- function(x, fs = NULL, ..., time_unit = c("s", "min")) {
  time_unit <- match.arg(time_unit)
  pk <- if (inherits(x, "rpeaks")) x else detect_rpeaks(x, fs = fs, ...)
  if (nrow(pk) < 3L) stop("Fewer than 3 R peaks were found.", call. = FALSE)
  rr <- diff(pk$time) * 1000
  tm <- pk$time[-1]
  if (time_unit == "min") tm <- tm / 60
  out <- as_rri(rr, time = tm, unit = "ms", time_unit = time_unit)
  attr(out, "rpeaks") <- pk
  src <- attr(attr(pk, "ecg"), "source")
  if (!is.null(src)) attr(out, "source") <- src
  out
}

#' Agreement between detected and reference R peaks
#'
#' Matches detected peaks to reference annotations (for example the beats
#' annotated by a cardiologist or another program) within a tolerance and
#' reports the usual detector metrics: sensitivity, positive predictive value,
#' F1 and the timing error of the matched peaks.
#'
#' @param detected Detected peak times in seconds, or an `rpeaks` object.
#' @param reference Reference peak times in seconds, or an `rpeaks` object.
#' @param tolerance Largest distance, in seconds, for a match (default
#'   0.05 s, as in the usual evaluations of QRS detectors).
#'
#' @returns A one-row data frame with `n_reference`, `n_detected`, `tp`, `fp`,
#'   `fn`, `sensitivity`, `ppv`, `f1` and `mean_abs_error_ms`.
#' @seealso [detect_rpeaks()], and [artifact_agreement()] for artifact detection.
#'
#' @examples
#' e <- simulate_ecg(seed = 2, noise = 0.05)
#' rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"))
#'
#' # A stricter tolerance (20 ms)
#' rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"), tolerance = 0.02)
#'
#' # Plain vectors of peak times in seconds work too
#' rpeak_agreement(c(0.5, 1.3, 2.1, 3.5), c(0.5, 1.3, 2.1, 2.9, 3.5))
#'
#' # How the detector copes with more noise
#' sapply(c(0.05, 0.2, 0.4), function(n) {
#'   e <- simulate_ecg(noise = n, seed = 1)
#'   rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"))$f1
#' })
#' @export
rpeak_agreement <- function(detected, reference, tolerance = 0.05) {
  tm <- function(v, name) {
    v <- if (is.data.frame(v)) v$time else v
    if (!is.numeric(v) || anyNA(v)) stop(sprintf("`%s` must be peak times in seconds.", name),
                                         call. = FALSE)
    sort(v)
  }
  d <- tm(detected, "detected"); r <- tm(reference, "reference")
  .check_scalar(tolerance, "tolerance", 0, lower_open = TRUE)
  used <- logical(length(d)); err <- numeric()
  for (x in r) {
    if (!length(d)) break
    j <- which(!used & abs(d - x) <= tolerance)
    if (length(j)) {
      j <- j[which.min(abs(d[j] - x))]
      used[j] <- TRUE; err <- c(err, abs(d[j] - x))
    }
  }
  tp <- length(err); fp <- length(d) - tp; fn <- length(r) - tp
  se <- if (length(r)) tp / length(r) else NA_real_
  ppv <- if (length(d)) tp / length(d) else NA_real_
  data.frame(n_reference = length(r), n_detected = length(d), tp = tp, fp = fp, fn = fn,
             sensitivity = se, ppv = ppv,
             f1 = if (is.finite(se + ppv) && se + ppv > 0) 2 * se * ppv / (se + ppv) else NA_real_,
             mean_abs_error_ms = if (tp) 1000 * mean(err) else NA_real_)
}

#' Plot an ECG with its R peaks
#'
#' Draws the ECG with the detected R peaks marked, and optionally the RR
#' intervals underneath, so the detection can be checked by eye.
#'
#' @param x An ECG (`ecg` object, numeric vector with `fs`, or data frame) or
#'   an `rpeaks` object.
#' @param peaks An `rpeaks` object, `TRUE` to detect them, or `NULL`/`FALSE`
#'   for none. Default: the peaks of an `rpeaks` input, else `TRUE`.
#' @param from,to Time window to draw, in seconds.
#' @param fs Sampling rate in Hz (for a numeric vector).
#' @param tachogram Add the RR intervals below the ECG.
#'
#' @returns A `ggplot` object (a patchwork when `tachogram = TRUE`).
#' @seealso [read_ecg()], [detect_rpeaks()], [ecg_to_rri()].
#'
#' @examples
#' e <- simulate_ecg(seed = 1)
#' plot_ecg(e, from = 5, to = 15)
#' plot_ecg(e, tachogram = TRUE)
#'
#' # Peaks you found yourself (or by hand) are drawn on top
#' pk <- detect_rpeaks(e)
#' plot_ecg(e, peaks = pk, from = 0, to = 5)
#'
#' # It is a ggplot: restyle it for a paper
#' plot_ecg(e, to = 5) + ggplot2::theme_classic(base_size = 9)
#' @export
plot_ecg <- function(x, peaks = NULL, from = NULL, to = NULL, fs = NULL, tachogram = FALSE) {
  .check_flag(tachogram, "tachogram")
  if (inherits(x, "rpeaks")) { if (is.null(peaks)) peaks <- x; x <- attr(x, "ecg") }
  e <- as_ecg(x, fs = fs)
  if (is.null(peaks)) peaks <- TRUE
  if (isTRUE(peaks)) peaks <- detect_rpeaks(e)
  if (isFALSE(peaks)) peaks <- NULL
  if (!is.null(peaks) && !inherits(peaks, "rpeaks"))
    stop("`peaks` must be an rpeaks object, TRUE or FALSE.", call. = FALSE)
  from <- from %||% 0; to <- to %||% max(e$time)
  .check_scalar(from, "from", lower = 0)
  if (!is.numeric(to) || length(to) != 1L || to <= from)
    stop("`to` must be after `from`.", call. = FALSE)
  d <- e[e$time >= from & e$time <= to, , drop = FALSE]
  if (nrow(d) < 2L) stop("The window holds no samples.", call. = FALSE)
  col <- cardio_colors()
  # thin long signals for drawing
  step <- max(1L, floor(nrow(d) / 20000))
  dd <- as.data.frame(unclass(d)[c("time", "ecg")])[seq(1L, nrow(d), by = step), , drop = FALSE]
  p <- ggplot2::ggplot(dd, ggplot2::aes(.data$time, .data$ecg)) +
    ggplot2::geom_line(colour = col[["signal"]], linewidth = 0.3)
  np <- 0L
  if (!is.null(peaks)) {
    pk <- as.data.frame(unclass(peaks)[c("time", "amplitude")])
    pk <- pk[pk$time >= from & pk$time <= to, , drop = FALSE]
    np <- nrow(pk)
    p <- p + ggplot2::geom_point(data = pk, ggplot2::aes(.data$time, .data$amplitude),
                                 colour = col[["artifact"]], size = 1.6)
  }
  p <- p + ggplot2::labs(
    title = if (is.null(peaks)) "ECG" else sprintf("ECG with %d R peak%s", np, if (np == 1L) "" else "s"),
    subtitle = sprintf("%s Hz, %s", format(signif(attr(e, "fs"), 4)), .fmt_duration(to - from)),
    x = "Time (s)", y = sprintf("ECG (%s)", attr(e, "unit") %||% "mV")) +
    .cardio_theme()
  if (!tachogram || is.null(peaks)) return(p)
  t <- peaks$time
  rr <- data.frame(time = t[-1], rr = diff(t) * 1000)
  rr <- rr[rr$time >= from & rr$time <= to, , drop = FALSE]
  q <- ggplot2::ggplot(rr, ggplot2::aes(.data$time, .data$rr)) +
    ggplot2::geom_line(colour = col[["fit"]], linewidth = 0.5) +
    ggplot2::geom_point(colour = col[["fit"]], size = 0.8) +
    ggplot2::coord_cartesian(xlim = c(from, to)) +
    ggplot2::labs(x = "Time (s)", y = "RR interval (ms)") + .cardio_theme()
  p <- p + ggplot2::coord_cartesian(xlim = c(from, to)) + ggplot2::labs(x = NULL)
  patchwork::wrap_plots(p, q, ncol = 1, heights = c(2, 1))
}

#' Read an ECG from a file
#'
#' Reads the ECG of EDF and EDF+ files (Kemp et al., 1992; Kemp and Olivan,
#' 2003), BioSemi BDF files and delimited text files, such as the ECG export of
#' the Polar H10 (Polar Sensor Logger) or of other devices, and returns an
#' `ecg` object for [detect_rpeaks()] and [ecg_to_rri()].
#'
#' For EDF and BDF files the channel is chosen by `channel` (name or number);
#' by default the first one whose label contains "ECG" or "EKG", else the
#' first signal. Digital values are converted to physical units with the
#' calibration of the header, and the result is in mV when the file says uV
#' or V. Annotation channels of EDF+ are skipped. For text files, the sampling
#' rate comes from `fs` or from a time column (`[ns]`, `[ms]` or seconds,
#' read from its name).
#'
#' @param file Path to the file.
#' @param channel Channel name or number of an EDF/BDF file.
#' @param fs Sampling rate in Hz, for text files without a time column.
#' @param column Signal column of a text file.
#' @param ... Further arguments passed to [data.table::fread()] for text files.
#'
#' @returns An `ecg` object with the attribute `source`; EDF and BDF files also
#'   give `channels` (the labels of every signal) and `start_time`.
#'
#' @references
#' Kemp, B., Varri, A., Rosa, A. C., Nielsen, K. D., & Gade, J. (1992). A
#' simple format for exchange of digitized polygraphic recordings.
#' *Electroencephalography and Clinical Neurophysiology*, 82(5), 391--393.
#' \doi{10.1016/0013-4694(92)90009-7}
#'
#' Kemp, B., & Olivan, J. (2003). European data format 'plus' (EDF+), an EDF
#' alike standard format for the exchange of physiological data. *Clinical
#' Neurophysiology*, 114(9), 1755--1761. \doi{10.1016/S1388-2457(03)00123-8}
#'
#' @seealso [ecg_to_rri()]; [read_rri()] reads EDF files straight into RR
#'   intervals.
#' @examples
#' f <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
#' e <- read_ecg(f)
#' e
#' plot_ecg(e, to = 10)
#'
#' # Pick a channel by name
#' attr(e, "channels")
#' read_ecg(f, channel = "ECG I")
#'
#' # A text export: one column and a sampling rate
#' txt <- tempfile(fileext = ".txt")
#' writeLines(format(simulate_ecg(seed = 1)$ecg), txt)
#' read_ecg(txt, fs = 250)
#' @export
read_ecg <- function(file, channel = NULL, fs = NULL, column = NULL, ...) {
  if (!is.character(file) || length(file) != 1L)
    stop("`file` must be a single path.", call. = FALSE)
  if (!file.exists(file)) stop(sprintf("File not found: %s", file), call. = FALSE)
  out <- if (.is_edf(file)) .read_edf(file, channel) else {
    if (file.size(file) == 0) stop("The file holds no data.", call. = FALSE)
    args <- list(...)
    if (is.null(args$integer64)) args$integer64 <- "double"
    d <- as.data.frame(do.call(data.table::fread, c(list(file), args)))
    if (!nrow(d)) stop("The file holds no data.", call. = FALSE)
    as_ecg(d, fs = fs, column = column)
  }
  attr(out, "source") <- normalizePath(file)
  out
}

#' Is the file EDF or BDF (by its header)?
#' @noRd
.is_edf <- function(file) {
  con <- file(file, "rb"); on.exit(close(con))
  h <- readBin(con, "raw", 8L)
  length(h) == 8L && (identical(rawToChar(h[1:8]), "0       ") ||
                        (h[1] == as.raw(0xFF) && identical(rawToChar(h[2:8]), "BIOSEMI")))
}

#' Read one channel of an EDF, EDF+ or BDF file.
#' @noRd
.read_edf <- function(file, channel = NULL) {
  con <- file(file, "rb"); on.exit(close(con))
  hdr <- readBin(con, "raw", 256L)
  if (length(hdr) < 256L) stop("The EDF header is incomplete.", call. = FALSE)
  bdf <- hdr[1] == as.raw(0xFF)
  txt <- function(r) trimws(rawToChar(r[r != as.raw(0)]))
  field <- function(from, len) txt(hdr[from:(from + len - 1L)])
  n_rec <- as.integer(field(237, 8)); dur <- as.numeric(field(245, 8))
  ns <- as.integer(field(253, 4)); hbytes <- as.integer(field(185, 8))
  if (is.na(ns) || ns < 1L || !is.finite(dur) || dur <= 0)
    stop("This is not a valid EDF file.", call. = FALSE)
  sh <- readBin(con, "raw", 256L * ns)
  if (length(sh) < 256L * ns) stop("The EDF header is incomplete.", call. = FALSE)
  pos <- 0L
  col <- function(len) {
    v <- vapply(seq_len(ns), function(i) txt(sh[pos + (i - 1L) * len + seq_len(len)]), "")
    pos <<- pos + ns * len
    v
  }
  label <- col(16); col(80); dim <- col(8)
  pmin <- as.numeric(col(8)); pmax <- as.numeric(col(8))
  dmin <- as.numeric(col(8)); dmax <- as.numeric(col(8)); col(80)
  spr <- as.integer(col(8))
  annot <- grepl("annotations", label, ignore.case = TRUE)
  if (all(annot)) stop("The EDF file holds annotations only, no signal.", call. = FALSE)
  if (is.null(channel)) {
    ecg <- which(grepl("ecg|ekg", label, ignore.case = TRUE) & !annot)
    ch <- if (length(ecg)) ecg[1] else which(!annot)[1]
  } else if (is.numeric(channel)) {
    ch <- as.integer(channel)
    if (length(ch) != 1L || ch < 1L || ch > ns || annot[ch])
      stop(sprintf("`channel` must be a signal between 1 and %d.", ns), call. = FALSE)
  } else {
    ch <- match(channel, label)
    if (length(channel) != 1L || is.na(ch))
      stop(sprintf("Channel `%s` not found. Channels: %s.", channel,
                   paste(label[!annot], collapse = ", ")), call. = FALSE)
  }
  seek(con, hbytes)
  bps <- if (bdf) 3L else 2L
  rec_samples <- sum(spr)
  raw <- readBin(con, "raw", n = max(0, file.size(file) - hbytes))
  n_full <- floor(length(raw) / (rec_samples * bps))
  if (n_rec < 0 || n_rec > n_full) n_rec <- n_full
  if (n_rec < 1L) stop("The EDF file holds no data records.", call. = FALSE)
  raw <- raw[seq_len(n_rec * rec_samples * bps)]
  m <- matrix(raw, nrow = rec_samples * bps)
  start <- (cumsum(c(0L, spr))[ch]) * bps
  bytes <- m[start + seq_len(spr[ch] * bps), , drop = FALSE]
  v <- if (bdf) {
    b <- matrix(as.integer(bytes), nrow = 3L)
    x <- b[1, ] + 256L * b[2, ] + 65536L * b[3, ]
    ifelse(x >= 8388608L, x - 16777216L, x)
  } else {
    readBin(as.vector(bytes), "integer", n = length(bytes) / 2L, size = 2L, signed = TRUE,
            endian = "little")
  }
  gain <- (pmax[ch] - pmin[ch]) / (dmax[ch] - dmin[ch])
  sig <- pmin[ch] + (as.numeric(v) - dmin[ch]) * gain
  unit <- dim[ch]
  scale <- switch(tolower(gsub("\u00b5", "u", unit)), uv = 1e-3, v = 1e3, nv = 1e-6, 1)
  if (scale != 1) { sig <- sig * scale; unit <- "mV" }
  fs <- spr[ch] / dur
  out <- .new_ecg(sig, fs, if (nzchar(unit)) unit else "mV", label[ch])
  attr(out, "channels") <- label[!annot]
  st <- tryCatch(as.POSIXct(paste(field(169, 8), field(177, 8)), format = "%d.%m.%y %H.%M.%S",
                            tz = "UTC"), error = function(e) NA)
  if (!is.na(st)) attr(out, "start_time") <- st
  out
}

#' Write signals to an EDF file (used for examples and tests).
#' @noRd
.write_edf <- function(file, signals, fs, labels = names(signals), unit = "mV") {
  signals <- as.data.frame(signals)
  ns <- ncol(signals); dur <- 1
  spr <- rep(as.integer(fs), ns)
  n_rec <- floor(nrow(signals) / fs)
  pad <- function(s, n) { s <- substr(s, 1L, n); paste0(s, strrep(" ", n - nchar(s))) }
  num <- function(v, n) pad(format(v, scientific = FALSE, trim = TRUE), n)
  pmin <- vapply(signals, min, 0); pmax <- vapply(signals, max, 0)
  same <- pmax <= pmin; pmax[same] <- pmin[same] + 1
  hdr <- paste0(pad("0", 8), pad("X X X X", 80), pad("Startdate X X X X", 80), "01.01.26",
                "00.00.00", num(256 * (ns + 1), 8), pad("", 44), num(n_rec, 8), num(dur, 8),
                num(ns, 4))
  sh <- paste0(paste(vapply(labels, pad, "", 16), collapse = ""),
               paste(rep(pad("", 80), ns), collapse = ""),
               paste(rep(pad(unit, 8), ns), collapse = ""),
               paste(vapply(signif(pmin, 6), num, "", 8), collapse = ""),
               paste(vapply(signif(pmax, 6), num, "", 8), collapse = ""),
               paste(rep(num(-32768, 8), ns), collapse = ""),
               paste(rep(num(32767, 8), ns), collapse = ""),
               paste(rep(pad("", 80), ns), collapse = ""),
               paste(vapply(spr, num, "", 8), collapse = ""),
               paste(rep(pad("", 32), ns), collapse = ""))
  pmin <- signif(pmin, 6); pmax <- signif(pmax, 6)
  dig <- lapply(seq_len(ns), function(j)
    as.integer(round(-32768 + (signals[[j]] - pmin[j]) / (pmax[j] - pmin[j]) * 65535)))
  dig <- lapply(dig, function(v) pmin(pmax(v, -32768L), 32767L))
  con <- file(file, "wb"); on.exit(close(con))
  writeChar(paste0(hdr, sh), con, eos = NULL)
  for (r in seq_len(n_rec)) {
    rows <- (r - 1L) * fs + seq_len(fs)
    for (j in seq_len(ns)) writeBin(dig[[j]][rows], con, size = 2L, endian = "little")
  }
  invisible(file)
}

# Garmin FIT -------------------------------------------------------------------

#' RR intervals of a Garmin FIT file (HRV messages).
#' @noRd
.read_fit_rr <- function(file) {
  n <- file.size(file)
  b <- readBin(file, "raw", n)
  if (n < 14L) stop("This is not a FIT file.", call. = FALSE)
  hs <- as.integer(b[1])
  if (!identical(rawToChar(b[9:12]), ".FIT")) stop("This is not a FIT file.", call. = FALSE)
  u32 <- function(r) sum(as.numeric(as.integer(r)) * 256^(0:3))
  data_size <- u32(b[5:8])
  end <- min(n, hs + data_size)
  p <- hs + 1L
  defs <- list(); rr <- numeric()
  while (p <= end) {
    h <- as.integer(b[p]); p <- p + 1L
    if (bitwAnd(h, 0x80L)) {                     # compressed timestamp data message
      local <- bitwAnd(bitwShiftR(h, 5L), 0x03L)
      def <- defs[[as.character(local)]]
      if (is.null(def)) stop("The FIT file is corrupt.", call. = FALSE)
      p <- p + def$size
      next
    }
    local <- bitwAnd(h, 0x0FL)
    if (bitwAnd(h, 0x40L)) {                     # definition message
      arch <- as.integer(b[p + 1L])
      gm <- if (arch == 0L) as.integer(b[p + 2L]) + 256L * as.integer(b[p + 3L])
            else 256L * as.integer(b[p + 2L]) + as.integer(b[p + 3L])
      nf <- as.integer(b[p + 4L]); p <- p + 5L
      f <- matrix(as.integer(b[p + seq_len(3L * nf) - 1L]), nrow = 3L)
      p <- p + 3L * nf
      size <- sum(f[2, ])
      if (bitwAnd(h, 0x20L)) {                   # developer fields
        nd <- as.integer(b[p]); p <- p + 1L
        dv <- matrix(as.integer(b[p + seq_len(3L * nd) - 1L]), nrow = 3L)
        p <- p + 3L * nd
        size <- size + sum(dv[2, ])
      }
      defs[[as.character(local)]] <- list(global = gm, fields = f, size = size,
                                          big = arch == 1L)
    } else {                                     # data message
      def <- defs[[as.character(local)]]
      if (is.null(def)) stop("The FIT file is corrupt.", call. = FALSE)
      if (def$global == 78L) {                   # hrv: field 0, uint16 array, 1/1000 s
        off <- 0L
        for (k in seq_len(ncol(def$fields))) {
          sz <- def$fields[2, k]
          if (def$fields[1, k] == 0L) {
            v <- readBin(b[p + off + seq_len(sz) - 1L], "integer", n = sz / 2L, size = 2L,
                         signed = FALSE, endian = if (def$big) "big" else "little")
            rr <- c(rr, v[v != 65535L] / 1000)
          }
          off <- off + sz
        }
      }
      p <- p + def$size
    }
  }
  if (!length(rr))
    stop("The FIT file has no RR intervals (HRV messages). Turn on HRV or RR logging on the device.",
         call. = FALSE)
  rr * 1000
}

#' Write RR intervals (ms) as HRV messages of a FIT file (examples and tests).
#' @noRd
.write_fit_rr <- function(file, rr_ms, per_message = 5L) {
  u16 <- function(v, endian = "little") writeBin(as.integer(v), raw(), size = 2L, endian = endian)
  body <- raw()
  # file_id definition (local 0, global 0) and data: type = 4 (activity)
  body <- c(body, as.raw(0x40), as.raw(0), as.raw(0), u16(0), as.raw(1),
            as.raw(c(0, 1, 0)), as.raw(0), as.raw(4))
  # hrv definition (local 1, global 78), field 0 of per_message uint16
  body <- c(body, as.raw(0x41), as.raw(0), as.raw(0), u16(78), as.raw(1),
            as.raw(c(0, 2 * per_message, 0x84)))
  v <- round(rr_ms)
  for (i in seq(1L, length(v), by = per_message)) {
    chunk <- v[i:min(length(v), i + per_message - 1L)]
    chunk <- c(chunk, rep(65535L, per_message - length(chunk)))
    body <- c(body, as.raw(0x01), u16(chunk))
  }
  hdr <- c(as.raw(12), as.raw(0x10), u16(2100), writeBin(length(body), raw(), size = 4L,
                                                         endian = "little"), charToRaw(".FIT"))
  writeBin(c(hdr, body, as.raw(c(0, 0))), file)
  invisible(file)
}

# Internal ---------------------------------------------------------------------

.time_scale <- function(name) {
  n <- tolower(name)
  if (grepl("\\[ns\\]|\\(ns\\)|_ns$", n)) return(1e-9)
  if (grepl("\\[us\\]|\\(us\\)|_us$", n)) return(1e-6)
  if (grepl("\\[ms\\]|\\(ms\\)|_ms$", n)) return(1e-3)
  1
}

.ecg_unit <- function(name) {
  n <- tolower(name)
  if (grepl("\\[(uv|\u00b5v)\\]|\\((uv|\u00b5v)\\)|_uv$", n)) return("uV")
  if (grepl("\\[mv\\]|\\(mv\\)|_mv$", n)) return("mV")
  NULL
}

.fmt_duration <- function(s) {
  if (s < 120) sprintf("%s s", format(round(s, 1))) else
    if (s < 7200) sprintf("%s min", format(round(s / 60, 1))) else
      sprintf("%s h", format(round(s / 3600, 2)))
}
