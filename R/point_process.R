# History-dependent inverse Gaussian point process ------------------------------

#' Fit the inverse Gaussian point-process model of heartbeat dynamics
#'
#' Barbieri et al. (2005) model each RR interval \eqn{w_k} (seconds) as the
#' first passage time of an integrate-and-fire pacemaker, which gives an
#' inverse Gaussian distribution whose mean depends linearly on the recent
#' history of intervals,
#' \deqn{w_k \sim \mathrm{IG}(\mu_k, \lambda), \qquad
#'       \mu_k = \theta_0 + \sum_{j = 1}^{p} \theta_j w_{k - j}.}
#' The fit gives, beat by beat, an instantaneous mean and standard deviation
#' of the RR interval and of heart rate, and its goodness of fit can be judged
#' with the time-rescaling theorem (Kolmogorov-Smirnov plot).
#'
#' With `window = NULL` one set of parameters is fitted to the whole record.
#' With a `window` (seconds), the model is refitted on a sliding window every
#' `step` seconds, and each new beat is predicted from the window that ends
#' at it, which tracks changes in autonomic state over time.
#'
#' @param x An [rri] object or numeric vector of RR intervals (ms), cleaned
#'   of artifacts (see [clean_rri()]).
#' @param order Number of past intervals \eqn{p} in the mean (Barbieri et al.
#'   used 8).
#' @param window Optional width of a sliding window in seconds (for example
#'   90).
#' @param step Step between windows in seconds; defaults to 5 s.
#' @param burn_in Number of initial beats left out of the likelihood; at
#'   least `order`. To compare models of different order with
#'   [compare_fits()], give them all the same `burn_in` (the largest order),
#'   so that they are fitted to the same beats.
#' @param time For numeric input, optional beat times (see [as_rri()]).
#'
#' @returns An object of class `pp_fit`, a list with `coefficients`
#'   (\eqn{\theta_0, \ldots, \theta_p} and \eqn{\lambda}), `std_error`,
#'   `instant` (per beat: time, observed `RRi`, predicted mean `mu` and
#'   standard deviation `sd` in ms, heart rate mean `hr_mean` and standard
#'   deviation `hr_sd` in bpm), `ks` (rescaled times `z`, KS statistic and
#'   95% bound), `windows` (per-window estimates, or `NULL`), `loglik`,
#'   `nobs`, `order` and `time_unit`.
#'
#' @references
#' Barbieri, R., Matten, E. C., Alabi, A. A., & Brown, E. N. (2005). A
#' point-process model of human heartbeat intervals: new definitions of heart
#' rate and heart rate variability. *American Journal of Physiology. Heart and
#' Circulatory Physiology*, 288(1), H424-H435. \doi{10.1152/ajpheart.00482.2003}
#'
#' @seealso [pp_fit-methods], [psd_ar()] for the classic autoregressive
#'   spectrum, [simulate_ipfm()].
#'
#' @examples
#' rr <- simulate_ipfm(duration = 300, jitter = 15, seed = 1)
#' pp <- fit_pointprocess(rr, order = 4)
#' pp
#' plot(pp)
#'
#' # sliding 90 s window to follow a change of state
#' rr2 <- simulate_ipfm(duration = 400, jitter = 15, seed = 2,
#'                      modulation = function(t) ifelse(t > 200, 0.15, 0))
#' plot(fit_pointprocess(rr2, order = 4, window = 90, step = 10))
#' @aliases pp_fit
#' @export
fit_pointprocess <- function(x, order = 8, window = NULL, step = 5, burn_in = order,
                             time = NULL) {
  x <- .as_rri_input(x, time)
  .check_scalar(order, "order", 1, 30)
  if (order != round(order)) stop("`order` must be a whole number.", call. = FALSE)
  order <- as.integer(order)
  if (!is.null(window)) .check_scalar(window, "window", 10)
  .check_scalar(step, "step", 0, lower_open = TRUE)
  .check_scalar(burn_in, "burn_in", order)

  t_s <- .time_s(x)
  w <- x$RRi / 1000
  ok <- is.finite(w) & is.finite(t_s) & w > 0
  if (sum(ok) < 3L * (order + 1L) + 5L)
    stop(sprintf("Too few valid beats (%d) for a model of order %d.", sum(ok), order),
         call. = FALSE)
  # design: row k uses the p previous intervals; rows with a gap in history are dropped
  n <- length(w)
  X <- matrix(NA_real_, n, order)
  for (j in seq_len(order)) X[, j] <- c(rep(NA_real_, j), w[seq_len(n - j)])
  rows <- which(ok & stats::complete.cases(X) & seq_len(n) > burn_in)
  X <- cbind(1, X[rows, , drop = FALSE]); y <- w[rows]; tt <- t_s[rows]

  if (is.null(window)) {
    f <- .fit_ig(X, y)
    mu <- drop(X %*% f$theta); lam <- rep(f$lambda, length(y))
    windows <- NULL; est <- f; keep <- rep(TRUE, length(y))
  } else {
    if (min(tt) + window > max(tt)) stop("`window` is longer than the recording.", call. = FALSE)
    ends <- seq(min(tt) + window, max(tt) + step / 2, by = step)
    mu <- lam <- rep(NA_real_, length(y)); wins <- vector("list", length(ends))
    start <- NULL
    for (i in seq_along(ends)) {
      fit_rows <- which(tt > ends[i] - window & tt <= ends[i])
      if (length(fit_rows) < 3L * ncol(X)) next
      f <- tryCatch(.fit_ig(X[fit_rows, , drop = FALSE], y[fit_rows], start),
                    error = function(e) NULL)
      if (is.null(f)) next
      start <- f$theta
      new <- which(tt > ends[i] - (if (i == 1L) window else step) & tt <= ends[i])
      mu[new] <- drop(X[new, , drop = FALSE] %*% f$theta); lam[new] <- f$lambda
      wins[[i]] <- stats::setNames(as.data.frame(t(c(ends[i], f$theta, f$lambda))),
                                   c("time", paste0("theta", 0:order), "lambda"))
    }
    windows <- do.call(rbind, wins)
    if (is.null(windows)) stop("No window could be fitted; try a longer `window`.", call. = FALSE)
    if (identical(attr(x, "time_unit"), "min")) windows$time <- windows$time / 60
    keep <- is.finite(mu) & mu > 0
    est <- .fit_ig(X, y)   # whole-record parameters for reference
  }

  sd <- sqrt(mu^3 / lam)
  hr_mean <- 60 * (1 / mu + 1 / lam)
  hr_sd <- 60 * sqrt((2 * mu + lam) / (mu * lam^2))
  inst <- data.frame(time = x$time[rows], RRi = y * 1000, mu = mu * 1000, sd = sd * 1000,
                     hr_mean = hr_mean, hr_sd = hr_sd)[keep, , drop = FALSE]
  z <- .pig(y[keep], mu[keep], lam[keep])
  zs <- sort(z); m <- length(zs)
  ks_stat <- max(abs(zs - (seq_len(m) - 0.5) / m))

  coefs <- c(est$theta, est$lambda)
  names(coefs) <- c(paste0("theta", 0:order), "lambda")
  structure(list(coefficients = coefs, std_error = est$se, instant = inst,
                 ks = list(z = z, statistic = ks_stat, bound = 1.36 / sqrt(m)),
                 windows = windows, loglik = est$loglik, nobs = length(y),
                 order = order, window = window, step = step,
                 time_unit = attr(x, "time_unit") %||% "s",
                 convergence = est$convergence),
            class = "pp_fit")
}

#' Maximum likelihood for the inverse Gaussian model with linear mean.
#' Lambda is profiled out; theta is found by BFGS from the least-squares start.
#' @noRd
.fit_ig <- function(X, y, start = NULL) {
  S <- function(th) {
    mu <- drop(X %*% th)
    if (any(!is.finite(mu)) || any(mu <= 0)) return(Inf)
    sum((y - mu)^2 / (mu^2 * y))
  }
  gr <- function(th) {
    mu <- drop(X %*% th)
    drop(crossprod(X, -2 * (y - mu) / mu^3))
  }
  ols <- stats::lm.fit(X, y)$coefficients
  ols[!is.finite(ols)] <- 0
  starts <- list(ols, start, c(mean(y), rep(0, ncol(X) - 1L)))
  best <- NULL
  for (s0 in starts) {
    if (is.null(s0) || !is.finite(S(s0))) next
    o <- stats::optim(s0, S, gr, method = "BFGS", control = list(maxit = 500, reltol = 1e-12))
    if (is.null(best) || o$value < best$value) best <- o
  }
  if (is.null(best)) stop("The model could not be fitted.", call. = FALSE)
  n <- length(y); theta <- best$par
  lambda <- n / best$value
  nll <- function(p) {
    mu <- drop(X %*% p[-length(p)]); l <- p[length(p)]
    if (l <= 0 || any(mu <= 0)) return(1e10)
    -sum(0.5 * log(l) - 0.5 * log(2 * pi * y^3) - l * (y - mu)^2 / (2 * mu^2 * y))
  }
  par <- c(theta, lambda)
  H <- tryCatch(numDeriv::hessian(nll, par), error = function(e) NULL)
  se <- rep(NA_real_, length(par))
  if (!is.null(H)) {
    V <- tryCatch(solve(H), error = function(e) NULL)
    if (!is.null(V)) se <- sqrt(pmax(diag(V), 0))
  }
  names(se) <- c(paste0("theta", seq_along(theta) - 1L), "lambda")
  list(theta = theta, lambda = lambda, se = se, loglik = -nll(par),
       convergence = best$convergence)
}

#' Inverse Gaussian CDF, with the second term on the log scale for stability.
#' @noRd
.pig <- function(q, mu, lambda) {
  a <- sqrt(lambda / q)
  p1 <- stats::pnorm(a * (q / mu - 1))
  p2 <- exp(2 * lambda / mu + stats::pnorm(-a * (q / mu + 1), log.p = TRUE))
  pmin(pmax(p1 + p2, 0), 1)
}

#' @export
print.pp_fit <- function(x, digits = 3, ...) {
  .check_dots(..., .fn = "print")
  i <- x$instant
  cat(sprintf("Inverse Gaussian point-process model (order %d, %s)\n", x$order,
              if (is.null(x$window)) "whole record" else sprintf("%g s windows", x$window)))
  cat(sprintf("  Beats           : %d\n", x$nobs))
  cat(sprintf("  Mean RR         : %.1f ms (instantaneous SD %.1f ms)\n",
              mean(i$mu), mean(i$sd)))
  cat(sprintf("  Mean heart rate : %.1f bpm (instantaneous SD %.2f bpm)\n",
              mean(i$hr_mean), mean(i$hr_sd)))
  cat(sprintf("  KS statistic    : %.3f (95%% bound %.3f) -> %s\n", x$ks$statistic,
              x$ks$bound, if (x$ks$statistic <= x$ks$bound) "good fit" else "lack of fit"))
  invisible(x)
}

#' Methods for point-process fits
#'
#' @param object,x A `pp_fit` object from [fit_pointprocess()].
#' @param which Panels to draw: `"rr"` (observed RR with the instantaneous
#'   mean +/- 1 SD), `"hr"` (instantaneous heart rate mean and SD) and `"ks"`
#'   (Kolmogorov-Smirnov plot of the rescaled times with 95% bounds).
#' @param ... Unused.
#' @returns `coef()` a named vector; `summary()` a data frame of estimates and
#'   standard errors; `logLik()` a `logLik` object; `plot()` a
#'   `ggplot`/patchwork object.
#' @examples
#' pp <- fit_pointprocess(simulate_ipfm(duration = 300, jitter = 15, seed = 1), order = 4)
#' summary(pp)
#' AIC(pp)
#' plot(pp, which = "ks")
#' @name pp_fit-methods
NULL

#' @rdname pp_fit-methods
#' @export
coef.pp_fit <- function(object, ...) object$coefficients

#' @rdname pp_fit-methods
#' @export
summary.pp_fit <- function(object, ...) {
  .check_dots(..., .fn = "summary")
  est <- object$coefficients; se <- object$std_error[names(est)]
  data.frame(term = names(est), estimate = unname(est), std_error = unname(se),
             conf_low = unname(est - 1.96 * se), conf_high = unname(est + 1.96 * se))
}

#' @rdname pp_fit-methods
#' @export
logLik.pp_fit <- function(object, ...) {
  structure(object$loglik, df = length(object$coefficients), nobs = object$nobs,
            class = "logLik")
}

#' @rdname pp_fit-methods
#' @export
nobs.pp_fit <- function(object, ...) object$nobs

#' @rdname pp_fit-methods
#' @export
plot.pp_fit <- function(x, which = c("rr", "hr", "ks"), ...) {
  .check_dots(..., .fn = "plot")
  which <- match.arg(which, several.ok = TRUE)
  col <- cardio_colors(); d <- x$instant
  xlab <- sprintf("Time (%s)", x$time_unit)
  p <- list()
  if ("rr" %in% which)
    p$rr <- ggplot2::ggplot(d, ggplot2::aes(.data$time)) +
      ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$mu - .data$sd, ymax = .data$mu + .data$sd),
                           fill = col[["band"]], alpha = 0.5) +
      ggplot2::geom_point(ggplot2::aes(y = .data$RRi), colour = col[["signal"]], size = 0.6) +
      ggplot2::geom_line(ggplot2::aes(y = .data$mu), colour = col[["fit"]], linewidth = 0.6) +
      ggplot2::labs(title = "Point-process model",
                    subtitle = "Observed RR (dots), predicted mean and +/- 1 SD (band)",
                    x = xlab, y = "RR interval (ms)") +
      .cardio_theme()
  if ("hr" %in% which) {
    dd <- rbind(data.frame(time = d$time, value = d$hr_mean, what = "Mean (bpm)"),
                data.frame(time = d$time, value = d$hr_sd, what = "SD (bpm)"))
    p$hr <- ggplot2::ggplot(dd, ggplot2::aes(.data$time, .data$value)) +
      ggplot2::geom_line(colour = col[["sympathetic"]], linewidth = 0.6) +
      ggplot2::facet_wrap(~what, ncol = 1, scales = "free_y") +
      ggplot2::scale_y_continuous(n.breaks = 4) +
      ggplot2::labs(title = "Instantaneous heart rate", x = xlab, y = NULL) +
      .cardio_theme()
  }
  if ("ks" %in% which) {
    z <- sort(x$ks$z); m <- length(z)
    k <- data.frame(u = (seq_len(m) - 0.5) / m, z = z)
    b <- x$ks$bound
    p$ks <- ggplot2::ggplot(k, ggplot2::aes(.data$u, .data$z)) +
      ggplot2::geom_abline(slope = 1, intercept = c(-b, b), linetype = 2, colour = col[["neutral"]]) +
      ggplot2::geom_abline(slope = 1, intercept = 0, colour = col[["neutral"]]) +
      ggplot2::geom_line(colour = col[["fit"]], linewidth = 0.8) +
      ggplot2::coord_equal(xlim = c(0, 1), ylim = c(0, 1)) +
      ggplot2::labs(title = "Goodness of fit",
                    subtitle = sprintf("KS = %.3f (bound %.3f)", x$ks$statistic, b),
                    x = "Uniform quantiles", y = "Rescaled times") +
      .cardio_theme()
  }
  if (length(p) == 1L) return(.draw(p[[1]]))
  left <- p[intersect(c("rr", "hr"), names(p))]
  if (is.null(p$ks)) return(.draw(.stack_plots(left)))
  lp <- if (length(left) == 2L) patchwork::wrap_plots(left, ncol = 1) else left[[1]]
  .draw(patchwork::wrap_plots(lp, p$ks, widths = c(2, 1)))
}
