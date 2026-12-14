# Heart rate recovery after exercise ---------------------------------------------

#' Heart rate recovery after exercise
#'
#' Classic indices and the mono-exponential model of the fall in heart rate
#' after exercise:
#'
#' * **HRR30, HRR60 and HRR120**: heart rate at the end of exercise minus heart
#'   rate 30, 60 and 120 s later (bpm). HRR60 is the index of Cole et al.
#'   (1999); in their cohort a fall of 12 bpm or less in the first minute of an
#'   upright recovery predicted mortality.
#' * **T30**: the negative reciprocal of the slope of the regression of
#'   log heart rate on time over the first 30 s of recovery (s), the index of
#'   fast, vagally mediated recovery of Imai et al. (1994).
#' * **Mono-exponential model**:
#'   \deqn{HR(t) = HR_\infty + (HR_0 - HR_\infty) e^{-t/\tau}}
#'   fitted by least squares over the recovery window, with time constant
#'   \eqn{\tau} (s), also from Imai et al. (1994).
#'
#' Heart rate at a given time is the mean of the beats within 2.5 s of it, so
#' single beats do not drive the indices. Clean the recording first with
#' [clean_rri()].
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals
#'   covering the end of exercise and the recovery.
#' @param end Time at which exercise ends, in the time unit of `x`. Give it
#'   when it is known (for example from the test protocol). Otherwise it is
#'   estimated as the breakpoint of a two-slope regression of RR on time
#'   within 60 s of the shortest RR, which finds where heart rate stops rising
#'   (or stays at a plateau) and starts to fall.
#' @param window Length of the recovery used for the exponential fit, in
#'   seconds.
#' @param t30 Window of the log-linear fit for T30, in seconds after `end`.
#'
#' @returns An object of class `hrr_fit` with `indices` (one-row data frame:
#'   `hr_end`, `hrr30`, `hrr60`, `hrr120`, `t30`, `tau`, `hr_inf`, `r_squared`),
#'   `parameters` (estimates of `hr_inf`, `hr_amp` = \eqn{HR_0 - HR_\infty} and
#'   `tau` with standard errors), `data` (time since `end` in s, heart rate,
#'   fitted values) and `end`. Methods: `print`, `summary`, `coef`, `predict`
#'   and `plot`.
#'
#' @references
#' Imai, K., Sato, H., Hori, M., Kusuoka, H., Ozaki, H., Yokoyama, H.,
#' Takeda, H., Inoue, M., & Kamada, T. (1994). Vagally mediated heart rate
#' recovery after exercise is accelerated in athletes but blunted in patients
#' with chronic heart failure. *Journal of the American College of
#' Cardiology*, 24(6), 1529-1535. \doi{10.1016/0735-1097(94)90150-3}
#'
#' Cole, C. R., Blackstone, E. H., Pashkow, F. J., Snader, C. E., & Lauer,
#' M. S. (1999). Heart-rate recovery immediately after exercise as a predictor
#' of mortality. *New England Journal of Medicine*, 341(18), 1351-1357.
#' \doi{10.1056/NEJM199910283411804}
#'
#' @seealso [estimate_RRi_curve()] for the whole rest-exercise-recovery curve.
#'
#' @examples
#' rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
#' rec <- fit_hrr(rr, end = 7.5)   # exercise ended at minute 7.5
#' rec
#' plot(rec)
#' fit_hrr(rr)$end                 # or let it find the end of exercise
#' @aliases hrr_fit
#' @export
fit_hrr <- function(x, end = NULL, window = 300, t30 = c(0, 30)) {
  .check_scalar(window, "window", 30)
  .check_interval(t30, "t30", positive = FALSE)
  if (t30[1] < 0 || t30[2] > window)
    stop("`t30` must lie within c(0, window).", call. = FALSE)
  r <- .as_rri_input(x)
  ok <- is.finite(r$RRi) & is.finite(r$time) & r$RRi > 0
  r <- r[ok, ]
  if (nrow(r) < 10L) stop("At least 10 valid beats are needed.", call. = FALSE)
  scale <- if (identical(attr(r, "time_unit"), "min")) 60 else 1
  t <- .time_s(r); hr <- 60000 / r$RRi

  if (is.null(end)) {
    end_s <- .find_exercise_end(t, r$RRi)
  } else {
    .check_scalar(end, "end")
    end_s <- end * scale
    if (end_s < min(t) || end_s >= max(t))
      stop("`end` must fall inside the recording.", call. = FALSE)
  }

  tr <- t - end_s
  rec <- tr >= 0 & tr <= window
  if (sum(rec) < 10L || max(tr[rec]) < 30)
    stop("The recovery after `end` must hold at least 10 beats and 30 s.", call. = FALSE)
  hr_at <- function(s) {
    i <- abs(tr - s) <= 2.5
    if (s > max(tr) + 2.5) return(NA_real_)
    if (!any(i)) i <- which.min(abs(tr - s))
    mean(hr[i])
  }
  hr_end <- { i <- tr >= -5 & tr <= 0; if (any(i)) mean(hr[i]) else hr[which.min(abs(tr))] }

  # T30: log-linear regression over the first seconds of recovery
  i30 <- tr >= t30[1] & tr <= t30[2]
  t30_val <- if (sum(i30) >= 3L) {
    b <- stats::coef(stats::lm(log(hr[i30]) ~ tr[i30]))[[2]]
    if (b < 0) -1 / b else NA_real_
  } else NA_real_

  # Mono-exponential fit
  tt <- tr[rec]; yy <- hr[rec]
  par <- .fit_mono_exp(tt, yy)
  fitted <- .mono_exp(par$est, tt)
  rss <- sum((yy - fitted)^2); tss <- sum((yy - mean(yy))^2)

  idx <- data.frame(hr_end = hr_end,
                    hrr30 = hr_end - hr_at(30), hrr60 = hr_end - hr_at(60),
                    hrr120 = hr_end - hr_at(120), t30 = t30_val,
                    tau = par$est[["tau"]], hr_inf = par$est[["hr_inf"]],
                    r_squared = 1 - rss / tss)
  structure(list(
    indices = idx,
    parameters = data.frame(term = names(par$est), estimate = unname(par$est),
                            std_error = unname(par$se)),
    data = data.frame(time = tt, hr = yy, fitted = fitted),
    t30_window = t30, end = end_s / scale, time_unit = attr(r, "time_unit") %||% "s",
    convergence = par$convergence),
    class = "hrr_fit")
}

#' End of exercise: the breakpoint of a broken-stick regression of RR on time
#' (two slopes, continuous at the breakpoint) within 60 s of the shortest
#' smoothed RR. It handles both a plateau and a ramp at peak effort.
#' @noRd
.find_exercise_end <- function(t, rr) {
  k <- max(3L, round(10 / stats::median(diff(t))))
  k <- min(k + (k %% 2L == 0L), 2L * ((length(rr) - 1L) %/% 2L) + 1L)
  sm <- stats::runmed(rr, k = k, endrule = "median")
  t_min <- t[which.min(sm)]
  near <- abs(t - t_min) <= 60
  tt <- t[near]; yy <- rr[near]
  cand <- tt[tt > min(tt) + 5 & tt < max(tt) - 5]
  if (length(cand) < 3L) return(t_min)
  sse <- vapply(cand, function(tau) {
    X <- cbind(1, tt - tau, pmax(tt - tau, 0))
    sum(stats::lm.fit(X, yy)$residuals^2)
  }, numeric(1))
  cand[which.min(sse)]
}

#' Mono-exponential decay (internal).
#' @noRd
.mono_exp <- function(p, t) p[["hr_inf"]] + p[["hr_amp"]] * exp(-t / p[["tau"]])

#' Least-squares mono-exponential fit with standard errors (internal).
#' For a fixed time constant the asymptote and amplitude are linear, so tau is
#' found by profiling (grid, then a one-dimensional search) and the three
#' parameters are then polished jointly.
#' @noRd
.fit_mono_exp <- function(t, y) {
  n <- length(y)
  prof <- function(lt) {
    X <- cbind(1, exp(-t / exp(lt)))
    f <- stats::lm.fit(X, y)
    list(sse = sum(f$residuals^2), coef = f$coefficients)
  }
  lo <- log(1); hi <- log(max(10 * max(t), 60))
  grid <- seq(lo, hi, length.out = 80)
  sse <- vapply(grid, function(g) prof(g)$sse, numeric(1))
  sse[!is.finite(sse)] <- Inf
  k <- which.min(sse)
  opt <- stats::optimize(function(g) prof(g)$sse,
                         c(grid[max(1L, k - 1L)], grid[min(length(grid), k + 1L)]))
  lt <- opt$minimum; cf <- prof(lt)$coef
  q0 <- c(cf[[1]], cf[[2]], lt)
  f <- function(q) .mono_exp(c(hr_inf = q[[1]], hr_amp = q[[2]], tau = exp(q[[3]])), t)
  obj <- function(q) sum((y - f(q))^2)
  gr <- function(q) {
    e <- exp(-t / exp(q[[3]])); r <- y - f(q)
    -2 * c(sum(r), sum(r * e), sum(r * q[[2]] * e * t / exp(q[[3]])))
  }
  o <- stats::optim(q0, obj, gr, method = "BFGS", control = list(maxit = 500, reltol = 1e-12))
  q <- if (o$value <= obj(q0)) o$par else q0
  est <- c(hr_inf = q[[1]], hr_amp = q[[2]], tau = exp(q[[3]]))
  J <- numDeriv::jacobian(function(p) .mono_exp(c(hr_inf = p[1], hr_amp = p[2], tau = p[3]), t),
                          unname(est))
  s2 <- obj(q) / max(1, n - 3L)
  V <- tryCatch(solve(crossprod(J)) * s2, error = function(e) matrix(NA_real_, 3, 3))
  list(est = est, se = stats::setNames(sqrt(pmax(diag(V), 0)), names(est)),
       convergence = o$convergence)
}

#' @export
print.hrr_fit <- function(x, digits = 3, ...) {
  .check_dots(..., .fn = "print")
  i <- x$indices
  cat("Heart rate recovery\n")
  cat(sprintf("  End of exercise : %g %s, heart rate %.1f bpm\n", round(x$end, 3),
              x$time_unit, i$hr_end))
  cat(sprintf("  HRR30 / HRR60 / HRR120 : %.1f / %.1f / %.1f bpm\n", i$hrr30, i$hrr60, i$hrr120))
  cat(sprintf("  T30 (Imai)      : %.1f s\n", i$t30))
  cat(sprintf("  Exponential fit : tau %.1f s, asymptote %.1f bpm, R-squared %.3f\n",
              i$tau, i$hr_inf, i$r_squared))
  invisible(x)
}

#' Methods for heart rate recovery fits
#'
#' @param object,x An `hrr_fit` object from [fit_hrr()].
#' @param newdata Times since the end of exercise (s) at which to predict
#'   heart rate; by default those of the fit.
#' @param which Panels to draw: `"fit"` (heart rate and exponential fit) and
#'   `"t30"` (log heart rate over the T30 window).
#' @param ... Unused.
#' @returns `summary()` and `coef()` return the parameters; `predict()` a
#'   numeric vector (bpm); `plot()` a `ggplot`/patchwork object.
#' @examples
#' rec <- fit_hrr(clean_rri(simulate_rri(seed = 1), max_artifacts = 1), end = 7.5)
#' coef(rec)
#' predict(rec, newdata = c(0, 60, 120))
#' plot(rec, which = "fit")
#' @name hrr_fit-methods
NULL

#' @rdname hrr_fit-methods
#' @export
summary.hrr_fit <- function(object, ...) {
  .check_dots(..., .fn = "summary")
  out <- object$parameters
  out$z_value <- out$estimate / out$std_error
  out
}

#' @rdname hrr_fit-methods
#' @export
coef.hrr_fit <- function(object, ...) {
  stats::setNames(object$parameters$estimate, object$parameters$term)
}

#' @rdname hrr_fit-methods
#' @export
predict.hrr_fit <- function(object, newdata = NULL, ...) {
  t <- newdata %||% object$data$time
  .check_numeric(t, "newdata")
  .mono_exp(coef(object), t)
}

#' @rdname hrr_fit-methods
#' @export
plot.hrr_fit <- function(x, which = c("fit", "t30"), ...) {
  .check_dots(..., .fn = "plot")
  which <- match.arg(which, several.ok = TRUE)
  col <- cardio_colors(); d <- x$data; i <- x$indices
  p_fit <- p_t30 <- NULL
  if ("fit" %in% which) {
    mk <- data.frame(t = c(0, 60), hr = c(i$hr_end, i$hr_end - i$hrr60))
    p_fit <- ggplot2::ggplot(d, ggplot2::aes(.data$time)) +
      ggplot2::geom_point(ggplot2::aes(y = .data$hr), colour = col[["signal"]], size = 0.8, alpha = 0.7) +
      ggplot2::geom_line(ggplot2::aes(y = .data$fitted), colour = col[["fit"]], linewidth = 0.8) +
      ggplot2::geom_hline(yintercept = i$hr_inf, linetype = 2, colour = col[["neutral"]]) +
      ggplot2::labs(title = "Heart rate recovery",
                    subtitle = sprintf("Exponential fit: tau = %.0f s. HRR60 = %.0f bpm (dots)",
                                       i$tau, i$hrr60),
                    x = "Time after exercise (s)", y = "Heart rate (bpm)") +
      .cardio_theme()
    if (all(is.finite(mk$hr)))
      p_fit <- p_fit + ggplot2::geom_point(data = mk, ggplot2::aes(.data$t, .data$hr),
                                           colour = col[["artifact"]], size = 2.6)
  }
  if ("t30" %in% which) {
    w <- x$t30_window
    s <- d[d$time >= w[1] & d$time <= w[2], , drop = FALSE]
    p_t30 <- ggplot2::ggplot(s, ggplot2::aes(.data$time, log(.data$hr))) +
      ggplot2::geom_point(colour = col[["signal"]], size = 1) +
      ggplot2::geom_smooth(method = "lm", formula = y ~ x, se = FALSE,
                           colour = col[["sympathetic"]], linewidth = 0.8) +
      ggplot2::labs(title = "First 30 s", subtitle = sprintf("T30 = %.0f s", i$t30),
                    x = "Time after exercise (s)", y = "log heart rate") +
      .cardio_theme()
  }
  if (is.null(p_t30)) return(.draw(p_fit))
  if (is.null(p_fit)) return(.draw(p_t30))
  .draw(patchwork::wrap_plots(p_fit, p_t30, widths = c(2, 1)))
}
