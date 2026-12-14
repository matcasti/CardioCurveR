#' Fit the BAND model (two-stage maximum likelihood)
#'
#' BAND describes an RR recording around a perturbation (exercise, a
#' postural change, ...) as a time-varying mean, a time-varying standard
#' deviation and a time-varying spectral composition, all driven by the same
#' dual-logistic timing (onset `tau`, rates `lambda` and `phi`, delay `delta`).
#' `fit_band()` estimates it in two exact, fast stages:
#'
#' 1. **Mean and SDNN.** A heteroscedastic Gaussian likelihood with
#'    \deqn{\mu(t) = \alpha_r + \beta_r\{D_1(t) - c_r D_2(t)\}}
#'    \deqn{s(t) = \alpha_s\,[1 + f_s\{D_1(t) - c_s D_2(t)\}]}
#'    sharing \eqn{D_1, D_2} (the logistic components of
#'    [estimate_RRi_curve()]), maximised with an analytic gradient and started
#'    from the dual-logistic fit.
#' 2. **Spectral composition.** The residual \eqn{y - \mu(t)} is resampled and
#'    transformed with a Morlet wavelet; the observed band shares
#'    \eqn{q_j(t)} are fitted as \eqn{q_j(t) = q_j^{base} + (q_j^{pert} -
#'    q_j^{base}) C(t)}, with the coupling \eqn{C(t) = D_1(t)\{1 - c_c D_2(t)\}}.
#'    For each \eqn{c_c} this is an exact linear least-squares problem, and
#'    \eqn{c_c \in [0, 1]} is profiled.
#'
#' The full Bayesian BAND model (oscillator basis with Gaussian-process
#' amplitudes) ships with the package as a Stan program; see [band_stan_data()].
#' `fit_band()` is a fast point estimator of the same mean, SDNN and coupling
#' structure, not a replacement for the posterior.
#'
#' @param x An `rri` object, a data frame with time and RR columns, or an
#'   `RRi_fit` from [estimate_RRi_curve()] (its data and estimates are reused).
#'   Time is taken in minutes, as in [estimate_RRi_curve()].
#' @param bands Frequency bands for stage 2, see [hrv_bands()]. Shares are
#'   relative to the total power of these bands. The default, LF and HF, gives
#'   shares in normalized units. VLF can be added
#'   (`bands = hrv_bands()`), but its cone of influence removes about five
#'   minutes at each end of the recording, so it needs long recordings with
#'   several minutes of rest.
#' @param fs Resampling frequency (Hz) for the wavelet transform.
#' @param inside_coi Use only times where every band lies inside the wavelet
#'   cone of influence. If fewer than 30 such times remain, all times are used
#'   with a warning.
#' @param ... Passed to [estimate_RRi_curve()] when `x` is not an `RRi_fit`.
#'
#' @returns An object of class `band_fit` with `data` (time, RRi, mean, sd,
#'   residual), `parameters`, `vcov` (inverse observed information of stage 1),
#'   `loglik`, `convergence`, `shares` (observed and fitted band shares) and
#'   `coupling` (`c_c`, baseline and perturbation shares, `r_squared`).
#'   Methods: `print`, `summary`, `coef`, `vcov`, `predict`, `plot`.
#'
#' @references Castillo-Aguilar, M., Medina-Ortiz, D., Méndez Muñoz, R.,
#'   Mabe-Castro, D., Beelders, N., Uribe-Ojeda, A., Navarrete, M. A., &
#'   Núñez-Espinosa, C. (2026). BAND: a probabilistic framework for modeling
#'   non-stationary heart rate variability in rest-stress-rest dynamics.
#'   *Technologies*, 14(9), 528. \doi{10.3390/technologies14090528}
#'
#'   Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
#'   (2025). Enhancing cardiovascular monitoring: a non-linear model for
#'   characterizing RR interval fluctuations in exercise and recovery.
#'   *Scientific Reports*, 15, 8628. \doi{10.1038/s41598-025-93654-6}
#'
#' @seealso [cwt_rri()], [fit_spark()], [band_stan_data()], [tidy_fit()].
#'
#' @examples
#' fit <- fit_band(clean_rri(as_rri(sim_RRi, time_unit = "min")))
#' fit
#' plot(fit)
#'
#' # Wider HF band for exercise, where breathing gets faster
#' \donttest{
#' fit2 <- fit_band(clean_rri(as_rri(sim_RRi, time_unit = "min")),
#'                  bands = hrv_bands(vlf = NULL, hf = c(0.15, 0.6)))
#' coef(fit2)
#' }
#'
#' # The parameters with confidence intervals, as a table
#' tidy_fit(fit)
#' @aliases band_fit
#' @export
fit_band <- function(x, bands = hrv_bands(vlf = NULL), fs = 4, inside_coi = TRUE, ...) {
  dl <- if (inherits(x, "RRi_fit")) x else {
    r <- .as_rri_input(x)
    ok <- is.finite(r$RRi)
    estimate_RRi_curve(.time_s(r)[ok] / 60, r$RRi[ok], ...)
  }
  t <- dl$data$time; y <- dl$data$RRi
  if (length(y) < 50L) stop("BAND needs at least 50 beats.", call. = FALSE)
  .check_flag(inside_coi, "inside_coi")

  st1 <- .band_stage1(t, y, dl)
  st2 <- .band_stage2(t, y - st1$mean, st1$par, bands, fs, inside_coi)
  structure(list(
    data = data.frame(time = t, RRi = y, mean = st1$mean, sd = st1$sd, residual = y - st1$mean),
    parameters = st1$par, vcov = st1$vcov, loglik = -st1$value,
    convergence = st1$convergence, shares = st2$shares, coupling = st2$coupling,
    bands = bands, fs = fs), class = "band_fit")
}

#' Stage-1 parameter names.
#' @noRd
.band_names <- c("alpha", "beta", "c", "lambda", "phi", "tau", "delta",
                 "alpha_s", "f_s", "c_s")

#' Split the stage-1 vector into mean and SD dual-logistic parameter vectors.
#' @noRd
.band_split <- function(th) {
  shared <- th[c("lambda", "phi", "tau", "delta")]
  list(m = c(th[c("alpha", "beta", "c")], shared),
       s = c(alpha = th[["alpha_s"]], beta = th[["alpha_s"]] * th[["f_s"]], c = th[["c_s"]], shared))
}

#' Negative log-likelihood (up to a constant) and its exact gradient.
#' @noRd
.band_nll <- function(th, t, y) {
  ps <- .band_split(th)
  m <- .dl_eval(t, ps$m); s <- pmax(.dl_eval(t, ps$s), 1e-6)
  r <- y - m
  sum(log(s) + r^2 / (2 * s^2))
}

#' @noRd
.band_grad <- function(th, t, y) {
  ps <- .band_split(th)
  m <- .dl_eval(t, ps$m); s <- pmax(.dl_eval(t, ps$s), 1e-6)
  r <- y - m
  gm <- -r / s^2                       # dNLL/dmu
  gs <- 1 / s - r^2 / s^3              # dNLL/ds
  Jm <- .dl_jacobian(t, ps$m); Js <- .dl_jacobian(t, ps$s)
  D <- .dl_D(t, ps$s); g <- D$d1 - th[["c_s"]] * D$d2
  sh <- c("lambda", "phi", "tau", "delta")
  out <- c(colSums(gm * Jm[, c("alpha", "beta", "c")]),
           colSums(gm * Jm[, sh] + gs * Js[, sh]),
           alpha_s = sum(gs * (1 + th[["f_s"]] * g)),
           f_s = sum(gs * th[["alpha_s"]] * g),
           c_s = sum(gs * (-th[["alpha_s"]] * th[["f_s"]] * D$d2)))
  out[.band_names]
}

#' Stage 1: heteroscedastic Gaussian MLE of the mean and SDNN trajectories.
#' @noRd
.band_stage1 <- function(t, y, dl) {
  p0 <- dl$parameters
  s0 <- stats::sd(dl$data$residual %||% (y - .dl_eval(t, p0)))
  lo <- c(dl$settings$lower_lim %||% c(alpha = 300, beta = -750, c = 0.1, lambda = -10,
                                       phi = -10, tau = min(t), delta = min(t)),
          alpha_s = 1e-3 * s0, f_s = -0.95, c_s = 0)
  hi <- c(dl$settings$upper_lim %||% c(alpha = 2000, beta = -10, c = 2, lambda = -0.1,
                                       phi = -0.1, tau = max(t), delta = max(t)),
          alpha_s = 100 * s0, f_s = 0.95, c_s = 2)
  lo <- lo[.band_names]; hi <- hi[.band_names]
  scale <- pmax(abs(c(unlist(p0)[.dl_names], alpha_s = s0, f_s = 0.5, c_s = 1)[.band_names]), 1e-2)

  starts <- lapply(c(-0.5, 0, 0.5), function(f) {
    th <- c(unlist(p0)[.dl_names], alpha_s = s0, f_s = f, c_s = 1)[.band_names]
    pmin(pmax(th, lo), hi)
  })
  fits <- lapply(starts, function(th) tryCatch(
    stats::optim(th, .band_nll, .band_grad, t = t, y = y, method = "L-BFGS-B",
                 lower = lo, upper = hi, control = list(parscale = scale, maxit = 1000)),
    error = function(e) NULL))
  fits <- fits[!vapply(fits, is.null, logical(1))]
  if (!length(fits)) stop("BAND stage 1 failed from every start.", call. = FALSE)
  best <- fits[[which.min(vapply(fits, `[[`, numeric(1), "value"))]]
  th <- best$par

  H <- numDeriv::jacobian(.band_grad, th, t = t, y = y)
  H <- (H + t(H)) / 2
  V <- tryCatch(solve(H), error = function(e) NULL)
  if (!is.null(V)) dimnames(V) <- list(.band_names, .band_names)
  ps <- .band_split(th)
  list(par = th, value = best$value + length(y) * log(2 * pi) / 2,
       convergence = best$convergence, vcov = V,
       mean = .dl_eval(t, ps$m), sd = .dl_eval(t, ps$s))
}

#' Stage 2: observed wavelet band shares and their coupling to the timing.
#' @noRd
.band_stage2 <- function(t, res, th, bands, fs, inside_coi) {
  ts <- t * 60
  grid <- seq(min(ts), max(ts), by = 1 / fs)
  yi <- stats::approx(ts, res, grid)$y
  f_lo <- min(vapply(bands, `[`, numeric(1), 1)); f_hi <- max(vapply(bands, `[`, numeric(1), 2))
  w <- .morlet_cwt(yi - mean(yi), 1 / fs, f_min = f_lo, f_max = f_hi)
  q <- .cwt_band_shares(w, bands)
  use <- rep(TRUE, nrow(q))
  if (inside_coi) {
    use <- w$coi >= 1 / f_lo
    if (sum(use) < 30L) {
      warning("Fewer than 30 time points have every band inside the cone of influence; ",
              "using all of them. Consider a longer recording or `hrv_bands(vlf = NULL)`.",
              call. = FALSE)
      use <- rep(TRUE, nrow(q))
    }
  }
  use <- use & stats::complete.cases(q)
  tm <- grid / 60
  D <- .dl_D(tm, th)

  ls_fit <- function(cc) {
    C <- D$d1 * (1 - cc * D$d2)
    X <- cbind(1, C[use])
    B <- qr.coef(qr(X), q[use, , drop = FALSE])
    list(B = B, rss = sum((q[use, , drop = FALSE] - X %*% B)^2), C = C)
  }
  cc <- stats::optimize(function(cc) ls_fit(cc)$rss, c(0, 1))$minimum
  f <- ls_fit(cc)
  if (min(f$C[use]) > 0.1 || max(f$C[use]) < 0.5)
    warning("The times used in stage 2 do not cover both rest and the perturbation; ",
            "the baseline or perturbation shares are extrapolated.", call. = FALSE)
  fitted <- cbind(1, f$C) %*% f$B
  colnames(fitted) <- names(bands)
  tss <- sum(sweep(q[use, , drop = FALSE], 2, colMeans(q[use, , drop = FALSE]))^2)
  shares <- data.frame(time = tm, used = use, coupling = f$C,
                       stats::setNames(as.data.frame(q), paste0("observed_", names(bands))),
                       stats::setNames(as.data.frame(fitted), paste0("fitted_", names(bands))))
  list(shares = shares,
       coupling = list(c_c = cc, base = f$B[1, ], pert = f$B[1, ] + f$B[2, ],
                       r_squared = 1 - f$rss / tss, n_used = sum(use)))
}

#' Methods for BAND fits
#'
#' @param x,object A `band_fit` object.
#' @param which Panels to draw: `"mean"` (RR with the mean and \eqn{\pm} SDNN
#'   band), `"sd"` (SDNN trajectory) and `"shares"` (observed and fitted band
#'   shares).
#' @param newdata Optional vector of times (minutes) for `predict()`.
#' @param ... Unused.
#'
#' @returns `print()` returns `x` invisibly; `summary()` a table of estimates
#'   with standard errors and 95% intervals; `coef()` and `vcov()` the
#'   parameters and their covariance; `predict()` a data frame with the mean RR,
#'   the SDNN and the band shares at each time; `plot()` returns a
#'   `ggplot`/`patchwork` object (drawn when printed).
#'
#' @examples
#' fit <- fit_band(clean_rri(as_rri(sim_RRi, time_unit = "min")))
#' fit
#' summary(fit)
#' head(predict(fit, newdata = seq(0, 20, by = 2)))
#'
#' # Pick the panels you need and restyle them like any ggplot
#' plot(fit, which = c("mean", "sd"))
#' @name band_fit-methods
NULL

#' @rdname band_fit-methods
#' @export
print.band_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("<band_fit> BAND model, two-stage maximum likelihood\n\n")
  p <- x$parameters
  cat("Timing   : tau =", format(p[["tau"]], digits = 4), "min, delta =",
      format(p[["delta"]], digits = 4), "min, lambda =", format(p[["lambda"]], digits = 4),
      ", phi =", format(p[["phi"]], digits = 4), "\n")
  cat("Mean RR  : alpha =", format(p[["alpha"]], digits = 5), ", beta =",
      format(p[["beta"]], digits = 5), ", c =", format(p[["c"]], digits = 4), "\n")
  cat("SDNN     : alpha_s =", format(p[["alpha_s"]], digits = 4), "ms, f_s =",
      format(p[["f_s"]], digits = 3), ", c_s =", format(p[["c_s"]], digits = 3), "\n")
  cc <- x$coupling
  cat("Coupling : c_c =", format(cc$c_c, digits = 3), ", R2 of shares =",
      format(cc$r_squared, digits = 3), "\n\n")
  print(.round_df(data.frame(band = names(cc$base), baseline = unname(cc$base),
                             perturbation = unname(cc$pert)), 3), row.names = FALSE)
  invisible(x)
}

#' @rdname band_fit-methods
#' @export
summary.band_fit <- function(object, ...) {
  .check_dots(..., .fn = "summary")
  est <- object$parameters
  se <- if (is.null(object$vcov)) rep(NA_real_, length(est)) else sqrt(pmax(diag(object$vcov), 0))
  structure(list(coefficients = cbind(Estimate = est, `Std. Error` = se,
                                      `z value` = est / se),
                 loglik = object$loglik, n = nrow(object$data), coupling = object$coupling),
            class = "summary.band_fit")
}

#' @export
print.summary.band_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("BAND model: stage 1 (mean and SDNN)\n\n")
  stats::printCoefmat(x$coefficients, has.Pvalue = FALSE)
  cat(sprintf("\nlog-likelihood: %.2f on %d beats\n", x$loglik, x$n))
  cat(sprintf("\nStage 2 (spectral coupling): c_c = %.3f, R2 = %.3f, %d time points\n",
              x$coupling$c_c, x$coupling$r_squared, x$coupling$n_used))
  invisible(x)
}

#' @rdname band_fit-methods
#' @export
coef.band_fit <- function(object, ...) object$parameters

#' @rdname band_fit-methods
#' @export
vcov.band_fit <- function(object, ...) object$vcov

#' @rdname band_fit-methods
#' @export
predict.band_fit <- function(object, newdata = NULL, ...) {
  t <- newdata %||% object$data$time
  ps <- .band_split(object$parameters)
  D <- .dl_D(t, ps$m)
  C <- D$d1 * (1 - object$coupling$c_c * D$d2)
  sh <- outer(C, object$coupling$pert - object$coupling$base) +
    matrix(object$coupling$base, length(t), length(object$coupling$base), byrow = TRUE)
  data.frame(time = t, mean = .dl_eval(t, ps$m), sd = .dl_eval(t, ps$s),
             stats::setNames(as.data.frame(sh), names(object$coupling$base)))
}

#' @rdname band_fit-methods
#' @export
plot.band_fit <- function(x, which = c("mean", "sd", "shares"), ...) {
  .check_dots(..., .fn = "plot")
  which <- match.arg(which, several.ok = TRUE)
  col <- cardio_colors(); d <- x$data
  panels <- list(
    mean = if ("mean" %in% which) {
      ggplot2::ggplot(d, ggplot2::aes(.data$time)) +
        ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$mean - .data$sd, ymax = .data$mean + .data$sd),
                             fill = col[["band"]], alpha = 0.5) +
        ggplot2::geom_line(ggplot2::aes(y = .data$RRi), colour = col[["signal"]], linewidth = 0.3) +
        ggplot2::geom_line(ggplot2::aes(y = .data$mean), colour = col[["fit"]], linewidth = 0.7) +
        ggplot2::labs(title = "RR intervals with the mean and a 1-SDNN band", x = "Time (min)",
                      y = "RR interval (ms)") + .cardio_theme()
    },
    sd = if ("sd" %in% which) {
      ggplot2::ggplot(d, ggplot2::aes(.data$time, .data$sd)) +
        ggplot2::geom_line(colour = col[["fit"]], linewidth = 0.7) +
        ggplot2::scale_y_continuous(n.breaks = 4) +
        ggplot2::labs(title = "Time-varying SDNN", x = "Time (min)", y = "SDNN (ms)") +
        .cardio_theme()
    },
    shares = if ("shares" %in% which) {
      s <- x$shares[x$shares$used, ]; b <- names(x$bands)
      long <- do.call(rbind, lapply(b, function(k) data.frame(
        time = s$time, observed = s[[paste0("observed_", k)]],
        fitted = s[[paste0("fitted_", k)]], band = toupper(k))))
      long$band <- factor(long$band, toupper(b))
      pal <- col[intersect(c("vlf", "lf", "hf"), b)]; names(pal) <- toupper(names(pal))
      ggplot2::ggplot(long, ggplot2::aes(.data$time, colour = .data$band)) +
        ggplot2::geom_line(ggplot2::aes(y = .data$observed), alpha = 0.4, linewidth = 0.3) +
        ggplot2::geom_line(ggplot2::aes(y = .data$fitted), linewidth = 0.8) +
        ggplot2::scale_colour_manual(values = pal) +
        ggplot2::labs(title = "Band shares of the residual (observed and fitted)",
                      x = "Time (min)", y = "Share", colour = NULL) + .cardio_theme()
    })
  .draw(.stack_plots(panels, heights = c(mean = 2, sd = 1.2, shares = 1.6)))
}

#' Data for the Bayesian BAND model in Stan
#'
#' Builds the data list of the full generative BAND model shipped in
#' `system.file("stan", "band.stan", package = "CardioCurveR")`: the oscillator
#' frequencies of each band and the timing priors taken from a dual-logistic fit,
#' as in the BAND paper. Compile and sample it with `cmdstanr` or `rstan`, which
#' are not required by CardioCurveR.
#'
#' @param x An `rri` object, a data frame, or an `RRi_fit`.
#' @param n_sin Number of sinusoids per band.
#' @param bands Three frequency bands (VLF, LF, HF), in Hz.
#' @param ... Passed to [estimate_RRi_curve()] when `x` is not an `RRi_fit`.
#'
#' @returns A named list ready for Stan.
#'
#' @seealso [fit_band()], which fits BAND without Stan.
#'
#' @examples
#' d <- band_stan_data(as_rri(sim_RRi, time_unit = "min"), n_sin = 10)
#' str(d, max.level = 1)
#' \dontrun{
#' mod <- cmdstanr::cmdstan_model(system.file("stan", "band.stan", package = "CardioCurveR"))
#' fit <- mod$sample(data = d, init = 0)
#' }
#' @export
band_stan_data <- function(x, n_sin = 50L,
                           bands = list(vlf = c(0.003, 0.039), lf = c(0.040, 0.149),
                                        hf = c(0.150, 0.400)), ...) {
  .check_scalar(n_sin, "n_sin", lower = 1)
  if (length(bands) != 3L) stop("`bands` must hold exactly three bands (VLF, LF, HF).", call. = FALSE)
  dl <- if (inherits(x, "RRi_fit")) x else {
    r <- .as_rri_input(x); ok <- is.finite(r$RRi)
    estimate_RRi_curve(.time_s(r)[ok] / 60, r$RRi[ok], ...)
  }
  pr <- abs(unlist(dl$parameters))
  list(N = nrow(dl$data), t = dl$data$time, RR = dl$data$RRi, N_sin = as.integer(n_sin),
       freqs = lapply(unname(bands), function(b) seq(b[1], b[2], length.out = n_sin)),
       tau_mu = pr[["tau"]], delta_mu = pr[["delta"]],
       lambda_mu = pr[["lambda"]], phi_mu = pr[["phi"]])
}
