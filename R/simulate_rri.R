#' Simulate a beat-by-beat RR recording around exercise
#'
#' Generates a realistic RR-interval series for teaching, examples and power
#' analyses. The mean follows the dual-logistic model ([dual_logistic()]) and
#' the beat-to-beat variability follows the BAND standard-deviation model, so a
#' recording can be fitted with [estimate_RRi_curve()] or [fit_band()] and the
#' estimates compared with the truth. Variability mixes a respiratory
#' oscillation (HF) with a slower, irregular rhythm around `lf_freq` (an AR(2)
#' resonance in time, like Mayer waves in the LF band), and a share of beats
#' can be replaced by ectopic or missed beats to practise cleaning.
#'
#' @param duration Length of the recording in minutes (default 20).
#' @param params Named dual-logistic parameters `alpha`, `beta`, `c`, `lambda`,
#'   `phi`, `tau` and `delta` (time in minutes), as in [dual_logistic()].
#' @param sd_params Named BAND parameters for the SDNN: `alpha_s` (resting SDNN
#'   in ms), `f_s` (relative change during exercise, between -1 and 1) and `c_s`
#'   (share of that change recovered).
#' @param resp_freq Breathing frequency in Hz (default 0.25).
#' @param lf_freq Centre frequency in Hz of the slower rhythm (default 0.1).
#' @param hf_share Share of the variance carried by the respiratory oscillation
#'   (HF); the rest is carried by the slower rhythm (LF). One value keeps it
#'   constant; two values, `c(rest, exercise)` (default `c(0.6, 0.3)`), let it
#'   change with the BAND coupling \eqn{C(t) = D_1(t)\{1 - D_2(t)\}}, which is 0
#'   at rest and after full recovery and close to 1 during exercise.
#' @param artifacts Share of beats replaced by artifacts (default 0.01): half
#'   are premature beats followed by a compensatory pause and half are missed
#'   beats (two intervals merged).
#' @param seed Optional random seed.
#'
#' @returns An [rri][as_rri] object with time in minutes, the true mean and
#'   SDNN (`RRi_mean`, `RRi_sd`), a logical `true_artifact` column marking the planted artifacts, and the true
#'   parameters in `attr(x, "truth")`.
#'
#' @seealso [as_rri()], [clean_rri()], [estimate_RRi_curve()], [fit_band()].
#'
#' @examples
#' rr <- simulate_rri(seed = 1)
#' rr
#' plot(rr)
#'
#' # Clean it and recover the curve
#' fit <- estimate_RRi_curve(clean_rri(rr))
#' rbind(truth = attr(rr, "truth")$params, estimate = coef(fit))
#'
#' @export
simulate_rri <- function(duration = 20,
                         params = c(alpha = 800, beta = -380, c = 0.85, lambda = -3,
                                    phi = -2, tau = 6, delta = 3),
                         sd_params = c(alpha_s = 40, f_s = -0.6, c_s = 1),
                         resp_freq = 0.25, lf_freq = 0.1, hf_share = c(0.6, 0.3), artifacts = 0.01,
                         seed = NULL) {
  .check_scalar(duration, "duration", 0, lower_open = TRUE)
  .check_scalar(resp_freq, "resp_freq", 0, lower_open = TRUE)
  .check_scalar(lf_freq, "lf_freq", 0, lower_open = TRUE)
  if (!is.numeric(hf_share) || !length(hf_share) %in% 1:2 || any(hf_share < 0 | hf_share > 1))
    stop("`hf_share` must be one or two numbers between 0 and 1.", call. = FALSE)
  .check_scalar(artifacts, "artifacts", 0, 0.5)
  params <- .dl_order(params, "params")
  if (!all(c("alpha_s", "f_s", "c_s") %in% names(sd_params)))
    stop("`sd_params` must contain alpha_s, f_s and c_s.", call. = FALSE)
  if (abs(sd_params[["f_s"]]) >= 1) stop("`f_s` must be between -1 and 1.", call. = FALSE)
  if (!is.null(seed)) set.seed(seed)

  # Components in minutes (D1 falls with lambda < 0, D2 rises with phi < 0).
  d1 <- function(t) 1 / (1 + exp(params[["lambda"]] * (t - params[["tau"]])))
  d2 <- function(t) 1 / (1 + exp(params[["phi"]] * (t - params[["tau"]] - params[["delta"]])))
  mu <- function(t) params[["alpha"]] + params[["beta"]] * (d1(t) - params[["c"]] * d2(t))
  sdf <- function(t) sd_params[["alpha_s"]] *
    (1 + sd_params[["f_s"]] * (d1(t) - sd_params[["c_s"]] * d2(t)))

  # Beat times: iterate on the mean, which is smooth, then add the noise.
  n_max <- ceiling(duration * 60000 / max(50, min(mu(seq(0, duration, length.out = 500))))) + 10
  tb <- numeric(n_max); m <- numeric(n_max)
  t <- 0; k <- 0L
  while (t < duration && k < n_max) {
    k <- k + 1L; tb[k] <- t; m[k] <- mu(t); t <- t + m[k] / 60000
  }
  tb <- tb[seq_len(k)]; m <- m[seq_len(k)]
  s <- sdf(tb)

  # LF rhythm: AR(2) resonance at lf_freq on a 4 Hz time grid, read at the beats.
  grid <- seq(0, max(tb) * 60 + 1, by = 0.25)
  th <- 2 * pi * lf_freq * 0.25
  ar <- as.numeric(stats::arima.sim(list(ar = c(2 * 0.98 * cos(th), -0.98^2)), length(grid)))
  ar <- stats::approx(grid, (ar - mean(ar)) / stats::sd(ar), tb * 60)$y
  hf <- sqrt(2) * sin(2 * pi * resp_freq * tb * 60 + stats::runif(1, 0, 2 * pi))
  h <- hf_share[1] + (hf_share[length(hf_share)] - hf_share[1]) * d1(tb) * (1 - d2(tb))
  rr <- m + s * (sqrt(1 - h) * ar + sqrt(h) * hf)
  rr <- pmax(rr, 200)

  art <- logical(k)
  n_art <- round(artifacts * k)
  if (n_art > 0L) {
    idx <- sort(sample(seq(2L, k - 2L), n_art))
    idx <- idx[c(TRUE, diff(idx) > 2L)]
    ectopic <- seq_along(idx) %% 2L == 1L
    e <- idx[ectopic]; ms <- idx[!ectopic]
    rr[e + 1L] <- rr[e + 1L] + 0.4 * rr[e]
    rr[e] <- 0.6 * rr[e]
    rr[ms] <- rr[ms] + rr[ms + 1L]
    art[c(e, e + 1L, ms)] <- TRUE
    keep <- !(seq_len(k) %in% (ms + 1L))
    rr <- rr[keep]; art <- art[keep]
  }
  time <- c(0, cumsum(rr[-length(rr)])) / 60000
  m <- unname(mu(time)); s <- unname(sdf(time))

  out <- as_rri(data.frame(time = time, RRi = rr, RRi_mean = m, RRi_sd = s, true_artifact = art),
                unit = "ms", time_unit = "min", column = "RRi")
  attr(out, "truth") <- list(params = params, sd_params = sd_params[c("alpha_s", "f_s", "c_s")],
                             resp_freq = resp_freq, lf_freq = lf_freq,
                             hf_share = hf_share)
  out
}
