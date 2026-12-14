#' SPARK prior specification
#'
#' Prior hyperparameters of the SPARK model (see [fit_spark()]). Log-normal
#' priors are built from central intervals: the bounds given here contain
#' `ci_coverage` of the prior mass.
#'
#' @param tau_p_bounds Central interval (s) of the time constant of the fast,
#'   vagal-like drive.
#' @param tau_s_bounds Central interval (s) of the time constant of the slow,
#'   sympathetic-like drive.
#' @param ci_coverage Prior mass inside the bounds above.
#' @param topo_target_ratio Mode of the ratio `kp / ks` implied by the Beta prior
#'   on the separation \eqn{U = (k_p - k_s)/(k_p + k_s)}.
#' @param topo_prior_weight Concentration of that Beta prior.
#' @param jitter_bounds_ms Central interval (ms) of the RR timing jitter.
#' @param lf_lower_hz,lf_upper_hz,hf_upper_hz Spectral band limits (Hz).
#' @param crossover_hz Frequency where the vagal-like and sympathetic-like
#'   spectral weights cross.
#' @param sns_leakage_at_boundary Sympathetic-like weight at `lf_upper_hz`.
#' @param lower_lf_vagal_fraction Floor of the vagal-like weight at low
#'   frequencies: the vagal-like weight is floor + (1 - floor) L(f) and the
#'   sympathetic-like weight (1 - floor)(1 - L(f)), with L the logistic
#'   transition at `crossover_hz`.
#' @param cwt_fs Resampling rate (Hz) of the wavelet transform.
#' @param x A `spark_priors` object (for `print()`).
#' @param ... Unused.
#'
#' @returns A `spark_priors` object: the validated settings plus derived
#'   constants (log-normal means and SDs, Beta shape terms, spectral slope).
#'
#' @seealso [fit_spark()], [spark_control()].
#' @examples
#' spark_priors()
#' spark_priors(tau_p_bounds = c(2, 8))
#' @export
spark_priors <- function(tau_p_bounds = c(3, 6), tau_s_bounds = c(100, 300),
                         ci_coverage = 0.95, topo_target_ratio = 20,
                         topo_prior_weight = 10, jitter_bounds_ms = c(0.5, 20),
                         lf_lower_hz = 0.04, lf_upper_hz = 0.15, hf_upper_hz = 0.40,
                         crossover_hz = 0.10, sns_leakage_at_boundary = 0.05,
                         lower_lf_vagal_fraction = 0.25, cwt_fs = 4) {
  .check_interval(tau_p_bounds, "tau_p_bounds")
  .check_interval(tau_s_bounds, "tau_s_bounds")
  .check_interval(jitter_bounds_ms, "jitter_bounds_ms")
  .check_scalar(ci_coverage, "ci_coverage", 0, 1, TRUE, TRUE)
  .check_scalar(topo_target_ratio, "topo_target_ratio", 1, lower_open = TRUE)
  .check_scalar(topo_prior_weight, "topo_prior_weight", 0, lower_open = TRUE)
  .check_scalar(sns_leakage_at_boundary, "sns_leakage_at_boundary", 0, 0.5, TRUE, TRUE)
  .check_scalar(lower_lf_vagal_fraction, "lower_lf_vagal_fraction", 0, 1, FALSE, TRUE)
  .check_scalar(cwt_fs, "cwt_fs", 0, lower_open = TRUE)
  if (!(lf_lower_hz > 0 && lf_lower_hz < crossover_hz && crossover_hz < lf_upper_hz &&
        lf_upper_hz < hf_upper_hz))
    stop("Spectral bands must satisfy 0 < lf_lower_hz < crossover_hz < lf_upper_hz < hf_upper_hz.",
         call. = FALSE)

  z <- stats::qnorm((ci_coverage + 1) / 2)
  lognormal <- function(b) c(mu = mean(log(b)), sigma = diff(log(b)) / (2 * z))
  lp <- lognormal(tau_p_bounds); ls <- lognormal(tau_s_bounds)
  lj <- lognormal(jitter_bounds_ms / 1000)
  U_mode <- (topo_target_ratio - 1) / (topo_target_ratio + 1)

  structure(list(
    tau_p_bounds = tau_p_bounds, tau_s_bounds = tau_s_bounds, ci_coverage = ci_coverage,
    topo_target_ratio = topo_target_ratio, topo_prior_weight = topo_prior_weight,
    jitter_bounds_ms = jitter_bounds_ms,
    lf_lower_hz = lf_lower_hz, lf_upper_hz = lf_upper_hz, hf_upper_hz = hf_upper_hz,
    crossover_hz = crossover_hz, sns_leakage_at_boundary = sns_leakage_at_boundary,
    lower_lf_vagal_fraction = lower_lf_vagal_fraction, cwt_fs = cwt_fs,
    ks_mode = 1 / exp(ls[["mu"]]), kp_mode = 1 / exp(lp[["mu"]]),
    log_tau_p_mu = lp[["mu"]], sigma_log_tau_p = lp[["sigma"]],
    log_tau_s_mu = ls[["mu"]], sigma_log_tau_s = ls[["sigma"]],
    log_jit_mu = lj[["mu"]], sigma_log_jit = lj[["sigma"]],
    alpha_minus_1 = U_mode * topo_prior_weight,
    beta_minus_1 = (1 - U_mode) * topo_prior_weight,
    spectral_slope = -log(sns_leakage_at_boundary / (1 - sns_leakage_at_boundary)) /
      (lf_upper_hz - crossover_hz)
  ), class = "spark_priors")
}

#' @rdname spark_priors
#' @export
print.spark_priors <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("SPARK priors\n")
  cat(sprintf("  tau_p (vagal-like)       : %g-%g s (log-normal, %g%% central)\n",
              x$tau_p_bounds[1], x$tau_p_bounds[2], 100 * x$ci_coverage))
  cat(sprintf("  tau_s (sympathetic-like) : %g-%g s\n", x$tau_s_bounds[1], x$tau_s_bounds[2]))
  cat(sprintf("  RR jitter                : %g-%g ms\n", x$jitter_bounds_ms[1], x$jitter_bounds_ms[2]))
  cat(sprintf("  Separation kp/ks         : mode %g (Beta weight %g)\n",
              x$topo_target_ratio, x$topo_prior_weight))
  cat(sprintf("  Spectral partition       : %g-%g-%g Hz, crossover %g Hz\n",
              x$lf_lower_hz, x$lf_upper_hz, x$hf_upper_hz, x$crossover_hz))
  if (!is.null(x$energy_ratio))
    cat(sprintf("  V_p/V_s (from the data)  : %.5f\n", x$energy_ratio))
  invisible(x)
}

#' SPARK filter and optimizer settings
#'
#' @param jump_threshold Relative RR jump at which the artifact gate starts to
#'   inflate the jitter variance.
#' @param jump_power Steepness of the gate: the multiplier is
#'   \eqn{1 + (J/\text{jump\_threshold})^{\text{jump\_power}}}.
#' @param lik_gate_max Beats with a multiplier at or above this value are left
#'   out of \eqn{\sigma^2} and of the likelihood.
#' @param lR_start Start value of \eqn{\lambda_R} (default start).
#' @param kp_gap_floor Floor of `kp - ks` in the default start.
#' @param maxit BFGS iteration cap.
#' @param diag_gate_max Beats with a multiplier at or above this value are
#'   left out of the diagnostics.
#' @param pacf_lag_max Largest PACF lag in the diagnostics.
#' @param x A `spark_control` object (for `print()`).
#' @param ... Unused.
#'
#' @returns A `spark_control` object.
#' @seealso [fit_spark()], [spark_priors()].
#'
#' @examples
#' spark_control(jump_threshold = 0.2)
#'
#' # Fewer iterations for a quick look, passed to fit_spark()
#' ctl <- spark_control(maxit = 200)
#' fit <- fit_spark(simulate_spark(120, seed = 1), control = ctl)
#' fit
#' @export
spark_control <- function(jump_threshold = 0.25, jump_power = 10, lik_gate_max = 100,
                          lR_start = 0.001, kp_gap_floor = 0.05, maxit = 1000,
                          diag_gate_max = 1.5, pacf_lag_max = 40) {
  .check_scalar(jump_threshold, "jump_threshold", 0, lower_open = TRUE)
  .check_scalar(jump_power, "jump_power", 0, lower_open = TRUE)
  .check_scalar(lik_gate_max, "lik_gate_max", 1)
  .check_scalar(lR_start, "lR_start", 0, lower_open = TRUE)
  .check_scalar(kp_gap_floor, "kp_gap_floor", 0, lower_open = TRUE)
  .check_scalar(maxit, "maxit", 1)
  .check_scalar(diag_gate_max, "diag_gate_max", 1)
  .check_scalar(pacf_lag_max, "pacf_lag_max", 1)
  structure(list(
    jump_threshold = jump_threshold, jump_power = jump_power, lik_gate_max = lik_gate_max,
    lR_start = lR_start, kp_gap_floor = kp_gap_floor, maxit = maxit,
    diag_gate_max = diag_gate_max, pacf_lag_max = as.integer(pacf_lag_max)
  ), class = "spark_control")
}

#' @rdname spark_control
#' @export
print.spark_control <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("SPARK control\n")
  for (nm in names(x)) cat(sprintf("  %-15s: %s\n", nm, format(x[[nm]])))
  invisible(x)
}

#' Fit the SPARK phase-domain model of autonomic dynamics
#'
#' SPARK reconstructs two latent drives of heart rate from the RR series: a
#' fast, vagal-like drive \eqn{x_p} and a slow, sympathetic-like drive
#' \eqn{x_s}, both Ornstein-Uhlenbeck processes, observed through an integral
#' pulse frequency modulation (IPFM) model of the sinoatrial node. The drives
#' are model-conditional reconstructions from RR intervals alone, not
#' measurements of nerve activity.
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals
#'   (ms or s; see [as_rri()]). Clean the series first; remaining artifacts are
#'   down-weighted by the artifact gate (see [spark_control()]).
#' @param priors A [spark_priors()] object.
#' @param control A [spark_control()] object.
#' @param engine `"cpp"` (default) evaluates the likelihood with the compiled
#'   filter; `"r"` uses the R reference filter (slower, same result).
#' @param verbose Print progress.
#'
#' @returns An object of class `spark_fit` with the fitted series (`time`, `dy`
#'   in s), the parameters (`params`), the filtered states, the implied RR,
#'   the innovations and the settings. Methods: `print()`, `summary()` (table
#'   with delta-method standard errors), `coef()`, `plot()`, and
#'   [spark_states()], [spark_diagnostics()].
#'
#' @details
#' **Model.** The instantaneous rate of the pacemaker is
#' \eqn{\nu(t) = \nu_0 - x_p(t) + x_s(t)}, with
#' \eqn{dx_i = -k_i x_i\,dt + \sqrt{2 k_i V_i \sigma^2}\, dW_i} and
#' \eqn{V_s = 1}. A beat fires when the integrated rate reaches 1, so each RR
#' interval observes the integral of the drives. The phase observation
#' \eqn{H = (0, 0, -1, 1)} enters a Kalman filter with exact OU transition and
#' covariance blocks, and threshold jitter with variance
#' \eqn{\lambda_R \sigma^2\, \Delta t}.
#'
#' **Estimation.** Two Kalman recursions share one gain, so \eqn{\nu_0} is
#' profiled exactly by generalized least squares and \eqn{\sigma^2} by its
#' concentrated maximum likelihood estimate. The ratio
#' \eqn{\lambda_P = V_p / V_s} is fixed beforehand from the logistic partition
#' of the wavelet energy of heart rate. The remaining parameters
#' \eqn{(k_s, k_p, \lambda_R)} are found by maximum a posteriori with BFGS in
#' prior-whitened coordinates from three starts (default, noise-free, noisy),
#' keeping the lowest objective. Priors: log-normal on \eqn{\tau_p = 1/k_p},
#' \eqn{\tau_s = 1/k_s} and the RR timing jitter, and Beta on the separation
#' \eqn{U = (k_p - k_s)/(k_p + k_s)}. Large relative RR jumps inflate the
#' jitter variance (artifact gate).
#'
#' **Wavelet.** The spectral anchor uses the package's own Morlet transform
#' ([cwt_rri()], Torrence & Compo, 1998) instead of the `biwavelet` package of
#' the original engine; scales and the cone of influence follow the same
#' definitions, so \eqn{\lambda_P} can differ only slightly.
#'
#' Report the drives as *vagal-like* and *sympathetic-like* reconstructed
#' states, not as vagal or sympathetic activity or tone.
#'
#' @references
#' Castillo-Aguilar, M., Beelders, N., & Núñez-Espinosa, C. (2026). SPARK:
#' physiology-informed inference of latent cardiac autonomic dynamics from RR
#' intervals. *bioRxiv* (preprint). \doi{10.64898/2026.11.06.764976}
#'
#' Torrence, C., & Compo, G. P. (1998). A practical guide to wavelet analysis.
#' *Bulletin of the American Meteorological Society*, 79(1), 61-78.
#' \doi{10.1175/1520-0477(1998)079<0061:APGTWA>2.0.CO;2}
#'
#' @seealso [simulate_spark()], [state_recovery()].
#' @examples
#' \donttest{
#' sim <- simulate_spark(300, seed = 1)
#' fit <- fit_spark(sim)
#' fit
#' summary(fit)
#' plot(fit)
#' }
#' @aliases spark_fit
#' @export
fit_spark <- function(x, priors = spark_priors(), control = spark_control(),
                      engine = c("cpp", "r"), verbose = FALSE) {
  if (!inherits(priors, "spark_priors")) stop("`priors` must come from spark_priors().", call. = FALSE)
  if (!inherits(control, "spark_control")) stop("`control` must come from spark_control().", call. = FALSE)
  engine <- match.arg(engine)
  rri <- .as_rri_input(x)
  ok <- is.finite(rri$RRi)
  dy <- rri$RRi[ok] / 1000
  time <- .time_s(rri)[ok]
  if (length(dy) < 50L) stop("SPARK needs at least 50 valid beats.", call. = FALSE)

  priors <- .spark_spectral_ratio(dy, priors)
  if (verbose) cat(sprintf("Wavelet-derived V_p/V_s ratio: %.5f\n", priors$energy_ratio))

  ll <- .spark_ll_fun(dy, priors$energy_ratio, control, engine)
  objective <- function(ks, kp, lR) .spark_neg_log_post(c(ks = ks, kp = kp, lR = lR), dy, priors, ll)
  best <- .spark_optimize(objective, priors, control)
  if (is.null(best)) stop("SPARK optimization failed from every start.", call. = FALSE)
  if (verbose) cat(sprintf("Objective %.3f (start '%s'; runs %s)\n", best$value, best$chosen,
                           paste(sprintf("%.3f", best$runs), collapse = ", ")))

  par <- best$par
  res <- .spark_filter_r(dy, par[["kp"]], par[["ks"]], priors$energy_ratio, par[["lR"]], control)
  structure(list(
    dy = dy, time = time, priors = priors, control = control,
    params = list(
      ks = par[["ks"]], kp = par[["kp"]], lR = par[["lR"]], lp = priors$energy_ratio,
      nu0 = res$nu0, sig2 = res$sig2,
      sig_p = sqrt(2 * par[["kp"]] * priors$energy_ratio * res$sig2),
      sig_s = sqrt(2 * par[["ks"]] * res$sig2),
      rr_jitter_ms = 1000 * sqrt(res$sig2 * par[["lR"]] * stats::median(dy)) / res$nu0
    ),
    LL_star = res$LL_star, objective = best$value,
    states = res$states, implied_rr = res$implied_rr,
    innovations = res$std_innov, innovations_diagnostic = res$innovations_diagnostic,
    time_residuals = res$time_residuals, gate_multiplier = res$gate_multiplier,
    optim = list(convergence = best$opt$convergence, runs = best$runs, chosen = best$chosen)
  ), class = "spark_fit")
}

# Spectral anchor ---------------------------------------------------------------

#' V_p / V_s from the logistic partition of the global wavelet power of HR.
#' @noRd
.spark_spectral_ratio <- function(dy, priors) {
  time_cum <- cumsum(dy)
  fs <- priors$cwt_fs
  grid <- seq(min(time_cum), max(time_cum), by = 1 / fs)
  hr <- stats::splinefun(time_cum, 1 / dy, method = "monoH.FC")(grid)
  w <- .morlet_cwt(hr - mean(hr), dt = 1 / fs)
  gp <- .global_cwt_power(w)
  f <- gp$freq; pw <- gp$power

  L <- 1 / (1 + exp(-priors$spectral_slope * (f - priors$crossover_hz)))
  floor_v <- priors$lower_lf_vagal_fraction
  w_vagal <- floor_v + (1 - floor_v) * L
  w_symp <- (1 - floor_v) * (1 - L)
  i <- which(f >= priors$lf_lower_hz & f <= priors$hf_upper_hz & is.finite(pw))
  priors$energy_ratio <- .trapz(f[i], (w_vagal * pw)[i]) / .trapz(f[i], (w_symp * pw)[i])
  priors$nu0_init <- mean(1 / dy)
  priors
}

# Filter ------------------------------------------------------------------------

#' Exact OU integrals over one interval (Taylor branch for k dt < 1e-3).
#' @noRd
.spark_ou_block <- function(k, dt, V) {
  x <- k * dt
  s2 <- 2 * k * V
  if (x < 1e-3) {
    list(phi_int = dt - (k * dt^2) / 2 + (k^2 * dt^3) / 6,
         q11 = s2 * (dt - k * dt^2 + (2 * k^2 * dt^3) / 3),
         q13 = s2 * ((dt^2) / 2 - (k * dt^3) / 2 + (7 * k^2 * dt^4) / 24),
         q33 = s2 * ((dt^3) / 3 - (k * dt^4) / 4 + (7 * k^2 * dt^5) / 60))
  } else {
    e1 <- exp(-x); e2 <- exp(-2 * x)
    list(phi_int = (1 - e1) / k,
         q11 = s2 * (1 - e2) / (2 * k),
         q13 = s2 * (1 - 2 * e1 + e2) / (2 * k^2),
         q33 = s2 * (2 * x - 3 + 4 * e1 - e2) / (2 * k^3))
  }
}

#' Artifact gate multiplier from relative RR jumps.
#' @noRd
.spark_gate <- function(dy, control) {
  N <- length(dy)
  safe <- pmax(dy[-N], 1e-6)
  J <- pmax(c(0, abs(diff(dy)) / safe), c(abs(diff(dy)) / safe, 0), na.rm = TRUE)
  g <- pmin(1 + (J / control$jump_threshold)^control$jump_power, 1e10)
  g[!is.finite(g)] <- 1e10
  g
}

#' Causal dual-filter GLS (R reference implementation).
#' @noRd
.spark_filter_r <- function(dy, kp, ks, lp, lR, control) {
  N <- length(dy)
  gate <- .spark_gate(dy, control)
  X0 <- numeric(4); Xv <- numeric(4)
  P <- diag(c(lp, 1, 0, 0))
  H <- c(0, 0, -1, 1)
  S <- S_plain <- v0 <- vv <- numeric(N)
  X0_store <- Xv_store <- matrix(0, N, 4)
  P_diag <- matrix(0, N, 4); P34 <- numeric(N)
  Phi <- matrix(0, 4, 4); Q <- matrix(0, 4, 4)

  for (k in seq_len(N)) {
    dt <- dy[k]
    dyn_lR <- min(lR * gate[k], 1e12)
    bs <- .spark_ou_block(ks, dt, 1)
    bp <- .spark_ou_block(kp, dt, lp)
    Phi[1, 1] <- exp(-kp * dt); Phi[3, 1] <- .spark_ou_block(kp, dt, 1)$phi_int
    Phi[2, 2] <- exp(-ks * dt); Phi[4, 2] <- bs$phi_int
    Q[1, 1] <- bp$q11; Q[1, 3] <- Q[3, 1] <- bp$q13; Q[3, 3] <- bp$q33
    Q[2, 2] <- bs$q11; Q[2, 4] <- Q[4, 2] <- bs$q13; Q[4, 4] <- bs$q33

    X0p <- as.numeric(Phi %*% X0); Xvp <- as.numeric(Phi %*% Xv)
    Pp <- Phi %*% P %*% t(Phi) + Q
    PH <- as.numeric(Pp %*% H)
    HPH <- sum(H * PH)
    S[k] <- max(HPH + dyn_lR * dt, 1e-12)
    S_plain[k] <- max(HPH + lR * dt, 1e-12)
    K <- PH / S[k]
    v0[k] <- 1 - sum(H * X0p)
    vv[k] <- dt - sum(H * Xvp)
    X0 <- X0p + K * v0[k]; Xv <- Xvp + K * vv[k]
    IKH <- diag(4) - outer(K, H)
    P <- IKH %*% Pp %*% t(IKH) + outer(K, K) * (dyn_lR * dt)
    P <- (P + t(P)) / 2

    X0_store[k, ] <- X0; Xv_store[k, ] <- Xv
    P_diag[k, ] <- diag(P); P34[k] <- P[3, 4]
    X0[3:4] <- 0; Xv[3:4] <- 0                   # IPFM reset at the beat boundary
    P[3:4, ] <- 0; P[, 3:4] <- 0
  }

  den <- sum(vv^2 / S)
  nu0 <- if (is.finite(den) && den > 1e-12) sum(v0 * vv / S) / den else 0
  if (!is.finite(nu0) || nu0 <= 0)
    return(list(LL_star = -Inf, nu0 = NA_real_, sig2 = NA_real_))

  v <- v0 - nu0 * vv
  ok <- gate < control$lik_gate_max
  if (sum(ok) < 2L) ok <- rep(TRUE, N)
  n_eff <- sum(ok)
  sig2 <- max(sum(v[ok]^2 / S[ok]) / n_eff, 1e-12)
  LL <- -0.5 * sum(log(S[ok])) - (n_eff / 2) * log(sig2)

  st <- X0_store - nu0 * Xv_store
  inv_den <- 1 / den
  states <- cbind(
    X_p = st[, 1], X_s = st[, 2], Phase_p = st[, 3], Phase_s = st[, 4],
    X_p_var = (P_diag[, 1] + Xv_store[, 1]^2 * inv_den) * sig2,
    X_s_var = (P_diag[, 2] + Xv_store[, 2]^2 * inv_den) * sig2,
    rr_var  = (P_diag[, 3] + P_diag[, 4] - 2 * P34) * sig2 / nu0^2
  )
  implied <- (1 + st[, 3] - st[, 4]) / nu0
  list(LL_star = LL, nu0 = nu0, sig2 = sig2, states = states,
       std_innov = v / sqrt(S * sig2), innovations_diagnostic = v / sqrt(S_plain * sig2),
       implied_rr = implied, time_residuals = dy - implied, gate_multiplier = gate)
}

#' Likelihood evaluator (C++ or R): returns list(LL_star, nu0, sig2).
#' @noRd
.spark_ll_fun <- function(dy, lp, control, engine) {
  if (engine == "cpp") {
    function(kp, ks, lR) spark_gls_cpp(dy, kp, ks, lp, lR, control$jump_threshold,
                                       control$jump_power, control$lik_gate_max, FALSE)
  } else {
    function(kp, ks, lR) .spark_filter_r(dy, kp, ks, lp, lR, control)
  }
}

# MAP objective -----------------------------------------------------------------

#' Negative log-posterior at physical parameters (1e12 when not finite).
#' @noRd
.spark_neg_log_post <- function(par, dy, priors, ll) {
  ks <- par[["ks"]]; kp <- par[["kp"]]; lR <- par[["lR"]]
  res <- ll(kp, ks, lR)
  lpri <- .spark_log_prior(par, res, dy, priors)
  val <- -(res$LL_star + sum(unlist(lpri)))
  if (!is.finite(val)) 1e12 else val
}

#' Log-prior terms (up to constants).
#' @noRd
.spark_log_prior <- function(par, res, dy, priors) {
  ks <- par[["ks"]]; kp <- par[["kp"]]; lR <- par[["lR"]]
  U <- (kp - ks) / (kp + ks)
  s_rr <- sqrt(res$sig2 * lR * stats::median(dy)) / res$nu0
  list(
    tau_s = -0.5 * ((log(1 / ks) - priors$log_tau_s_mu) / priors$sigma_log_tau_s)^2,
    tau_p = -0.5 * ((log(1 / kp) - priors$log_tau_p_mu) / priors$sigma_log_tau_p)^2,
    topology = priors$alpha_minus_1 * log(U) + priors$beta_minus_1 * log(2 * ks / (kp + ks)),
    lR = -0.5 * ((log(s_rr) - priors$log_jit_mu) / priors$sigma_log_jit)^2
  )
}

#' theta = (log ks, log(kp - ks), log lR) <-> physical parameters.
#' @noRd
.spark_theta_to_par <- function(theta) {
  ks <- exp(theta[1])
  c(ks = ks, kp = ks + exp(theta[2]), lR = exp(theta[3]))
}
.spark_par_to_theta <- function(par) {
  c(log(par[["ks"]]), log(par[["kp"]] - par[["ks"]]), log(par[["lR"]]))
}

#' Prior-whitened coordinates for the optimizer (kp > ks by construction).
#' @noRd
.spark_whitened_map <- function(priors) {
  mu_p <- priors$log_tau_p_mu; sd_p <- priors$sigma_log_tau_p
  mu_s <- priors$log_tau_s_mu; sd_s <- priors$sigma_log_tau_s
  d0 <- mu_s - mu_p; sd_d <- sqrt(sd_p^2 + sd_s^2) / d0
  if (!is.finite(d0) || d0 <= 0 || !is.finite(sd_d)) { d0 <- 1; sd_d <- 1 }
  list(
    to = function(z) {
      ltp <- mu_p + sd_p * z[1]
      d <- exp(log(d0) + sd_d * z[2])
      c(ks = exp(-(ltp + d)), kp = exp(-ltp), lR = exp(z[3]))
    },
    from = function(par) {
      c((-log(par[["kp"]]) - mu_p) / sd_p,
        (log(log(par[["kp"]] / par[["ks"]])) - log(d0)) / sd_d,
        log(par[["lR"]]))
    })
}

#' Three starts: prior centres, noise-free and noisy ends.
#' @noRd
.spark_starts <- function(priors, control) {
  list(default = c(ks = priors$ks_mode,
                   kp = priors$ks_mode + max(priors$kp_mode - priors$ks_mode, control$kp_gap_floor),
                   lR = control$lR_start),
       noise_free = c(ks = 1 / 160, kp = 1 / 12, lR = 1e-6),
       noisy = c(ks = 1 / 150, kp = 1 / 25, lR = 0.3))
}

#' BFGS from each start in whitened coordinates; keep the lowest (earliest within 0.01).
#' @noRd
.spark_optimize <- function(objective, priors, control) {
  W <- .spark_whitened_map(priors)
  fz <- function(z) { p <- W$to(z); objective(p[["ks"]], p[["kp"]], p[["lR"]]) }
  fits <- lapply(.spark_starts(priors, control), function(s)
    tryCatch(stats::optim(W$from(s), fz, method = "BFGS", control = list(maxit = control$maxit)),
             error = function(e) NULL))
  values <- vapply(fits, function(o)
    if (is.null(o) || !is.finite(o$value) || o$value >= 1e11) Inf else o$value, numeric(1))
  if (!any(is.finite(values))) return(NULL)
  chosen <- which(values <= min(values) + 0.01)[1]
  list(par = W$to(fits[[chosen]]$par), value = values[[chosen]], opt = fits[[chosen]],
       runs = values, chosen = names(fits)[chosen])
}

# Methods -----------------------------------------------------------------------

#' Methods for SPARK fits
#'
#' @param x,object A `spark_fit` object from [fit_spark()].
#' @param which For `plot()`: any of `"fit"` (observed and filtered RR with 95%
#'   band), `"drives"` (reconstructed drives with 95% bands) and `"phase"`
#'   (trajectory over the stationary energy landscape).
#' @param ... Unused.
#'
#' @returns `print()` returns `x` invisibly; `summary()` returns a
#'   `summary.spark_fit` data frame with estimates, delta-method standard
#'   errors (from the numerical Hessian of the MAP objective), 95% intervals and
#'   how each parameter was obtained; `coef()` returns the named parameters;
#'   `plot()` returns a `ggplot`/`patchwork` object (drawn when printed).
#'
#' @examples
#' \donttest{
#' sp <- simulate_spark(600, seed = 1)
#' fit <- fit_spark(sp)
#' fit
#' summary(fit)
#' plot(fit, which = c("fit", "drives"))
#' }
#' @name spark_fit-methods
NULL

#' @rdname spark_fit-methods
#' @export
print.spark_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  p <- x$params
  cat(sprintf("<spark_fit> %d beats, %.1f s\n", length(x$dy), sum(x$dy)))
  cat(sprintf("  tau_p (vagal-like)       : %.2f s\n", 1 / p$kp))
  cat(sprintf("  tau_s (sympathetic-like) : %.1f s\n", 1 / p$ks))
  cat(sprintf("  nu0                      : %.3f Hz (%.1f bpm)\n", p$nu0, 60 * p$nu0))
  cat(sprintf("  V_p/V_s                  : %.3f\n", p$lp))
  cat(sprintf("  RR jitter                : %.2f ms\n", p$rr_jitter_ms))
  cat(sprintf("  log-likelihood (profiled): %.2f; start '%s'\n", x$LL_star, x$optim$chosen))
  invisible(x)
}

#' @rdname spark_fit-methods
#' @export
coef.spark_fit <- function(object, ...) {
  p <- object$params
  c(ks = p$ks, kp = p$kp, tau_s = 1 / p$ks, tau_p = 1 / p$kp, lR = p$lR, lp = p$lp,
    nu0 = p$nu0, sig2 = p$sig2, sig_p = p$sig_p, sig_s = p$sig_s,
    rr_jitter_ms = p$rr_jitter_ms)
}

#' @rdname spark_fit-methods
#' @export
summary.spark_fit <- function(object, ...) {
  .check_dots(..., .fn = "summary")
  p <- object$params
  ll <- .spark_ll_fun(object$dy, p$lp, object$control, "cpp")
  obj <- function(th) .spark_neg_log_post(.spark_theta_to_par(th), object$dy, object$priors, ll)
  th <- .spark_par_to_theta(c(ks = p$ks, kp = p$kp, lR = p$lR))
  H <- numDeriv::hessian(obj, th)
  Hi <- .ginv(H)
  J <- matrix(c(p$ks, p$ks, 0, 0, p$kp - p$ks, 0, 0, 0, p$lR), 3, 3)   # d(ks, kp, lR)/d theta
  V <- J %*% Hi %*% t(J)
  se <- sqrt(pmax(diag(V), 0))

  tab <- data.frame(
    parameter = c("nu0", "sig2", "kappa_s", "kappa_p", "tau_s", "tau_p", "sigma_s",
                  "sigma_p", "lambda_P", "lambda_R", "jitter_rr_ms"),
    estimate = c(p$nu0, p$sig2, p$ks, p$kp, 1 / p$ks, 1 / p$kp, p$sig_s, p$sig_p, p$lp,
                 p$lR, p$rr_jitter_ms),
    se = c(NA, NA, se[1], se[2], se[1] / p$ks^2, se[2] / p$kp^2, NA, NA, NA, se[3], NA),
    status = c("profiled (GLS)", "profiled (GLS)", "MAP", "MAP", "derived", "derived",
               "profiled", "derived (spectral)", "fixed (wavelet)", "MAP", "derived"),
    meaning = c("Intrinsic pacemaker rate (Hz)", "System variance multiplier",
                "Clearance rate of the sympathetic-like drive (1/s)",
                "Clearance rate of the vagal-like drive (1/s)",
                "Time constant of the sympathetic-like drive (s)",
                "Time constant of the vagal-like drive (s)",
                "Noise amplitude of the sympathetic-like drive",
                "Noise amplitude of the vagal-like drive",
                "Stationary variance ratio V_p/V_s",
                "Threshold jitter relative to system variance",
                "RR timing jitter at the median RR (ms)")
  )
  tab$lower <- tab$estimate - 1.96 * tab$se
  tab$upper <- tab$estimate + 1.96 * tab$se
  class(tab) <- c("summary.spark_fit", "data.frame")
  attr(tab, "LL_star") <- object$LL_star
  tab
}

#' @export
print.summary.spark_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("SPARK fit (reconstructed vagal-like and sympathetic-like drives)\n\n")
  y <- as.data.frame(unclass(x))[, c("parameter", "estimate", "se", "lower", "upper", "status")]
  print(.round_df(y, 5), row.names = FALSE)
  cat(sprintf("\nProfiled log-likelihood: %.2f\n", attr(x, "LL_star")))
  cat("Profiled and fixed parameters are solved exactly and carry no standard error.\n")
  invisible(x)
}

#' Reconstructed states of a SPARK fit
#'
#' @param fit A `spark_fit` object.
#' @param level Confidence level of the bands.
#'
#' @returns A data frame with one row per beat: `time` (s), `rr` and
#'   `rr_filtered` (ms) with `rr_lower`/`rr_upper`, the vagal-like drive `x_p`
#'   and the sympathetic-like drive `x_s` (Hz) with their bands, the
#'   standardized innovation and the artifact gate multiplier.
#'
#' @seealso [fit_spark()], [spark_diagnostics()].
#'
#' @examples
#' fit <- fit_spark(simulate_spark(300, seed = 1))
#' head(spark_states(fit))
#'
#' # Narrower 80% bands
#' st <- spark_states(fit, level = 0.8)
#' names(st)
#' @export
spark_states <- function(fit, level = 0.95) {
  if (!inherits(fit, "spark_fit")) stop("`fit` must be a spark_fit object.", call. = FALSE)
  z <- stats::qnorm(1 - (1 - level) / 2)
  st <- fit$states
  rr_se <- sqrt(pmax(st[, "rr_var"], 0))
  xp_se <- sqrt(pmax(st[, "X_p_var"], 0)); xs_se <- sqrt(pmax(st[, "X_s_var"], 0))
  data.frame(
    time = fit$time, rr = 1000 * fit$dy, rr_filtered = 1000 * fit$implied_rr,
    rr_lower = 1000 * (fit$implied_rr - z * rr_se), rr_upper = 1000 * (fit$implied_rr + z * rr_se),
    x_p = st[, "X_p"], x_p_lower = st[, "X_p"] - z * xp_se, x_p_upper = st[, "X_p"] + z * xp_se,
    x_s = st[, "X_s"], x_s_lower = st[, "X_s"] - z * xs_se, x_s_upper = st[, "X_s"] + z * xs_se,
    innovation = fit$innovations_diagnostic, gate = fit$gate_multiplier
  )
}

#' @rdname spark_fit-methods
#' @export
plot.spark_fit <- function(x, which = c("fit", "drives", "phase"), ...) {
  .check_dots(..., .fn = "plot")
  which <- match.arg(which, several.ok = TRUE)
  col <- cardio_colors()
  s <- spark_states(x)
  p <- x$params

  panels <- list(
    fit = if ("fit" %in% which) {
      ggplot2::ggplot(s, ggplot2::aes(.data$time)) +
        ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$rr_lower, ymax = .data$rr_upper),
                             fill = col[["band"]], alpha = 0.5) +
        ggplot2::geom_line(ggplot2::aes(y = .data$rr), colour = col[["signal"]], linewidth = 0.3) +
        ggplot2::geom_line(ggplot2::aes(y = .data$rr_filtered), colour = col[["fit"]], linewidth = 0.5) +
        ggplot2::labs(title = "Observed and filtered RR (95% band)", x = "Time (s)",
                      y = "RR (ms)") +
        .cardio_theme()
    },
    drives = if ("drives" %in% which) {
      long <- rbind(
        data.frame(time = s$time, value = s$x_p, lo = s$x_p_lower, hi = s$x_p_upper,
                   drive = "Vagal-like drive (x_p)"),
        data.frame(time = s$time, value = s$x_s, lo = s$x_s_lower, hi = s$x_s_upper,
                   drive = "Sympathetic-like drive (x_s)"))
      ggplot2::ggplot(long, ggplot2::aes(.data$time, .data$value, colour = .data$drive,
                                         fill = .data$drive)) +
        ggplot2::geom_hline(yintercept = 0, linetype = "dashed", colour = "grey60") +
        ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$lo, ymax = .data$hi), alpha = 0.15,
                             colour = NA) +
        ggplot2::geom_line(linewidth = 0.5) +
        ggplot2::scale_colour_manual(values = unname(col[c("sympathetic", "vagal")])) +
        ggplot2::scale_fill_manual(values = unname(col[c("sympathetic", "vagal")])) +
        ggplot2::labs(title = "Reconstructed drives (95% bands)", x = "Time (s)",
                      y = "Drive (Hz)", colour = NULL, fill = NULL) +
        .cardio_theme()
    },
    phase = if ("phase" %in% which) {
      vp <- p$sig_p^2 / (2 * p$kp); vs <- p$sig_s^2 / (2 * p$ks)
      rp <- range(s$x_p); rs <- range(s$x_s)
      mp <- max(diff(rp) * 0.2, 1e-3); ms <- max(diff(rs) * 0.2, 1e-3)
      grid <- expand.grid(x_p = seq(rp[1] - mp, rp[2] + mp, length.out = 120),
                          x_s = seq(rs[1] - ms, rs[2] + ms, length.out = 120))
      grid$energy <- 0.5 * (grid$x_p^2 / vp + grid$x_s^2 / vs)
      grid$energy <- pmin(grid$energy, stats::quantile(grid$energy, 0.95))
      ggplot2::ggplot() +
        ggplot2::geom_raster(data = grid, ggplot2::aes(.data$x_p, .data$x_s, fill = .data$energy)) +
        ggplot2::geom_path(data = s, ggplot2::aes(.data$x_p, .data$x_s, colour = .data$time),
                           linewidth = 0.3) +
        ggplot2::scale_fill_viridis_c(option = "mako", name = "Energy") +
        ggplot2::scale_colour_viridis_c(option = "plasma", guide = "none") +
        ggplot2::labs(title = "State space and energy",
                      x = "Vagal-like drive (Hz)", y = "Sympathetic-like drive (Hz)") +
        .cardio_theme()
    }
  )
  panels <- panels[!vapply(panels, is.null, logical(1))]
  # The state space is a 2-D picture: give it its own column beside the time series.
  if ("phase" %in% names(panels) && length(panels) > 1L) {
    left <- .stack_plots(panels[setdiff(names(panels), "phase")])
    return(.draw(patchwork::wrap_plots(left, panels$phase, widths = c(1.6, 1))))
  }
  .draw(.stack_plots(panels))
}

#' Diagnostics of a SPARK fit
#'
#' Checks the standardized innovations of the filter: if the model is
#' adequate they are independent standard normal. Beats with an artifact gate
#' multiplier at or above `diag_gate_max` (see [spark_control()]) are left out.
#'
#' @param fit A `spark_fit` object.
#' @param x A `spark_diagnostics` object (for `plot()`).
#' @param ... Unused.
#'
#' @returns A `spark_diagnostics` list with the innovations `z`, the
#'   time-rescaled values `U = pnorm(z)`, the Kolmogorov-Smirnov test of `U`
#'   against Uniform(0, 1), the PACF with its 95% band and the number of lags
#'   outside it. `plot()` draws a Q-Q plot, the KS plot, the PACF and a
#'   histogram.
#'
#' @seealso [fit_spark()], [spark_states()].
#'
#' @examples
#' \donttest{
#' fit <- fit_spark(simulate_spark(300, seed = 1))
#' d <- spark_diagnostics(fit)
#' d
#' plot(d)
#' }
#' @export
spark_diagnostics <- function(fit) {
  if (!inherits(fit, "spark_fit")) stop("`fit` must be a spark_fit object.", call. = FALSE)
  ctl <- fit$control
  z_all <- fit$innovations_diagnostic
  keep <- which(is.finite(z_all) & fit$gate_multiplier < ctl$diag_gate_max)
  z <- z_all[keep]
  N <- length(z)
  if (N < 10L) stop("Fewer than 10 valid innovations for diagnostics.", call. = FALSE)
  U <- stats::pnorm(z)
  lag_max <- min(ctl$pacf_lag_max, max(1L, N - 5L))
  pacf <- as.numeric(stats::pacf(z, lag.max = lag_max, plot = FALSE)$acf)
  band <- stats::qnorm(0.975) / sqrt(N)
  structure(list(z = z, U = U, keep = keep, N = N, N_total = length(z_all),
                 ks = suppressWarnings(stats::ks.test(U, "punif")), ks_bound = 1.36 / sqrt(N),
                 pacf = pacf, pacf_band = band, pacf_violations = sum(abs(pacf) > band)),
            class = "spark_diagnostics")
}

#' @rdname spark_diagnostics
#' @export
print.spark_diagnostics <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat(sprintf("SPARK innovation diagnostics (%d of %d beats)\n", x$N, x$N_total))
  cat(sprintf("  KS vs Uniform: D = %.3f, p = %.3g (95%% bound %.3f)\n",
              as.numeric(x$ks$statistic), x$ks$p.value, x$ks_bound))
  cat(sprintf("  PACF lags outside the 95%% band: %d of %d\n", x$pacf_violations, length(x$pacf)))
  invisible(x)
}

#' @rdname spark_diagnostics
#' @export
plot.spark_diagnostics <- function(x, ...) {
  .check_dots(..., .fn = "plot")
  col <- cardio_colors()
  dz <- data.frame(z = x$z)
  cdf <- data.frame(U = sort(x$U), F = stats::ecdf(x$U)(sort(x$U)))
  pa <- data.frame(lag = seq_along(x$pacf), pacf = x$pacf)
  panels <- list(
    ggplot2::ggplot(dz, ggplot2::aes(sample = .data$z)) +
      ggplot2::stat_qq(colour = col[["fit"]], size = 0.8) +
      ggplot2::stat_qq_line(linetype = "dashed") +
      ggplot2::labs(title = "Q-Q plot of innovations", x = "Normal quantiles", y = "Innovations") +
      .cardio_theme(),
    ggplot2::ggplot(cdf, ggplot2::aes(.data$U, .data$F)) +
      ggplot2::geom_step(colour = col[["fit"]]) +
      ggplot2::geom_abline(slope = 1, intercept = c(0, -x$ks_bound, x$ks_bound),
                           colour = c("black", "grey60", "grey60")) +
      ggplot2::coord_cartesian(xlim = c(0, 1), ylim = c(0, 1)) +
      ggplot2::labs(title = "Time-rescaling KS plot", x = "Uniform quantiles", y = "Empirical CDF") +
      .cardio_theme(),
    ggplot2::ggplot(pa, ggplot2::aes(.data$lag, .data$pacf)) +
      ggplot2::geom_segment(ggplot2::aes(xend = .data$lag, yend = 0)) +
      ggplot2::geom_hline(yintercept = c(-1, 1) * x$pacf_band, colour = "grey60") +
      ggplot2::labs(title = "PACF of innovations", x = "Lag (beats)",
                    y = "PACF") +
      .cardio_theme(),
    ggplot2::ggplot(dz, ggplot2::aes(.data$z)) +
      ggplot2::geom_histogram(ggplot2::aes(y = ggplot2::after_stat(density)), bins = 30,
                              fill = col[["band"]], colour = "white") +
      ggplot2::stat_function(fun = stats::dnorm, linetype = "dashed") +
      ggplot2::labs(title = "Distribution of innovations", x = "Innovation", y = "Density") +
      .cardio_theme()
  )
  .draw(.stack_plots(panels, ncol = 2))
}

#' Simulate RR intervals from the SPARK generative model
#'
#' Simulates two Ornstein-Uhlenbeck drives exactly on a fine grid, integrates
#' the pacemaker rate \eqn{\nu_0 - x_p + x_s} (floored at `nu_min`) with
#' threshold jitter, and fires a beat each time the accumulated phase reaches 1
#' (IPFM). Optional deterministic profiles `m_p(t)` and `m_s(t)` add
#' perturbations such as exercise or tilt.
#'
#' @param duration_s Duration (s).
#' @param nu0 Intrinsic rate (Hz).
#' @param kp,ks Clearance rates of the vagal-like and sympathetic-like drives (1/s).
#' @param sig2 System variance; the stationary variances are `lp * sig2` and `sig2`.
#' @param lp Stationary variance ratio \eqn{V_p / V_s}.
#' @param lR Threshold jitter relative to `sig2`.
#' @param m_p,m_s Optional functions of time (s) added to each drive.
#' @param h Grid step (s).
#' @param seed Optional random seed.
#' @param nu_min Floor of the rate (Hz).
#'
#' @returns An [rri] object with `time` (s, beat times), `RRi` (ms) and the
#'   true drives at each beat (`x_p`, `x_s`, Hz). The true parameters are in
#'   `attr(, "truth")`.
#'
#' @seealso [fit_spark()], [simulate_protocol()].
#'
#' @examples
#' sim <- simulate_spark(120, seed = 42)
#' sim
#'
#' # A faster vagal-like time constant and more noise
#' sim2 <- simulate_spark(120, kp = 1 / 2, sig2 = 0.002, seed = 1)
#' summary(sim2$RRi)
#'
#' # The two latent states behind the RR series
#' library(ggplot2)
#' ggplot(sim, aes(time)) +
#'   geom_line(aes(y = x_p, colour = "vagal-like")) +
#'   geom_line(aes(y = x_s, colour = "sympathetic-like")) +
#'   labs(x = "Time (s)", y = "State", colour = NULL) + theme_cardio()
#' @export
simulate_spark <- function(duration_s, nu0 = 1.2, kp = 1 / 4, ks = 1 / 150, sig2 = 9e-4,
                           lp = 2.5, lR = 0.02, m_p = NULL, m_s = NULL, h = 0.01,
                           seed = NULL, nu_min = 0.3) {
  .check_scalar(duration_s, "duration_s", 0, lower_open = TRUE)
  if (!is.null(seed)) set.seed(seed)
  n <- ceiling(duration_s / h)
  time <- (0:n) * h
  ou <- function(k, v) {
    a <- exp(-k * h)
    eps <- stats::rnorm(n + 1, 0, sqrt(v * (1 - a^2)))
    as.numeric(stats::filter(eps, a, method = "recursive", init = stats::rnorm(1, 0, sqrt(v))))
  }
  x_p <- ou(kp, lp * sig2) + if (is.null(m_p)) 0 else m_p(time)
  x_s <- ou(ks, sig2) + if (is.null(m_s)) 0 else m_s(time)
  rate <- pmax(nu0 - x_p + x_s, nu_min)
  inc <- rate * h + sqrt(sig2 * lR * h) * stats::rnorm(n + 1)
  phase <- cumsum(inc)

  beats <- numeric(); idx <- 1L; last <- 0
  look <- ceiling(6 / h)
  repeat {
    end <- min(idx + look, n + 1L)
    if (idx >= end) break
    win <- (idx + 1L):end
    first <- which(phase[win] - last >= 1)[1]
    if (is.na(first)) break
    i <- win[first]
    frac <- min(max((1 - (phase[i - 1L] - last)) / inc[i], 0), 1)
    beats <- c(beats, time[i - 1L] + frac * h)
    last <- phase[i - 1L] + frac * inc[i]
    idx <- i
  }
  at <- function(v) stats::approx(time, v, xout = beats, rule = 2)$y
  out <- data.frame(time = beats, RRi = 1000 * diff(c(0, beats)), x_p = at(x_p), x_s = at(x_s))[-1, ]
  rownames(out) <- NULL
  out <- .new_rri(out, "s")
  attr(out, "truth") <- list(nu0 = nu0, kp = kp, ks = ks, sig2 = sig2, lp = lp, lR = lR)
  out
}

#' Moore-Penrose pseudo-inverse via SVD.
#' @noRd
.ginv <- function(X, tol = sqrt(.Machine$double.eps)) {
  s <- svd(X)
  pos <- s$d > max(tol * s$d[1L], 0)
  if (!any(pos)) return(array(0, dim(X)[2:1]))
  s$v[, pos, drop = FALSE] %*% ((1 / s$d[pos]) * t(s$u[, pos, drop = FALSE]))
}
