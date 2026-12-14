#' Detect artifacts and ectopic beats in an RR series
#'
#' Flags beats that are physiologically implausible or inconsistent with their
#' neighbours. Several established rules are available and can be combined; a
#' beat is flagged when any selected rule flags it.
#'
#' @param x An [rri] object, a data frame with RR intervals, or a numeric vector
#'   of RR intervals (ms).
#' @param methods One or more of:
#'   \describe{
#'     \item{`"range"`}{Absolute limits: intervals outside `range` (ms).}
#'     \item{`"percent"`}{Relative change from the last accepted beat larger
#'       than `percent` (Malik et al., 1996; 20% by default). Comparing with the
#'       last accepted beat, not simply the previous one, keeps the normal beat
#'       that follows an ectopic one. The reference starts at the median of the
#'       first five beats and moves to a new level held for five beats.}
#'     \item{`"quotient"`}{Quotient filter (Piskorski & Guzik, 2005): the ratio of
#'       an interval to both neighbours (to the one neighbour at the edges) falls
#'       outside `1 +/- quotient`.}
#'     \item{`"mad"`}{Hampel filter: deviation from a running median larger than
#'       `mad_k` running median absolute deviations (window `window` beats).}
#'     \item{`"loess"`}{Residual from a local regression larger than `mad_k`
#'       times the MAD of the residuals (the rule of [clean_outlier()]).}
#'   }
#' @param range Length-2 numeric vector with the plausible RR range in ms.
#' @param percent Maximum relative change between consecutive beats.
#' @param quotient Maximum deviation of the neighbour ratio from 1.
#' @param mad_k Threshold, in robust standard deviations, for `"mad"` and `"loess"`.
#' @param window Odd window length (beats) of the running median for `"mad"`.
#' @param loess_span Span of the local regression for `"loess"`.
#'
#' @returns A logical vector, `TRUE` for flagged beats, the same length as the
#'   input. Missing intervals are always flagged. The attribute `"by_method"`
#'   holds a logical matrix with one column per rule.
#'
#' @references
#' Task Force of the European Society of Cardiology and the North American
#' Society of Pacing and Electrophysiology (1996). Heart rate variability:
#' standards of measurement, physiological interpretation and clinical use.
#' *Circulation*, 93(5), 1043-1065. \doi{10.1161/01.CIR.93.5.1043}
#'
#' Piskorski, J., & Guzik, P. (2005). Filtering Poincare plots. *Computational
#' Methods in Science and Technology*, 11(1), 39-48.
#' \doi{10.12921/cmst.2005.11.01.39-48}
#'
#' Hampel, F. R. (1974). The influence curve and its role in robust estimation.
#' *Journal of the American Statistical Association*, 69(346), 383-393.
#' \doi{10.1080/01621459.1974.10482962}
#'
#' @seealso [correct_artifacts()], [clean_rri()].
#'
#' @examples
#' flags <- detect_artifacts(sim_RRi$RRi_simulated)
#' sum(flags)
#' head(attr(flags, "by_method"))
#'
#' # Which rule caught what
#' colSums(attr(flags, "by_method"))
#'
#' # Stricter rules for a recording at rest
#' strict <- detect_artifacts(sim_RRi$RRi_simulated, methods = c("range", "percent"),
#'                            range = c(400, 1600), percent = 0.15)
#' sum(strict)
#'
#' # The flagged beats themselves
#' rr <- as_rri(sim_RRi$RRi_simulated)
#' head(rr[flags, ])
#' @export
detect_artifacts <- function(x,
                             methods = c("range", "percent", "mad"),
                             range = c(300, 2000), percent = 0.2,
                             quotient = 0.2, mad_k = 5, window = 31L,
                             loess_span = 0.25) {
  rr <- .rr_vector(x)
  methods <- match.arg(methods, c("range", "percent", "quotient", "mad", "loess"),
                       several.ok = TRUE)
  .check_interval(range, "range")
  .check_scalar(percent, "percent", 0, lower_open = TRUE)
  .check_scalar(quotient, "quotient", 0, 1, lower_open = TRUE, upper_open = TRUE)
  .check_scalar(mad_k, "mad_k", 0, lower_open = TRUE)
  .check_scalar(window, "window", 3)

  n <- length(rr)
  rules <- list(
    range    = function() .flag_range(rr, range),
    percent  = function() .flag_percent(rr, percent),
    quotient = function() .flag_quotient(rr, quotient),
    mad      = function() .flag_hampel(rr, mad_k, window),
    loess    = function() .flag_loess(rr, mad_k, loess_span)
  )
  by_method <- vapply(rules[methods], function(f) f(), logical(n))
  by_method <- matrix(by_method, nrow = n, dimnames = list(NULL, methods))
  by_method[is.na(by_method)] <- FALSE

  flags <- rowSums(by_method) > 0 | is.na(rr)
  attr(flags, "by_method") <- by_method
  flags
}

#' Extract the RR vector (ms) from any supported input.
#' @noRd
.rr_vector <- function(x) {
  if (is.data.frame(x)) return(.as_rri_input(x)$RRi)
  .check_numeric(x, "x")
  as.numeric(x)
}

#' @noRd
.flag_range <- function(rr, range) rr < range[1] | rr > range[2]

#' @noRd
.flag_percent <- function(rr, percent, max_run = 5L) {
  flags <- rep(FALSE, length(rr))
  ok <- which(!is.na(rr))
  if (length(ok) < 2L) return(flags)
  ref <- stats::median(rr[utils::head(ok, 5L)])   # robust start: the first beat may be an artifact
  run <- integer(0)
  for (i in ok) {
    if (abs(rr[i] - ref) / ref > percent) {
      flags[i] <- TRUE
      run <- c(run, i)
      # A sustained new level is a real change, not an artifact: move the reference
      if (length(run) >= max_run) { ref <- stats::median(rr[run]); run <- integer(0) }
    } else {
      ref <- rr[i]; run <- integer(0)
    }
  }
  flags
}

#' @noRd
.flag_quotient <- function(rr, quotient) {
  n <- length(rr)
  prev <- c(NA, rr[-n]); nxt <- c(rr[-1], NA)
  out_of <- function(r) r < 1 - quotient | r > 1 + quotient
  a <- out_of(rr / prev); b <- out_of(rr / nxt)
  # Both neighbours must disagree; at an edge (or next to a gap) the one available decides
  ifelse(is.na(a), b, ifelse(is.na(b), a, a & b)) %in% TRUE
}

#' Hampel filter with a running median and running MAD.
#' @noRd
.flag_hampel <- function(rr, k, window) {
  window <- as.integer(window)
  if (window %% 2L == 0L) window <- window + 1L
  ok <- !is.na(rr)
  if (sum(ok) < 3L) return(rep(FALSE, length(rr)))
  window <- min(window, sum(ok) - (1L - sum(ok) %% 2L))
  filled <- rr
  filled[!ok] <- stats::approx(which(ok), rr[ok], which(!ok), rule = 2)$y
  med <- stats::runmed(filled, window, endrule = "median")
  mad <- 1.4826 * stats::runmed(abs(filled - med), window, endrule = "median")
  mad[mad <= 0] <- stats::mad(filled)
  abs(filled - med) > k * mad
}

#' LOESS residual rule (as in clean_outlier()).
#' @noRd
.flag_loess <- function(rr, k, span) {
  ok <- which(!is.na(rr))
  flags <- rep(FALSE, length(rr))
  if (length(ok) < 5L) return(flags)
  fit <- stats::loess(rr[ok] ~ ok, span = span)
  res <- rr[ok] - stats::predict(fit)
  flags[ok] <- abs(res) > k * stats::mad(res)
  flags
}

#' Correct flagged beats in an RR series
#'
#' Replaces (or removes) the beats flagged by [detect_artifacts()]. Beat times
#' are kept as recorded, so corrections never shift the time axis.
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals.
#' @param flags Logical vector of the same length as the series, `TRUE` for
#'   beats to correct. Defaults to `detect_artifacts(x)`.
#' @param method How to correct flagged beats:
#'   \describe{
#'     \item{`"spline"`}{Monotone cubic interpolation from the neighbouring
#'       valid beats (the default, as in most HRV software).}
#'     \item{`"linear"`}{Linear interpolation.}
#'     \item{`"median"`}{Running median of the valid beats (`window` beats).}
#'     \item{`"remove"`}{Drop the flagged beats.}
#'   }
#' @param window Window (beats) of the running median for `method = "median"`.
#'
#' @returns An [rri] object with the corrected intervals and a logical column
#'   `artifact` marking the corrected beats and `RRi_raw` with the original values.
#'
#' @seealso [detect_artifacts()], [clean_rri()].
#'
#' @examples
#' rr <- as_rri(sim_RRi$RRi_simulated)
#' fixed <- correct_artifacts(rr, method = "spline")
#' fixed
#'
#' # Flags from your own rule: anything under 400 ms
#' flags <- rr$RRi < 400
#' sum(flags)
#' correct_artifacts(rr, flags = flags, method = "linear")
#'
#' # Compare the methods on the same flags
#' f <- detect_artifacts(rr)
#' sapply(c("spline", "linear", "median"), function(m)
#'   mean(correct_artifacts(rr, flags = f, method = m)$RRi))
#' @export
correct_artifacts <- function(x, flags = NULL,
                              method = c("spline", "linear", "median", "remove"),
                              window = 11L) {
  method <- match.arg(method)
  rri <- .as_rri_input(x)
  if (is.null(flags)) flags <- detect_artifacts(rri)
  if (!is.logical(flags) || length(flags) != nrow(rri))
    stop("`flags` must be a logical vector with one value per beat.", call. = FALSE)
  flags <- flags | is.na(rri$RRi)
  flags[is.na(flags)] <- TRUE

  good <- which(!flags)
  if (length(good) < 2L)
    stop("Fewer than two valid beats remain; nothing to interpolate from.", call. = FALSE)

  rr <- rri$RRi
  bad <- which(flags)
  if (length(bad)) {
    rr[bad] <- switch(method,
      spline = stats::splinefun(good, rr[good], method = "monoH.FC")(bad),
      linear = stats::approx(good, rr[good], xout = bad, rule = 2)$y,
      median = {
        k <- min(as.integer(window) + (1L - as.integer(window) %% 2L), length(good) -
                   (1L - length(good) %% 2L))
        med <- stats::runmed(rr[good], max(k, 1L), endrule = "median")
        stats::approx(good, med, xout = bad, rule = 2)$y
      },
      remove = rr[bad]
    )
    # Splines can overshoot beyond the data at the edges; clamp to the valid range
    rr[bad] <- pmin(pmax(rr[bad], min(rr[good])), max(rr[good]))
  }

  out <- rri
  out$RRi_raw <- rri$RRi
  out$RRi <- rr
  out$artifact <- flags
  if (method == "remove") out <- out[!flags, ]
  rownames(out) <- NULL
  res <- .new_rri(out, attr(rri, "time_unit") %||% "s")
  for (a in c("source", "start_time", "rpeaks")) attr(res, a) <- attr(rri, a)
  res
}

#' Clean an RR series in one step
#'
#' Detects and corrects artifacts with sensible defaults, then reports what
#' was changed. Equivalent to `correct_artifacts(x, detect_artifacts(x, ...))`.
#' The cleaning settings and counts are stored in the attribute `"cleaning"`, so
#' the preprocessing of every recording can be reported.
#'
#' @inheritParams correct_artifacts
#' @param detect Detection rules passed to `methods` in [detect_artifacts()].
#' @param correct Correction method passed to `method` in [correct_artifacts()].
#' @param max_artifacts Proportion of flagged beats above which a warning is
#'   issued, because heavy correction changes HRV indices (default 0.05).
#' @param ... Further arguments for [detect_artifacts()] (e.g. `range`, `percent`).
#'
#' @returns An [rri] object with an `artifact` column.
#'
#' @seealso [detect_artifacts()], [correct_artifacts()], [quality_rri()], and [add_artifacts()] to practise on known errors.
#'
#' @examples
#' clean <- clean_rri(sim_RRi$RRi_simulated)
#' attr(clean, "cleaning")
#' plot(clean)
#'
#' # Detect with the MAD rule only and drop the flagged beats instead of
#' # interpolating them
#' clean_rri(sim_RRi$RRi_simulated, detect = "mad", correct = "remove")
#'
#' # Thresholds go to detect_artifacts(): accept 30% beat-to-beat changes
#' clean_rri(sim_RRi$RRi_simulated, percent = 0.3)
#'
#' # A noisy recording passes with a higher limit on artifacts (no warning)
#' rr <- simulate_rri(artifacts = 0.08, seed = 1)
#' quality_rri(clean_rri(rr, max_artifacts = 0.1))
#' @export
clean_rri <- function(x, detect = c("range", "percent", "mad"),
                      correct = c("spline", "linear", "median", "remove"),
                      max_artifacts = 0.05, ...) {
  correct <- match.arg(correct)
  rri <- .as_rri_input(x)
  flags <- detect_artifacts(rri, methods = detect, ...)
  out <- correct_artifacts(rri, flags, method = correct)

  share <- mean(flags)
  if (share > max_artifacts)
    warning(sprintf("%.1f%% of beats were flagged as artifacts (above %.1f%%); ",
                    100 * share, 100 * max_artifacts),
            "HRV indices from this recording may be unreliable.", call. = FALSE)

  attr(out, "cleaning") <- list(
    detect = detect, correct = correct,
    n_beats = length(flags), n_flagged = sum(flags), share_flagged = share,
    by_method = colSums(attr(flags, "by_method"))
  )
  out
}
