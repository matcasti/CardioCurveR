#' Simulate a beat-by-beat RR recording around exercise
#'
#' Generates a realistic RR-interval series for teaching, examples and power
#' analyses. The mean follows the dual-logistic model ([dual_logistic()]) and
#' the beat-to-beat variability follows the BAND standard-deviation model, so a
#' recording can be fitted with [estimate_RRi_curve()] or [fit_band()] and the
#' estimates compared with the truth. A share of beats can be replaced by
#' ectopic or missed beats to practise cleaning.
#'
#' By default (`engine = "spark"`) the beats come from the SPARK generative
#' model ([simulate_spark()]): a pacemaker integrates its rate
#' \eqn{\nu_0 - x_p(t) + x_s(t)} and fires each time the accumulated phase
#' reaches 1 (integral pulse frequency modulation). The vagal-like drive
#' \eqn{x_p} carries the resting vagal brake, its withdrawal during exercise
#' and the respiratory sinus arrhythmia, with a breathing rate that drifts
#' slowly; the sympathetic-like drive \eqn{x_s} carries the rise in rate once
#' vagal withdrawal is spent and a slower rhythm around `lf_freq` (like Mayer
#' waves). Each drive also has its own Ornstein-Uhlenbeck noise. The beat times
#' are produced by this mechanism rather than added to a smooth curve, so the
#' series behaves like a real recording. The drives at each beat are returned
#' (`x_p`, `x_s`, in Hz). `engine = "gaussian"` keeps the earlier generator,
#' which adds a respiratory sine and an AR(2) rhythm directly to the RR
#' intervals.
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
#'   (HF); the rest is carried by the slower rhythms (LF and below). One value
#'   keeps it constant; two values, `c(rest, exercise)` (default `c(0.6, 0.3)`),
#'   let it change with the BAND coupling \eqn{C(t) = D_1(t)\{1 - D_2(t)\}},
#'   which is 0 at rest and after full recovery and close to 1 during exercise.
#' @param artifacts Share of beats replaced by artifacts (default 0.01): half
#'   are premature beats followed by a compensatory pause and half are missed
#'   beats (two intervals merged).
#' @param seed Optional random seed.
#' @param engine `"spark"` (default) to generate the beats with the SPARK
#'   model, or `"gaussian"` for the earlier generator.
#' @param spark Settings of the SPARK engine: a list with any of `vagal`
#'   (resting vagal brake on the rate, Hz, default 0.4), `kp` and `ks`
#'   (clearance rates of the vagal-like and sympathetic-like noise, 1/s,
#'   defaults 1/4 and 1/150), `lR` (threshold jitter, default 0.02) and `h`
#'   (integration step in seconds, default 0.02).
#'
#' @returns An [rri][as_rri] object with time in minutes, the true mean and
#'   SDNN (`RRi_mean`, `RRi_sd`), a logical `true_artifact` column marking the
#'   planted artifacts and, with the SPARK engine, the vagal-like and
#'   sympathetic-like drives at each beat (`x_p`, `x_s`, Hz). The true
#'   parameters are in `attr(x, "truth")`.
#'
#' @seealso [as_rri()], [clean_rri()], [estimate_RRi_curve()], [fit_band()],
#'   [simulate_spark()] for resting SPARK recordings, and [sim_RRi] and
#'   [sim_cohort] for ready-made datasets.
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
#' # The two autonomic drives that produced the beats
#' library(ggplot2)
#' ggplot(rr, aes(time)) +
#'   geom_line(aes(y = x_p, colour = "vagal-like")) +
#'   geom_line(aes(y = x_s, colour = "sympathetic-like")) +
#'   labs(x = "Time (min)", y = "Drive (Hz)", colour = NULL) + theme_cardio()
#'
#' # A fitter participant: more vagal tone, a larger drop and a faster recovery
#' fitter <- simulate_rri(params = c(alpha = 950, beta = -500, c = 0.95, lambda = -3,
#'                                   phi = -3, tau = 6, delta = 3),
#'                        spark = list(vagal = 0.6), seed = 2)
#' plot(fitter)
#'
#' @export
simulate_rri <- function(duration = 20,
                         params = c(alpha = 800, beta = -380, c = 0.85, lambda = -3,
                                    phi = -2, tau = 6, delta = 3),
                         sd_params = c(alpha_s = 40, f_s = -0.6, c_s = 1),
                         resp_freq = 0.25, lf_freq = 0.1, hf_share = c(0.6, 0.3), artifacts = 0.01,
                         seed = NULL, engine = c("spark", "gaussian"), spark = list()) {
  engine <- match.arg(engine)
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
  if (!is.list(spark) || (length(spark) && (is.null(names(spark)) || any(names(spark) == ""))))
    stop("`spark` must be a named list, e.g. list(vagal = 0.5).", call. = FALSE)
  bad <- setdiff(names(spark), c("vagal", "kp", "ks", "lR", "h"))
  if (length(bad))
    stop("Unknown `spark` setting(s): ", paste(bad, collapse = ", "),
         ". Use vagal, kp, ks, lR or h.", call. = FALSE)
  sp <- utils::modifyList(list(vagal = 0.4, kp = 1 / 4, ks = 1 / 150, lR = 0.02, h = 0.02), spark)
  for (nm in c("vagal", "kp", "ks")) .check_scalar(sp[[nm]], nm, 0, lower_open = TRUE)
  .check_scalar(sp$h, "h", 0, 0.1, lower_open = TRUE)
  .check_scalar(sp$lR, "lR", 0)
  if (!is.null(seed)) set.seed(seed)

  # Components in minutes (D1 falls with lambda < 0, D2 rises with phi < 0).
  d1 <- function(t) 1 / (1 + exp(params[["lambda"]] * (t - params[["tau"]])))
  d2 <- function(t) 1 / (1 + exp(params[["phi"]] * (t - params[["tau"]] - params[["delta"]])))
  mu <- function(t) params[["alpha"]] + params[["beta"]] * (d1(t) - params[["c"]] * d2(t))
  sdf <- function(t) sd_params[["alpha_s"]] *
    (1 + sd_params[["f_s"]] * (d1(t) - sd_params[["c_s"]] * d2(t)))
  hsh <- function(t) hf_share[1] + (hf_share[length(hf_share)] - hf_share[1]) * d1(t) * (1 - d2(t))

  if (engine == "spark") {
    if (min(mu(seq(0, duration, length.out = 500))) < 250)
      stop("`params` give mean RR intervals below 250 ms; check `alpha` and `beta`.",
           call. = FALSE)
    sim <- .spark_beats(duration, mu, sdf, hsh, resp_freq, lf_freq, sp)
    rr <- sim$rr
  } else {
    rr <- .gaussian_beats(duration, mu, sdf, hsh, resp_freq, lf_freq)
  }
  k <- length(rr)

  art <- logical(k)
  keep <- rep(TRUE, k)
  n_art <- round(artifacts * k)
  if (n_art > 0L && k > 6L) {
    idx <- sort(sample(seq(2L, k - 2L), min(n_art, k - 3L)))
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

  df <- data.frame(time = time, RRi = rr, RRi_mean = m, RRi_sd = s, true_artifact = art)
  if (engine == "spark") {
    df$x_p <- sim$x_p[keep]
    df$x_s <- sim$x_s[keep]
  }
  out <- as_rri(df, unit = "ms", time_unit = "min", column = "RRi")
  truth <- list(params = params, sd_params = sd_params[c("alpha_s", "f_s", "c_s")],
                resp_freq = resp_freq, lf_freq = lf_freq, hf_share = hf_share,
                engine = engine)
  if (engine == "spark") truth$spark <- sp
  attr(out, "truth") <- truth
  out
}

#' Beat times from the SPARK mechanism: an integrate-and-fire pacemaker
#' driven by a vagal-like and a sympathetic-like drive. Returns RR (ms) and
#' the drives at the start of each interval (Hz).
#' @noRd
.spark_beats <- function(duration, mu, sdf, hsh, resp_freq, lf_freq, sp) {
  h <- sp$h
  ts <- seq(0, duration * 60 + 5, by = h)
  n <- length(ts)
  tm <- ts / 60
  mu_t <- mu(tm)
  nu <- 1000 / mu_t                      # mean rate, beats per second
  nu_rest <- 1000 / mu(0)
  dnu <- nu - nu_rest
  v <- pmin(dnu, 0.8 * sp$vagal)         # vagal withdrawal first, then sympathetic drive
  m_p <- sp$vagal - v
  m_s <- dnu - v
  sd_nu <- 1000 * sdf(tm) / mu_t^2       # rate SD that gives the target SDNN
  hs <- hsh(tm)

  ou <- function(k) {
    a <- exp(-k * h)
    as.numeric(stats::filter(stats::rnorm(n, 0, sqrt(1 - a^2)), a,
                             method = "recursive", init = stats::rnorm(1)))
  }
  # Breathing whose rate drifts slowly, as in a real recording.
  rf <- if (is.function(resp_freq)) resp_freq(tm) else resp_freq
  bf <- pmax(rf * (1 + (sp$resp_drift %||% 0.1) * ou(1 / 20)), 0.05)
  rsa <- sqrt(2) * sin(2 * pi * cumsum(bf) * h + stats::runif(1, 0, 2 * pi))
  # Slower rhythm around lf_freq: an AR(2) resonance on a 4 Hz grid.
  g <- seq(0, max(ts) + 1, by = 0.25)
  th <- 2 * pi * lf_freq * 0.25
  lf <- as.numeric(stats::arima.sim(list(ar = c(2 * 0.98 * cos(th), -0.98^2)), length(g)))
  lf <- stats::approx(g, (lf - mean(lf)) / stats::sd(lf), ts)$y
  slow <- 1 - hs
  x_p <- m_p + sd_nu * (sqrt(hs) * rsa + sqrt(0.3 * slow) * ou(sp$kp))
  x_s <- m_s + sd_nu * sqrt(0.7 * slow) * (sqrt(0.6) * lf + sqrt(0.4) * ou(sp$ks))

  rate <- pmax(nu_rest + sp$vagal - x_p + x_s, 0.3)
  inc <- pmax(rate * h + sqrt(sp$lR * 1e-3 * h) * stats::rnorm(n), 1e-9)
  phase <- stats::runif(1) + cumsum(inc)
  lev <- floor(phase)
  i <- which(diff(lev) > 0L)             # the phase reaches a whole number between i and i + 1
  beats <- ts[i] + (lev[i + 1L] - phase[i]) / inc[i + 1L] * h
  beats <- beats[beats <= beats[1] + duration * 60]
  nb <- length(beats)
  if (nb < 3L) stop("`duration` is too short for a recording.", call. = FALSE)
  at <- function(x) stats::approx(ts, x, xout = beats[-nb])$y
  list(rr = 1000 * diff(beats), x_p = at(x_p), x_s = at(x_s))
}

#' The earlier generator: noise added to the RR intervals around the mean.
#' @noRd
.gaussian_beats <- function(duration, mu, sdf, hsh, resp_freq, lf_freq) {
  n_max <- ceiling(duration * 60000 / max(50, min(mu(seq(0, duration, length.out = 500))))) + 10
  tb <- numeric(n_max); m <- numeric(n_max)
  t <- 0; k <- 0L
  while (t < duration && k < n_max) {
    k <- k + 1L; tb[k] <- t; m[k] <- mu(t); t <- t + m[k] / 60000
  }
  tb <- tb[seq_len(k)]; m <- m[seq_len(k)]
  s <- sdf(tb)
  grid <- seq(0, max(tb) * 60 + 1, by = 0.25)
  th <- 2 * pi * lf_freq * 0.25
  ar <- as.numeric(stats::arima.sim(list(ar = c(2 * 0.98 * cos(th), -0.98^2)), length(grid)))
  ar <- stats::approx(grid, (ar - mean(ar)) / stats::sd(ar), tb * 60)$y
  hf <- sqrt(2) * sin(2 * pi * resp_freq * tb * 60 + stats::runif(1, 0, 2 * pi))
  h <- hsh(tb)
  pmax(m + s * (sqrt(1 - h) * ar + sqrt(h) * hf), 200)
}
