#' Low-Pass Filter for RR Interval Signals with Edge Trimming
#'
#' This function cleans an RR interval (RRi) signal by applying a Butterworth low-pass filter
#' using zero-phase filtering (via \code{filtfilt} from the \pkg{signal} package) and then trimming
#' the edges of the filtered signal to remove potential artifacts. This approach is particularly useful
#' for preprocessing RRi data in the context of cardiovascular monitoring and non-linear modeling (see
#' Castillo-Aguilar et al. 2025).
#'
#' The filtering step is performed with a Butterworth filter of order \code{n} and critical frequency \code{W},
#' where \code{W} is normalized relative to the Nyquist frequency (i.e. a value between 0 and 1). To avoid edge
#' artifacts produced by filtering, the function sets the first and last \code{abs} samples to \code{NA}.
#'
#' @param x A numeric vector representing the RRi signal to be filtered.
#' @param n An integer specifying the filter order for the Butterworth filter. Default is \code{3}.
#' @param W A numeric value (between 0 and 1) specifying the normalized critical frequency for the low-pass filter.
#'   Default is \code{0.5}.
#' @param abs An integer indicating the number of samples at both the beginning and end of the filtered signal
#'   to be trimmed (set to \code{NA}) to remove edge artifacts. Default is \code{5}. Use \code{0} to keep
#'   every sample.
#' @param type Filter type passed to [signal::butter()]: \code{"low"} (default), \code{"high"},
#'   \code{"pass"} (band-pass) or \code{"stop"} (band-stop). For \code{"pass"} and \code{"stop"}, \code{W}
#'   must be a length-2 vector of normalized frequencies.
#'
#' @returns A numeric vector of the same length as \code{x} containing the denoised RRi signal, with the first and last
#'   \code{abs} values set to \code{NA}.
#'
#' @details
#' This function is part of the CardioCurveR package, designed to facilitate robust analysis of RR interval fluctuations.
#' Filtering is performed using a zero-phase forward and reverse digital filter (\code{filtfilt}) to ensure that the phase
#' of the signal is preserved. The \code{trim} sub-function sets the first and last \code{abs} samples to \code{NA} to mitigate
#' the impact of filter transients. These steps are crucial when preparing RRi signals for further non-linear modeling,
#' such as the dual-logistic model described in Castillo-Aguilar et al. (2025).
#'
#' @references
#' Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
#' (2025). Enhancing cardiovascular monitoring: a non-linear model for
#' characterizing RR interval fluctuations in exercise and recovery.
#' *Scientific Reports*, 15, 8628. \doi{10.1038/s41598-025-93654-6}
#'
#' @seealso [detect_rpeaks()], [detrend_rri()].
#'
#' @examples
#'
#' # Example: Simulate a noisy RRi signal
#' time <- seq(0, 60, length.out = 150)
#'
#' set.seed(123)
#'
#' # Simulated RRi signal (in ms) with added noise
#' RRi <- 1000 + sin(seq(0, 2*pi, length.out = 150)) * 50 + rnorm(150, sd = 10)
#'
#' # Clean the signal using the default settings
#' RRi_clean <- filter_signal(x = RRi, n = 3, W = 0.5, abs = 5)
#'
#' # Plot the original and filtered signals
#' library(ggplot2)
#'
#' ggplot() +
#'   geom_line(aes(time, RRi), linewidth = 0.4, colour = cardio_colors()[["signal"]]) +
#'   geom_line(aes(time, RRi_clean), linewidth = 0.8, colour = cardio_colors()[["fit"]],
#'             na.rm = TRUE) +
#'   labs(x = "Time (s)", y = "RR interval (ms)",
#'        title = "Original (grey) and filtered (blue) signal") +
#'   theme_cardio()
#'
#' @importFrom signal butter filtfilt
#' @export
filter_signal <- function(x, n = 3, W = 0.5, abs = 5,
                          type = c("low", "high", "pass", "stop")) {
  type <- match.arg(type)
  .check_numeric(x, "x", min_len = 2L)
  .check_scalar(n, "n", 1)
  .check_scalar(abs, "abs", 0)
  if (!is.numeric(W) || any(!is.finite(W)) || any(W <= 0) || any(W >= 1) ||
      length(W) != if (type %in% c("pass", "stop")) 2L else 1L)
    stop("`W` must hold normalized frequencies in (0, 1): one for 'low'/'high', ",
         "two for 'pass'/'stop'.", call. = FALSE)
  if (anyNA(x))
    stop("`x` contains missing values; correct them first (see correct_artifacts()).",
         call. = FALSE)
  if (2 * abs >= length(x))
    warning("`abs` trims the whole signal; every value is returned as NA.", call. = FALSE)

  trim <- function(x, abs) {
    if (abs == 0) return(x)
    x_len <- length(x)
    ind <- c(seq_len(abs), (x_len - abs + 1):x_len)
    x[ind] <- NA
    x
  }

  x_denoised <- signal::filtfilt(
    filt = signal::butter(n = n, W = W, type = type),
    x = x
  )

  trim(x_denoised, abs = abs)
}
