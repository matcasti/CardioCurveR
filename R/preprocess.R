#' Remove slow trends from an RR series
#'
#' Removes very slow, non-stationary trends before frequency-domain or
#' nonlinear HRV analysis. The default smoothness-priors method (Tarvainen et
#' al., 2002) acts as a time-varying high-pass filter and is the detrending
#' used by most HRV software.
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals.
#' @param method `"smoothness_priors"` (default), `"polynomial"` or `"loess"`.
#' @param lambda Regularization parameter of the smoothness-priors method. The
#'   cut-off frequency is about `0.189 * fs / sqrt(lambda)`; `lambda = 500`
#'   corresponds to about 0.035 Hz at 4 Hz (Tarvainen et al., 2002).
#' @param degree Polynomial degree for `method = "polynomial"`.
#' @param span Span for `method = "loess"`.
#'
#' @returns An [rri] object in which `RRi` holds the detrended series with the
#'   mean of the original series added back (so values stay in ms), and a new
#'   column `trend` holds the removed trend.
#'
#' @details
#' The smoothness-priors trend is \eqn{z_{trend} = (I + \lambda^2 D_2^T D_2)^{-1} z},
#' where \eqn{D_2} is the second-order difference matrix. The system is banded
#' and is solved exactly with a sparse Cholesky factorization.
#'
#' @references
#' Tarvainen, M. P., Ranta-aho, P. O., & Karjalainen, P. A. (2002). An advanced
#' detrending method with application to HRV analysis. *IEEE Transactions on
#' Biomedical Engineering*, 49(2), 172-175. \doi{10.1109/10.979357}
#'
#' @seealso [resample_rri()], [filter_signal()], [psd_rri()].
#'
#' @examples
#' rr <- clean_rri(sim_RRi$RRi_simulated)
#' dt <- detrend_rri(rr, lambda = 500)
#' head(dt)
#'
#' # A smaller lambda removes more of the slow trend
#' plot(detrend_rri(rr, lambda = 50))
#'
#' # Polynomial and loess trends
#' head(detrend_rri(rr, method = "polynomial", degree = 3))
#' head(detrend_rri(rr, method = "loess", span = 0.2))
#' @export
detrend_rri <- function(x, method = c("smoothness_priors", "polynomial", "loess"),
                        lambda = 500, degree = 2L, span = 0.3) {
  method <- match.arg(method)
  rri <- .as_rri_input(x)
  z <- rri$RRi
  if (anyNA(z))
    stop("The series contains missing values; correct them first (see clean_rri()).",
         call. = FALSE)
  n <- length(z)
  if (n < 5L) stop("At least 5 beats are needed to detrend.", call. = FALSE)

  trend <- switch(method,
    smoothness_priors = {
      .check_scalar(lambda, "lambda", 0, lower_open = TRUE)
      D2 <- Matrix::bandSparse(n - 2L, n, k = 0:2,
                               diagonals = list(rep(1, n - 2L), rep(-2, n - 2L), rep(1, n - 2L)))
      A <- Matrix::Diagonal(n) + lambda^2 * Matrix::crossprod(D2)
      as.numeric(Matrix::solve(A, z))
    },
    polynomial = {
      .check_scalar(degree, "degree", 0)
      idx <- seq_len(n)
      as.numeric(stats::fitted(stats::lm(z ~ stats::poly(idx, degree = max(1L, degree), raw = FALSE))))
    },
    loess = {
      .check_scalar(span, "span", 0, lower_open = TRUE)
      idx <- seq_len(n)
      as.numeric(stats::predict(stats::loess(z ~ idx, span = span)))
    }
  )

  out <- rri
  out$RRi <- z - trend + mean(z)
  out$trend <- trend
  out
}

#' Resample an RR series at a constant rate
#'
#' RR intervals are unevenly spaced in time. Spectral methods based on the FFT
#' (Welch periodogram, wavelets) need an evenly sampled series; this function
#' interpolates the tachogram at `fs` Hz.
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals.
#' @param fs Sampling rate in Hz (default 4 Hz, the usual choice for HRV).
#' @param method `"spline"` (monotone cubic, default; does not overshoot between
#'   beats) or `"linear"`.
#'
#' @returns A data frame with columns `time` (seconds, evenly spaced) and `RRi`
#'   (ms). The attribute `"fs"` stores the sampling rate.
#'
#' @seealso [detrend_rri()], [psd_rri()], [cwt_rri()].
#'
#' @examples
#' rs <- resample_rri(clean_rri(sim_RRi$RRi_simulated), fs = 4)
#' head(rs)
#'
#' # Linear interpolation at 2 Hz
#' head(resample_rri(clean_rri(sim_RRi$RRi_simulated), fs = 2, method = "linear"))
#'
#' # An evenly spaced series for other tools, e.g. stats::spectrum()
#' s <- stats::spectrum(stats::ts(rs$RRi - mean(rs$RRi), frequency = 4), plot = FALSE)
#' s$freq[which.max(s$spec)]
#' @export
resample_rri <- function(x, fs = 4, method = c("spline", "linear")) {
  method <- match.arg(method)
  .check_scalar(fs, "fs", 0, lower_open = TRUE)
  rri <- .as_rri_input(x)
  ok <- is.finite(rri$RRi) & is.finite(rri$time)
  t <- .time_s(rri)[ok]
  rr <- rri$RRi[ok]
  if (length(rr) < 3L) stop("At least 3 valid beats are needed to resample.", call. = FALSE)
  if (is.unsorted(t, strictly = TRUE))
    stop("Beat times must be strictly increasing.", call. = FALSE)

  grid <- seq(t[1], t[length(t)], by = 1 / fs)
  values <- switch(method,
    spline = stats::splinefun(t, rr, method = "monoH.FC")(grid),
    linear = stats::approx(t, rr, xout = grid)$y
  )
  out <- data.frame(time = grid, RRi = values)
  attr(out, "fs") <- fs
  out
}

#' Select or label time windows of an RR series
#'
#' `window_rri()` keeps the beats between two times. `segment_rri()` labels
#' every beat with the protocol phase it belongs to (for instance rest,
#' exercise and recovery), which can then be used to compute HRV indices per
#' phase with [hrv_metrics()].
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals.
#' @param from,to Start and end of the window, in the time unit of `x`.
#' @param breaks Increasing numeric vector of phase boundaries (time unit of `x`),
#'   including the start of the first and the end of the last phase, or the
#'   result of [detect_regimes()] to cut at the changes it found (the segments
#'   then keep their names, `S1`, `S2`, ...).
#' @param labels Phase names, one fewer than `breaks`.
#'
#' @returns An [rri] object: the selected beats for `window_rri()`, or all
#'   beats with an extra factor column `segment` for `segment_rri()` (beats
#'   outside `breaks` get `NA`).
#'
#' @seealso [segment_rri()], [resample_rri()].
#'
#' @examples
#' rr <- as_rri(sim_RRi$RRi_simulated, time = sim_RRi$time, time_unit = "min")
#' window_rri(rr, from = 0, to = 5)
#' seg <- segment_rri(rr, breaks = c(0, 5, 10, 20),
#'                    labels = c("rest", "exercise", "recovery"))
#' table(seg$segment)
#'
#' # Use -Inf and Inf so no beat is left without a phase
#' seg <- segment_rri(clean_rri(rr), breaks = c(-Inf, 5, 10, Inf),
#'                    labels = c("rest", "exercise", "recovery"))
#'
#' # HRV of each phase
#' hrv_metrics(seg, domains = "time", by = "segment")[, c("segment", "mean_rr", "rmssd")]
#'
#' # Colour the phases on the plot
#' plot(seg) + ggplot2::aes(colour = segment)
#' @export
window_rri <- function(x, from = -Inf, to = Inf) {
  rri <- .as_rri_input(x)
  if (!is.numeric(from) || length(from) != 1L || is.na(from))
    stop("`from` must be a single number.", call. = FALSE)
  if (!is.numeric(to) || length(to) != 1L || is.na(to) || to <= from)
    stop("`to` must be a single number larger than `from`.", call. = FALSE)
  keep <- rri$time >= from & rri$time <= to
  out <- rri[keep, ]
  rownames(out) <- NULL
  out
}

#' @rdname window_rri
#' @export
segment_rri <- function(x, breaks, labels = NULL) {
  rri <- .as_rri_input(x)
  if (inherits(breaks, "rri_regimes")) {
    k <- (if (identical(breaks$settings$time_unit, "min")) 60 else 1) /
      (if (identical(attr(rri, "time_unit"), "min")) 60 else 1)
    labels <- labels %||% as.character(breaks$segments$segment)
    breaks <- c(-Inf, breaks$changepoints * k, Inf)
  }
  if (!is.numeric(breaks) || length(breaks) < 2L || is.unsorted(breaks, strictly = TRUE))
    stop("`breaks` must be a strictly increasing numeric vector of length >= 2.",
         call. = FALSE)
  labels <- labels %||% paste0("segment_", seq_len(length(breaks) - 1L))
  if (length(labels) != length(breaks) - 1L)
    stop("`labels` must have one element fewer than `breaks`.", call. = FALSE)
  rri$segment <- cut(rri$time, breaks = breaks, labels = labels,
                     include.lowest = TRUE, right = FALSE)
  out <- sum(is.na(rri$segment) & !is.na(rri$time))
  if (out)
    message(sprintf("%d beat(s) fall outside `breaks` and have no segment; use -Inf or Inf as the first or last break to keep them.", out))
  rri
}
