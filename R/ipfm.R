# Integral pulse frequency modulation ------------------------------------------

#' Simulate beats with the integral pulse frequency modulation (IPFM) model
#'
#' The IPFM model is the classic description of how autonomic modulation of
#' the sinoatrial node turns into beat times: a pacemaker integrates
#' \eqn{1 + m(t)} and fires each time the integral reaches the mean interval
#' \eqn{T},
#' \deqn{\int_{t_{k-1}}^{t_k} \left(1 + m(t)\right) dt = T,}
#' where the modulating signal \eqn{m(t)} (dimensionless, \eqn{|m| < 1}) stands
#' for the net autonomic input (Mateo & Laguna, 2000). It is the standard way
#' to generate RR series with known spectral content, for instance to test
#' spectral estimators such as [psd_rri()] and [psd_ar()].
#'
#' @param duration Length of the recording in seconds.
#' @param mean_rr Mean RR interval \eqn{T} in ms.
#' @param lf,hf Low- and high-frequency components of \eqn{m(t)} as
#'   `c(amplitude, freq)`, with the amplitude as a fraction of `mean_rr` and
#'   the frequency in Hz. Set the amplitude to 0 to drop a component.
#' @param modulation Optional extra modulation: a function of time (s) that
#'   returns values of \eqn{m(t)}, added to the two components (for example a
#'   slow trend or a change between phases).
#' @param jitter Standard deviation (ms) of random variation of the firing
#'   threshold from beat to beat, which adds broadband variability.
#' @param seed Optional random seed.
#'
#' @returns An [rri] object (time in seconds) with the attributes `ipfm`
#'   (the settings) and `modulation` (\eqn{m(t)} sampled at 4 Hz).
#'
#' @references
#' Mateo, J., & Laguna, P. (2000). Improved heart rate variability signal
#' analysis from the beat occurrence times according to the IPFM model.
#' *IEEE Transactions on Biomedical Engineering*, 47(8), 985-996.
#' \doi{10.1109/10.855925}
#'
#' @seealso [simulate_rri()] for whole rest-exercise-recovery recordings,
#'   [simulate_spark()] for the stochastic integrate-and-fire model of SPARK.
#'
#' @examples
#' rr <- simulate_ipfm(duration = 300, seed = 1)
#' plot(rr)
#' plot(psd_rri(rr))
#'
#' # a sympathetic-like shift halfway through
#' rr2 <- simulate_ipfm(duration = 600, hf = c(0.02, 0.25),
#'                      modulation = function(t) ifelse(t > 300, 0.15, 0))
#' plot(rr2)
#' @export
simulate_ipfm <- function(duration = 300, mean_rr = 800, lf = c(0.04, 0.1),
                          hf = c(0.04, 0.25), modulation = NULL, jitter = 10,
                          seed = NULL) {
  .check_scalar(duration, "duration", 10)
  .check_scalar(mean_rr, "mean_rr", 200, 3000)
  .check_scalar(jitter, "jitter", 0, mean_rr / 4)
  for (nm in c("lf", "hf")) {
    v <- get(nm)
    if (!is.numeric(v) || length(v) != 2L || any(!is.finite(v)) || v[1] < 0 || v[2] <= 0)
      stop(sprintf("`%s` must be c(amplitude >= 0, freq > 0).", nm), call. = FALSE)
  }
  if (!is.null(modulation) && !is.function(modulation))
    stop("`modulation` must be a function of time in seconds.", call. = FALSE)
  if (!is.null(seed)) set.seed(seed)

  T <- mean_rr / 1000; dt <- 0.002
  t <- seq(0, duration + 2 * T, by = dt)
  m <- lf[1] * sin(2 * pi * lf[2] * t) + hf[1] * sin(2 * pi * hf[2] * t)
  if (!is.null(modulation)) {
    extra <- modulation(t)
    if (!is.numeric(extra) || length(extra) != length(t) || any(!is.finite(extra)))
      stop("`modulation(t)` must return one finite number per time point.", call. = FALSE)
    m <- m + extra
  }
  if (max(abs(m)) >= 1) stop("The modulation must stay within (-1, 1).", call. = FALSE)

  integ <- c(0, cumsum((1 + m[-1] + 1 + m[-length(m)]) / 2 * dt))   # trapezoid
  n_max <- ceiling(max(integ) / T * 1.2) + 5L
  thr <- T + stats::rnorm(n_max, 0, jitter / 1000)
  thr <- pmax(thr, T / 4)
  targets <- cumsum(thr)
  targets <- targets[targets <= max(integ)]
  beats <- stats::approx(integ, t, xout = targets, ties = "ordered")$y
  beats <- beats[beats <= duration]
  if (length(beats) < 3L) stop("`duration` is too short for this `mean_rr`.", call. = FALSE)
  rr <- diff(c(0, beats)) * 1000

  out <- .new_rri(data.frame(time = beats, RRi = rr), time_unit = "s")
  keep <- seq(1L, length(t), by = round(0.25 / dt))
  attr(out, "modulation") <- data.frame(time = t[keep], m = m[keep])[t[keep] <= duration, ]
  attr(out, "ipfm") <- list(mean_rr = mean_rr, lf = lf, hf = hf, jitter = jitter,
                            modulation = !is.null(modulation))
  out
}
