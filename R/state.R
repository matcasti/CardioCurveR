#' STATE recovery descriptors
#'
#' Describes how a signal leaves and returns to its resting regime around a
#' challenge (exercise, orthostatic test, ...), following the STATE framework
#' (Systems Theory of cardiac-Autonomic Trajectories and Equilibria). The
#' distance from rest is \eqn{|x(t) - \bar x_{rest}|}. Recovery is the earliest
#' entry after the challenge into the tolerance band \eqn{\delta} that is held
#' for at least `tau` seconds. Recovery not reached within the horizon is
#' right-censored (`returned = FALSE`, `T_rec = NA`).
#'
#' By default \eqn{\delta} is the `q`-quantile of the distance under a Gaussian
#' fit to the resting segment, \eqn{\delta = z_{(1+q)/2}\, s_{rest}}, because a
#' few minutes of rest cannot support an extreme empirical quantile. Fix
#' `delta`, `tau`, `horizon` and `q` before looking at the outcome.
#'
#' @param x An `rri` object, a data frame with time and RR columns, a numeric
#'   vector of values (with `time`), an `RRi_fit` from [estimate_RRi_curve()],
#'   or a `spark_fit`. For a `spark_fit` the
#'   signal is the distance of the reconstructed state from the origin,
#'   \eqn{\sqrt{x_p^2 + x_s^2}}.
#' @param rest_end,challenge_end End of the resting segment and of the
#'   challenge, in seconds. When both are left out for an RR series (or given
#'   an `RRi_fit`), they are taken from the dual-logistic fit as \eqn{\tau}
#'   and \eqn{\tau + \delta}, with a message saying so.
#' @param horizon Length of the recovery window after `challenge_end`, in
#'   seconds. Defaults to the rest of the recording.
#' @param tau Dwell time in seconds that the signal must stay inside the band.
#' @param q Coverage of the tolerance band under the resting Gaussian.
#' @param delta Tolerance, in the units of the signal. Overrides `q`.
#' @param time Sample times in seconds when `x` is a numeric vector.
#' @param ... Not used; a misspelled argument gives a warning.
#'
#' @returns A one-row data frame of class `state_recovery` with `rest_mean`,
#'   `rest_sd`, `delta`, `D_max` (largest distance during the challenge),
#'   `returned`, `T_rec` (seconds after `challenge_end`), `horizon` and
#'   `censored`.
#'
#' @references Castillo-Aguilar, M., Mabe-Castro, D., & Núñez-Espinosa, C. (2026). A
#'   systems theory of cardiac-autonomic trajectories and equilibria. *bioRxiv*
#'   (preprint). \doi{10.64898/2026.11.02.763675}
#'
#' @seealso [estimate_RRi_curve()], [simulate_state()], [state_params()].
#'
#' @examples
#' set.seed(1)
#' t <- seq(0, 600, by = 0.8)
#' rr <- 800 + rnorm(length(t), 0, 20) +
#'   ifelse(t >= 300 & t <= 420, -250, ifelse(t > 420, -250 * exp(-(t - 420) / 10), 0))
#' state_recovery(rr, time = t, rest_end = 300, challenge_end = 420, horizon = 120)
#'
#' # Without the windows, they come from the dual-logistic fit
#' state_recovery(as_rri(sim_RRi, time_unit = "min"))
#'
#' @export
state_recovery <- function(x, ...) UseMethod("state_recovery")

#' @rdname state_recovery
#' @export
state_recovery.default <- function(x, rest_end, challenge_end, horizon = NULL, tau = 5,
                                   q = 0.999, delta = NULL, time, ...) {
  .check_dots(..., .fn = "state_recovery")
  if (missing(time)) stop("`time` is required when `x` is a numeric vector.", call. = FALSE)
  w <- .state_windows(time, x, rest_end, challenge_end)
  .state_recovery(time, x, w[[1]], w[[2]], horizon, tau, q, delta)
}

#' @rdname state_recovery
#' @export
state_recovery.data.frame <- function(x, rest_end, challenge_end, horizon = NULL, tau = 5,
                                      q = 0.999, delta = NULL, ...) {
  .check_dots(..., .fn = "state_recovery")
  x <- .as_rri_input(x)
  ok <- is.finite(x$RRi)
  w <- .state_windows(.time_s(x)[ok], x$RRi[ok], rest_end, challenge_end)
  .state_recovery(.time_s(x)[ok], x$RRi[ok], w[[1]], w[[2]], horizon, tau, q, delta)
}

#' @rdname state_recovery
#' @export
state_recovery.RRi_fit <- function(x, rest_end, challenge_end, horizon = NULL, tau = 5,
                                   q = 0.999, delta = NULL, ...) {
  .check_dots(..., .fn = "state_recovery")
  t <- x$data$time * 60
  w <- .state_windows(t, x$data$RRi, rest_end, challenge_end, fit = x)
  .state_recovery(t, x$data$RRi, w[[1]], w[[2]], horizon, tau, q, delta)
}

#' Fill in rest_end / challenge_end from a dual-logistic fit when both are missing.
#' @noRd
.state_windows <- function(t, rr, rest_end, challenge_end, fit = NULL) {
  m <- c(missing(rest_end), missing(challenge_end))
  if (all(!m)) return(list(rest_end, challenge_end))
  if (any(!m))
    stop("Give both `rest_end` and `challenge_end` (seconds), or neither to take them from a dual-logistic fit.",
         call. = FALSE)
  if (is.null(fit)) fit <- estimate_RRi_curve(t / 60, rr)
  p <- fit$parameters; k <- 60
  w <- c(p[["tau"]], p[["tau"]] + p[["delta"]]) * k
  message(sprintf("Using the dual-logistic fit: rest_end = %.0f s (tau), challenge_end = %.0f s (tau + delta).",
                  w[1], w[2]))
  list(w[1], w[2])
}

#' @rdname state_recovery
#' @export
state_recovery.spark_fit <- function(x, rest_end, challenge_end, horizon = NULL, tau = 5,
                                     q = 0.999, delta = NULL, ...) {
  .check_dots(..., .fn = "state_recovery")
  if (missing(rest_end) || missing(challenge_end))
    stop("For a SPARK fit, give `rest_end` and `challenge_end` in seconds (the end of the rest and of the challenge).",
         call. = FALSE)
  s <- spark_states(x)
  .state_recovery(s$time, sqrt(s$x_p^2 + s$x_s^2), rest_end, challenge_end, horizon, tau, q, delta)
}

#' Core of state_recovery (manuscript definition, Section 7.1).
#' @noRd
.state_recovery <- function(t, x, rest_end, challenge_end, horizon, tau, q, delta) {
  .check_numeric(t, "time"); .check_numeric(x, "x")
  if (length(t) != length(x)) stop("`time` and `x` must have the same length.", call. = FALSE)
  if (is.unsorted(t, strictly = TRUE)) stop("`time` must be strictly increasing.", call. = FALSE)
  .check_scalar(rest_end, "rest_end"); .check_scalar(challenge_end, "challenge_end")
  if (rest_end >= challenge_end) stop("`rest_end` must be before `challenge_end`.", call. = FALSE)
  horizon <- horizon %||% (max(t) - challenge_end)
  .check_scalar(horizon, "horizon", lower = 0, lower_open = TRUE)
  .check_scalar(tau, "tau", lower = 0, lower_open = TRUE)
  .check_scalar(q, "q", lower = 0, upper = 1, lower_open = TRUE, upper_open = TRUE)

  rest <- t < rest_end
  if (sum(rest) < 2L) stop("Fewer than two samples before `rest_end`.", call. = FALSE)
  m <- mean(x[rest]); s <- stats::sd(x[rest])
  if (is.null(delta)) delta <- stats::qnorm(1 - (1 - q) / 2) * s
  d <- abs(x - m)
  chal <- t >= rest_end & t <= challenge_end
  end <- min(challenge_end + horizon, max(t))
  post <- t > challenge_end & t <= end
  tp <- t[post]; inside <- d[post] <= delta

  # Earliest entry into the band that is held for at least tau (runs of `inside`).
  T_rec <- NA_real_
  if (length(tp)) {
    r <- rle(inside); last <- cumsum(r$lengths); first <- last - r$lengths + 1L
    leave <- c(tp[-1], end)[last]          # first sample outside, or the horizon
    ok <- which(r$values & leave - tp[first] >= tau)
    if (length(ok)) T_rec <- tp[first[ok[1]]] - challenge_end
  }
  out <- data.frame(rest_mean = m, rest_sd = s, delta = delta,
                    D_max = if (any(chal)) max(d[chal]) else NA_real_,
                    returned = !is.na(T_rec), T_rec = T_rec, horizon = end - challenge_end,
                    censored = is.na(T_rec))
  structure(out, class = c("state_recovery", "data.frame"),
            trace = data.frame(time = t, value = x, distance = d),
            window = c(rest_end = rest_end, challenge_end = challenge_end, tau = tau))
}

#' @rdname state_recovery
#' @export
plot.state_recovery <- function(x, ...) {
  .check_dots(..., .fn = "plot")
  tr <- attr(x, "trace"); w <- attr(x, "window"); col <- cardio_colors()
  p <- ggplot2::ggplot(tr, ggplot2::aes(.data$time, .data$distance)) +
    ggplot2::annotate("rect", xmin = w[["rest_end"]], xmax = w[["challenge_end"]],
                      ymin = -Inf, ymax = Inf, fill = col[["band"]], alpha = 0.25) +
    ggplot2::geom_line(colour = col[["signal"]], linewidth = 0.4) +
    ggplot2::geom_hline(yintercept = x$delta, colour = col[["fit"]], linetype = 2) +
    ggplot2::labs(title = "Distance from rest", x = "Time (s)", y = "Distance from resting mean",
                  subtitle = paste0(if (x$returned) sprintf("Recovered %.1f s after the challenge", x$T_rec)
                                    else "No sustained return within the horizon (censored)",
                                    ". Shaded: challenge; dashed: recovery threshold")) +
    .cardio_theme()
  if (x$returned) p <- p + ggplot2::geom_vline(xintercept = w[["challenge_end"]] + x$T_rec,
                                               colour = col[["vagal"]])
  .draw(p)
}

#' STATE model parameters
#'
#' Default parameters of the STATE latent model. The resting coordinate \eqn{S}
#' follows a cubic drift \eqn{-k_S S (S-a)(S-b)} with roots at rest (0), a saddle
#' (`a`) and a stress state (`b`) in the bistable System B, or its linearisation
#' \eqn{-\lambda S}, \eqn{\lambda = k_S a b}, in the monostable System A. The
#' second coordinate relaxes as \eqn{dP = -k_P (P + \gamma S)\,dt}. A pulse
#' (`u_S`, `u_P`) acts between `P_start` and `P_end`.
#'
#' @param ... Values that replace the defaults, by name.
#' @returns A named list of class `state_params`.
#' @seealso [simulate_state()], [state_recovery()].
#'
#' @examples
#' state_params(sigma = 0.15)
#'
#' # All the defaults
#' str(state_params())
#'
#' # Exact quantities (recovery rate, critical forcing, mean escape time)
#' state_exact(state_params(a = 0.5))
#' @export
state_params <- function(...) {
  p <- list(scale = 300, dt = 0.02, t_max = 100, P_start = 25, P_end = 45,
            u_S = 0.50, u_P = -0.20, k_S = 0.38, a = 0.6, b = 1.2,
            k_P = 0.48, gamma = 0.50, sigma = 0.10, tau = 5, win = 25)
  new <- list(...)
  bad <- setdiff(names(new), names(p))
  if (length(bad)) stop("Unknown STATE parameter(s): ", paste(bad, collapse = ", "), call. = FALSE)
  p[names(new)] <- new
  if (!(p$a > 0 && p$b > p$a)) stop("STATE requires 0 < a < b.", call. = FALSE)
  structure(p, class = "state_params")
}

#' @export
print.state_params <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("<state_params>\n")
  v <- unlist(unclass(x))
  print(v, digits = 4)
  invisible(x)
}

#' Exact results of the STATE model
#'
#' `state_landscape()` evaluates the drift, its slope and the potential of the
#' resting coordinate on a grid. `state_exact()` returns the closed-form and
#' quadrature results: the resting rate, the critical constant forcing that
#' removes the resting basin, the mean first-passage time from rest to the
#' saddle, the stationary covariance of System A (Lyapunov equation) and the
#' a-priori tolerance \eqn{\delta} (the `q`-quantile of the stationary distance
#' of System A, in reporting units).
#'
#' @param p A [state_params()] list.
#' @param S Grid of the resting coordinate.
#' @param sigma Process noise.
#' @param q Coverage of the tolerance.
#' @returns `state_landscape()`: a data frame of class `state_landscape` with
#'   `S`, `drift`, `slope` and `potential`, which has a `plot()` method.
#'   `state_exact()`: a list.
#' @seealso [state_params()], [simulate_state()].
#'
#' @examples
#' p <- state_params()
#' head(state_landscape(p))
#' plot(state_landscape(p))
#' state_exact(p)
#' @export
state_landscape <- function(p = state_params(), S = seq(-0.5, 1.6, length.out = 401)) {
  out <- data.frame(S = S, drift = .state_drift(S, p), slope = .state_slope(S, p),
                    potential = .state_pot(S, p))
  class(out) <- c("state_landscape", "data.frame")
  out
}

#' @rdname state_landscape
#' @export
state_exact <- function(p = state_params(), sigma = p$sigma, q = 0.999) {
  .check_scalar(sigma, "sigma", lower = 0, lower_open = TRUE)
  Sx <- ((p$a + p$b) - sqrt(p$a^2 - p$a * p$b + p$b^2)) / 3   # inflection between rest and saddle
  list(lambda_rest = p$k_S * p$a * p$b,
       critical_forcing = -.state_drift(Sx, p),
       mfpt = .state_mfpt(p, sigma),
       stationary_cov = .state_cov_A(p, sigma),
       delta = .state_delta(p, sigma, q))
}

#' @noRd
.state_drift <- function(S, p) -p$k_S * S * (S - p$a) * (S - p$b)
#' @noRd
.state_slope <- function(S, p) -p$k_S * (3 * S^2 - 2 * (p$a + p$b) * S + p$a * p$b)
#' @noRd
.state_pot <- function(S, p) p$k_S * (S^4 / 4 - (p$a + p$b) * S^3 / 3 + p$a * p$b * S^2 / 2)

#' Mean first-passage time from `from` to `to` (reflecting at `lo`), exact quadrature.
#' @noRd
.state_mfpt <- function(p, sigma, from = 0, to = p$a, lo = -1, n = 400001L) {
  S <- seq(lo, to, length.out = n); h <- S[2] - S[1]; U <- .state_pot(S, p); c2 <- 2 / sigma^2
  inner <- cumsum(exp(-c2 * U)) * h; i0 <- which.min(abs(S - from))
  c2 * sum((exp(c2 * U) * inner)[i0:n]) * h
}

#' @noRd
.state_jacobian_A <- function(p) {
  matrix(c(-p$k_S * p$a * p$b, 0, -p$k_P * p$gamma, -p$k_P), 2, byrow = TRUE)
}

#' Stationary covariance: F S + S F' + sigma^2 I = 0.
#' @noRd
.state_cov_A <- function(p, sigma, Fm = .state_jacobian_A(p)) {
  M <- kronecker(diag(2), Fm) + kronecker(Fm, diag(2))
  matrix(solve(M, -as.vector(sigma^2 * diag(2))), 2, 2)
}

#' q-quantile of the stationary distance of System A (polar-form quadrature), times scale.
#' @noRd
.state_delta <- function(p, sigma, q = 0.999) {
  Sg <- .state_cov_A(p, sigma); Si <- solve(Sg)
  th <- seq(0, 2 * pi, length.out = 4001)[-4001]
  g <- Si[1, 1] * cos(th)^2 + 2 * Si[1, 2] * cos(th) * sin(th) + Si[2, 2] * sin(th)^2
  tail_p <- function(r) mean(exp(-r^2 * g / 2) / g) / sqrt(det(Sg))
  stats::uniroot(function(r) tail_p(r) - (1 - q), c(1e-6, 10), tol = 1e-12)$root * p$scale
}

#' Simulate the STATE model
#'
#' Euler-Maruyama simulation of System A (monostable, linear) and System B
#' (bistable, cubic) under the same pulse and the same noise level. Vectorised
#' over replicates.
#'
#' @param n Number of replicates.
#' @param p A [state_params()] list.
#' @param sigma Process noise.
#' @param u_scale Multiplier of the pulse.
#' @param systems Which systems to simulate.
#' @param seed Optional random seed.
#'
#' @returns An object of class `state_sim`: `time`, and for each system a list
#'   with the matrices `S`, `P` and `distance` (time x replicate; distance in
#'   reporting units), plus `params` and `sigma`. `summary()` gives the
#'   per-replicate descriptors of the manuscript; `plot()` draws the median and
#'   the 10-90% band of the distance.
#'
#' @seealso [state_recovery()], [state_params()], [state_landscape()].
#'
#' @examples
#' sim <- simulate_state(n = 20, seed = 1)
#' summary(sim)
#' plot(sim)
#'
#' # More noise in the latent state
#' summary(simulate_state(n = 20, sigma = 0.25, seed = 1))
#'
#' # A stronger challenge: a larger forcing of the stress state
#' p <- state_params(u_S = 0.8)
#' summary(simulate_state(n = 20, p = p, seed = 1))
#' @aliases state_sim
#' @export
simulate_state <- function(n = 1L, p = state_params(), sigma = p$sigma, u_scale = 1,
                           systems = c("A", "B"), seed = NULL) {
  .check_scalar(n, "n", lower = 1)
  systems <- match.arg(systems, several.ok = TRUE)
  if (!is.null(seed)) set.seed(seed)
  t <- seq(0, p$t_max, by = p$dt); N <- length(t); sq <- sqrt(p$dt); n <- as.integer(n)
  on <- t >= p$P_start & t <= p$P_end
  uS <- u_scale * p$u_S * on; uP <- u_scale * p$u_P * on
  lam <- p$k_S * p$a * p$b
  dS <- list(A = function(S) -lam * S, B = function(S) .state_drift(S, p))

  out <- lapply(systems, function(s) {
    Sm <- Pm <- matrix(0, N, n); Sm[1, ] <- 0.02; Pm[1, ] <- -0.02
    for (i in seq_len(N - 1L)) {
      S <- Sm[i, ]; P <- Pm[i, ]
      Sm[i + 1L, ] <- S + (dS[[s]](S) + uS[i]) * p$dt + sigma * sq * stats::rnorm(n)
      Pm[i + 1L, ] <- P + (-p$k_P * (P + p$gamma * S) + uP[i]) * p$dt + sigma * sq * stats::rnorm(n)
    }
    list(S = Sm, P = Pm, distance = sqrt(Sm^2 + Pm^2) * p$scale)
  })
  names(out) <- systems
  structure(list(time = t, systems = out, params = p, sigma = sigma), class = "state_sim")
}

#' @export
print.state_sim <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat(sprintf("<state_sim> %d replicate(s), %.0f s, systems: %s\n",
              ncol(x$systems[[1]]$S), max(x$time), paste(names(x$systems), collapse = ", ")))
  invisible(x)
}

#' @param object,x A `state_sim` object.
#' @param delta Tolerance in reporting units; defaults to [state_exact()]`$delta`.
#' @param ... Unused.
#' @rdname simulate_state
#' @export
summary.state_sim <- function(object, delta = NULL, ...) {
  .check_dots(..., .fn = "summary")
  p <- object$params; t <- object$time
  delta <- delta %||% .state_delta(p, object$sigma)
  res <- lapply(names(object$systems), function(s) {
    m <- .state_metrics(object$systems[[s]], t, p, delta)
    cbind(system = s, replicate = seq_len(nrow(m)), m)
  })
  out <- do.call(rbind, res)
  attr(out, "delta") <- delta
  out
}

#' Per-replicate descriptors (manuscript definitions).
#' @noRd
.state_metrics <- function(sys, t, p, delta) {
  dist <- sys$distance
  base <- t < p$P_start; pert <- t >= p$P_start & t <= p$P_end; post <- t > p$P_end
  tp <- t[post]; H <- p$t_max - p$P_end
  sm <- .smooth_cols(dist, p$win)
  inside <- sm[post, , drop = FALSE] <= delta; n_tau <- round(p$tau / p$dt)
  trec <- apply(inside, 2, function(v) {
    r <- rle(v); e <- cumsum(r$lengths); ok <- which(r$values & r$lengths >= n_tau)
    if (length(ok)) tp[e[ok[1]] - r$lengths[ok[1]] + 1L] - p$P_end else NA_real_
  })
  Db <- dist[base, , drop = FALSE]; nb <- nrow(Db)
  data.frame(
    bl_sd = sqrt((colSums(Db^2) - nb * colMeans(Db)^2) / (nb - 1)),
    bl_ac1 = vapply(seq_len(ncol(Db)), function(j) stats::cor(Db[-1, j], Db[-nb, j]), 0),
    D_max = apply(dist[pert, , drop = FALSE], 2, max),
    returned = !is.na(trec),
    T_rec = ifelse(is.na(trec), H, trec),
    transitioned = sys$S[nrow(sys$S), ] > p$a
  )
}

#' Centred moving average down the columns, keeping the edges.
#' @noRd
.smooth_cols <- function(M, win) {
  sm <- matrix(as.numeric(stats::filter(M, rep(1 / win, win), sides = 2)), nrow(M), ncol(M))
  i <- is.na(sm); sm[i] <- M[i]; sm
}

#' @rdname simulate_state
#' @export
plot.state_sim <- function(x, ...) {
  .check_dots(..., .fn = "plot")
  p <- x$params; col <- cardio_colors()
  df <- do.call(rbind, lapply(names(x$systems), function(s) {
    d <- x$systems[[s]]$distance
    q <- apply(d, 1, stats::quantile, probs = c(0.1, 0.5, 0.9))
    data.frame(time = x$time, lo = q[1, ], mid = q[2, ], hi = q[3, ],
               system = paste("System", s))
  }))
  g <- ggplot2::ggplot(df, ggplot2::aes(.data$time, .data$mid, colour = .data$system,
                                        fill = .data$system)) +
    ggplot2::annotate("rect", xmin = p$P_start, xmax = p$P_end, ymin = -Inf, ymax = Inf,
                      fill = "grey85", alpha = 0.5) +
    ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$lo, ymax = .data$hi), alpha = 0.2, colour = NA) +
    ggplot2::geom_line(linewidth = 0.6) +
    ggplot2::scale_colour_manual(values = unname(col[c("vagal", "sympathetic")])) +
    ggplot2::scale_fill_manual(values = unname(col[c("vagal", "sympathetic")])) +
    ggplot2::labs(title = "Distance from rest (median and 10-90% band)", x = "Time (s)",
                  y = "Distance (a.u.)", colour = NULL, fill = NULL) +
    .cardio_theme()
  .draw(g)
}
