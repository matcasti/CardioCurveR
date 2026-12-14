#' Estimate the dual-logistic RRi curve (Castillo-Aguilar et al., 2025)
#'
#' Fits the dual-logistic model of RR interval dynamics during rest, exercise
#' and recovery (Castillo-Aguilar et al., 2025) with a robust loss, analytical
#' gradients and optional multi-start optimization.
#'
#' The model is
#'
#' \deqn{
#' RRi(t) = \alpha + \frac{\beta}{1 + e^{\lambda (t - \tau)}} - \frac{c \cdot \beta}{1 + e^{\phi (t - \tau - \delta)}}
#' }
#'
#' \describe{
#'   \item{\eqn{\alpha}}{Baseline RRi (ms) before the drop.}
#'   \item{\eqn{\beta}}{Amplitude of the drop (ms, negative).}
#'   \item{\eqn{\lambda}}{Steepness of the drop (1/time, negative).}
#'   \item{\eqn{\tau}}{Time at the centre of the drop.}
#'   \item{\eqn{c}}{Proportion of the drop that is recovered.}
#'   \item{\eqn{\phi}}{Steepness of the recovery (1/time, negative).}
#'   \item{\eqn{\delta}}{Delay from the drop to the centre of the recovery.}
#' }
#'
#' @param time A numeric vector of time points (minutes with the default
#'   bounds), or an [rri] object / data frame (then `RRi` is left empty and
#'   time is converted to minutes).
#' @param RRi A numeric vector of RR intervals (ms).
#' @param start_params Named vector of starting values.
#' @param lower_lim,upper_lim Named vectors of box constraints (used by
#'   `"L-BFGS-B"` only).
#' @param method Optimizer passed to [stats::optim()]; `"L-BFGS-B"` (default)
#'   respects the bounds.
#' @param loss `"huber"` (default, robust to remaining artifacts) or `"l2"`
#'   (least squares).
#' @param huber_delta Threshold (ms) between quadratic and linear Huber loss.
#' @param n_starts Number of starting points (default 10). Besides
#'   `start_params`, `n_starts - 1` starts are spread over the bounds with a
#'   deterministic Halton sequence, and the fit with the lowest loss is kept.
#'   The two logistic phases overlap, so the loss has local minima and a single
#'   start can stop in one (set `n_starts = 1` for the behaviour of version 1.0).
#'
#' @returns An object of class `RRi_fit`, a list with:
#'   \describe{
#'     \item{data}{Data frame with `time`, `RRi`, `fitted` and `residual`.}
#'     \item{method}{Optimizer used.}
#'     \item{parameters}{Estimated parameters.}
#'     \item{objective_value}{Final value of the loss.}
#'     \item{convergence}{Convergence code of [stats::optim()] (0 = success).}
#'     \item{vcov}{Sandwich (M-estimator) covariance of the parameters.}
#'     \item{settings}{Starting values, bounds, loss and `huber_delta`, reused
#'       by [boot_RRi_parameters()].}
#'     \item{diagnostics}{Character vector of problems found after the fit
#'       (empty when none); see Details.}
#'   }
#'   Methods: `print()`, `summary()`, `plot()`, `coef()`, `vcov()`,
#'   `confint()`, `fitted()`, `residuals()`, `predict()` and `nobs()`; see
#'   also [dual_logistic_features()].
#'
#' @details
#' **Checks after the fit.** The model expects a rest period, a drop and a
#' recovery. When fewer than 5% of the beats fall before \eqn{\tau}, or after
#' \eqn{\tau + \delta}, the recording probably lacks the rest or the recovery,
#' and the function warns. It also warns when a parameter ends at one of its
#' bounds, which usually means that the bound, or the recording, does not fit
#' the protocol. The same messages are kept in `$diagnostics` and shown by
#' `print()`.
#'
#' The gradient of the loss is computed analytically, so the optimizer does
#' not rely on finite differences. The covariance is the exact asymptotic
#' covariance of an M-estimator,
#' \eqn{A^{-1} B A^{-1}} with \eqn{A = J^T \mathrm{diag}(\psi'(r)) J} and
#' \eqn{B = J^T \mathrm{diag}(\psi(r)^2) J}, where \eqn{J} is the Jacobian of
#' the model and \eqn{\psi} the derivative of the loss. For least squares it is
#' the heteroscedasticity-consistent (HC0) covariance. Standard errors ignore
#' autocorrelation of the residuals, so they are optimistic for beat-to-beat
#' data; prefer [boot_RRi_parameters()] for inference, and treat parameters at
#' a bound with caution.
#'
#' The default starting values and bounds suit a rest-exercise-recovery test
#' with time in minutes; adjust them for other protocols.
#'
#' @references
#' Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
#' (2025). Enhancing cardiovascular monitoring: a non-linear model for
#' characterizing RR interval fluctuations in exercise and recovery.
#' *Scientific Reports*, 15, 8628. \doi{10.1038/s41598-025-93654-6}
#'
#' Huber, P. J. (1964). Robust estimation of a location parameter. *The Annals
#' of Mathematical Statistics*, 35(1), 73-101. \doi{10.1214/aoms/1177703732}
#'
#' @seealso [boot_RRi_parameters()], [state_recovery()], [compare_fits()], and [fit_cohort()] for many recordings.
#'
#' @examples
#' true_params <- c(alpha = 800, beta = -300, c = 0.80,
#'                  lambda = -3, phi = -1, tau = 6, delta = 3)
#' time_vec <- seq(0, 20, by = 0.01)
#' set.seed(1234)
#' RRi_simulated <- dual_logistic(time_vec, true_params) +
#'   rnorm(length(time_vec), sd = 30)
#'
#' fit <- estimate_RRi_curve(time = time_vec, RRi = RRi_simulated)
#' fit
#' summary(fit)
#' confint(fit)
#' dual_logistic_features(fit)
#' plot(fit)
#'
#' @importFrom stats complete.cases optim
#' @aliases RRi_fit
#' @export
estimate_RRi_curve <- function(time, RRi,
                               start_params = c(alpha = 800, beta = -380, c = 0.85,
                                                lambda = -3, phi = -2,
                                                tau = 6, delta = 3),
                               lower_lim = c(alpha = 300, beta = -750, c = 0.1,
                                             lambda = -10, phi = -10,
                                             tau = min(time), delta = min(time)),
                               upper_lim = c(alpha = 2000, beta = -10, c = 2.0,
                                             lambda = -0.1, phi = -0.1,
                                             tau = max(time), delta = max(time)),
                               method = "L-BFGS-B",
                               loss = c("huber", "l2"),
                               huber_delta = 50,
                               n_starts = 10L) {
  time_unit <- NULL
  if (missing(RRi) && (is.data.frame(time) || (is.numeric(time) && !is.matrix(time)))) {
    time_unit <- "min"
    rri <- .as_rri_input(time)
    RRi <- rri$RRi
    time <- .time_s(rri) / 60
  }
  if (!is.numeric(time) || !is.numeric(RRi))
    stop("Both 'time' and 'RRi' must be numeric vectors.")
  if (length(time) != length(RRi))
    stop("'time' and 'RRi' must be the same length.")
  loss <- match.arg(loss)
  .check_scalar(huber_delta, "huber_delta", 0, lower_open = TRUE)
  .check_scalar(n_starts, "n_starts", 1)

  ind <- stats::complete.cases(time, RRi)
  time <- time[ind]
  RRi <- RRi[ind]
  if (length(RRi) < 7L)
    stop("At least 7 complete observations are needed to fit the 7 model parameters.",
         call. = FALSE)
  start_params <- .dl_order(start_params, "start_params")
  lower_lim <- .dl_order(lower_lim, "lower_lim")
  upper_lim <- .dl_order(upper_lim, "upper_lim")

  objective <- function(p) sum(.dl_rho(RRi - .dl_eval(time, p), loss, huber_delta))
  gradient <- function(p) {
    r <- RRi - .dl_eval(time, p)
    -colSums(.dl_psi(r, loss, huber_delta) * .dl_jacobian(time, p))
  }
  bounded <- identical(method, "L-BFGS-B")
  run <- function(p0) {
    if (bounded) p0 <- pmin(pmax(p0, lower_lim), upper_lim)
    stats::optim(par = p0, fn = objective, gr = gradient,
                 lower = if (bounded) lower_lim else -Inf,
                 upper = if (bounded) upper_lim else Inf,
                 method = method, control = list(maxit = 10000))
  }

  starts <- list(start_params)
  if (n_starts > 1L) {
    if (!all(is.finite(c(lower_lim, upper_lim))))
      stop("`n_starts > 1` needs finite bounds.", call. = FALSE)
    h <- .halton(n_starts - 1L, 7L)
    extra <- lapply(seq_len(nrow(h)), function(i)
      stats::setNames(lower_lim + h[i, ] * (upper_lim - lower_lim), .dl_names))
    starts <- c(starts, extra)
  }
  fits <- lapply(starts, function(p0) tryCatch(run(p0), error = function(e) NULL))
  fits <- fits[!vapply(fits, is.null, logical(1))]
  if (!length(fits)) stop("The optimizer failed from every starting point.", call. = FALSE)
  fit <- fits[[which.min(vapply(fits, `[[`, numeric(1), "value"))]]
  par <- stats::setNames(fit$par, .dl_names)

  fitted <- .dl_eval(time, par)
  diagnostics <- .dl_diagnostics(time, par, lower_lim, upper_lim, bounded)
  if (length(diagnostics))
    warning(paste(c("The fit may not be reliable:", paste0("* ", diagnostics)), collapse = "\n"),
            call. = FALSE)
  output <- list(
    data = data.frame(time, RRi, fitted = fitted, residual = RRi - fitted),
    method = method,
    parameters = par,
    objective_value = fit$value,
    convergence = fit$convergence,
    vcov = .dl_vcov(time, RRi, par, loss, huber_delta),
    settings = list(start_params = start_params, lower_lim = lower_lim,
                    upper_lim = upper_lim, loss = loss, huber_delta = huber_delta,
                    time_unit = time_unit),
    diagnostics = diagnostics
  )
  class(output) <- "RRi_fit"
  output
}

#' Derived physiological features of a dual-logistic curve
#'
#' Turns the seven parameters of the dual-logistic model into quantities that
#' are easier to report: RRi levels at each phase, amplitudes, rates and
#' durations of the drop and of the recovery.
#'
#' @param x An `RRi_fit` object (see [estimate_RRi_curve()]) or a named vector
#'   of the seven parameters.
#'
#' @returns A one-row data frame with:
#' \describe{
#'   \item{baseline_rr}{\eqn{\alpha}, RRi before the drop (ms).}
#'   \item{exercise_rr}{\eqn{\alpha + \beta}, RRi plateau after the drop if the
#'     recovery started much later (ms).}
#'   \item{recovery_rr}{\eqn{\alpha + \beta (1 - c)}, final RRi (ms).}
#'   \item{nadir_rr, nadir_time}{Lowest RRi of the curve and its time, found
#'     between \eqn{\tau - 5/|\lambda|} and \eqn{\tau + \delta}.}
#'   \item{drop_amplitude}{\eqn{\beta} (ms).}
#'   \item{recovery_amplitude}{\eqn{-c\beta} (ms).}
#'   \item{recovery_fraction}{\eqn{c}.}
#'   \item{drop_time, recovery_time}{\eqn{\tau} and \eqn{\tau + \delta}.}
#'   \item{max_drop_rate}{Steepest slope of the drop, \eqn{-\beta\lambda/4}
#'     (ms per time unit, negative).}
#'   \item{max_recovery_rate}{Steepest slope of the recovery, \eqn{c\beta\phi/4}
#'     (ms per time unit, positive).}
#'   \item{drop_duration, recovery_duration}{10-90% duration of each logistic
#'     phase, \eqn{2\ln 9/|\lambda|} and \eqn{2\ln 9/|\phi|}.}
#' }
#' Rates and durations are in the time unit of the fit (minutes by default).
#'
#' @seealso [dual_logistic()], [estimate_RRi_curve()].
#'
#' @examples
#' p <- c(alpha = 800, beta = -300, c = 0.8, lambda = -3, phi = -1, tau = 6, delta = 3)
#' dual_logistic_features(p)
#'
#' # From a fitted curve
#' fit <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
#' dual_logistic_features(coef(fit))
#'
#' # Compare two people: a deeper drop and a slower recovery
#' p2 <- replace(p, c("beta", "phi"), c(-400, -0.5))
#' rbind(p1 = dual_logistic_features(p), p2 = dual_logistic_features(p2))
#' @export
dual_logistic_features <- function(x) {
  p <- if (inherits(x, "RRi_fit")) x$parameters else .dl_order(x, "x")
  pl <- as.list(p)
  lo <- pl$tau - 5 / abs(pl$lambda)
  hi <- pl$tau + max(pl$delta, 0) + 1e-8
  nadir <- stats::optimize(function(t) .dl_eval(t, p), c(lo, hi), tol = 1e-8)

  data.frame(
    baseline_rr        = pl$alpha,
    exercise_rr        = pl$alpha + pl$beta,
    recovery_rr        = pl$alpha + pl$beta * (1 - pl$c),
    nadir_rr           = nadir$objective,
    nadir_time         = nadir$minimum,
    drop_amplitude     = pl$beta,
    recovery_amplitude = -pl$c * pl$beta,
    recovery_fraction  = pl$c,
    drop_time          = pl$tau,
    recovery_time      = pl$tau + pl$delta,
    max_drop_rate      = -pl$beta * pl$lambda / 4,
    max_recovery_rate  = pl$c * pl$beta * pl$phi / 4,
    drop_duration      = 2 * log(9) / abs(pl$lambda),
    recovery_duration  = 2 * log(9) / abs(pl$phi)
  )
}

# Internal: dual-logistic model pieces ------------------------------------------

#' Deterministic Halton points in [0, 1)^d (first prime bases, skipping 0).
#' @noRd
.halton <- function(n, d) {
  bases <- c(2, 3, 5, 7, 11, 13, 17, 19, 23, 29)[seq_len(d)]
  vapply(bases, function(b) vapply(seq_len(n), function(i) {
    f <- 1; r <- 0
    while (i > 0) { f <- f / b; r <- r + f * (i %% b); i <- i %/% b }
    r
  }, numeric(1)), numeric(n))
}

.dl_names <- c("alpha", "beta", "c", "lambda", "phi", "tau", "delta")

#' Reorder a named parameter vector/list to the canonical order.
#' @noRd
.dl_order <- function(p, name) {
  p <- unlist(p)
  if (is.null(names(p)) || !all(.dl_names %in% names(p)))
    stop(sprintf("`%s` must be named and contain: %s.", name,
                 paste(.dl_names, collapse = ", ")), call. = FALSE)
  p[.dl_names]
}

#' Logistic components D1(t) and D2(t).
#' @noRd
.dl_D <- function(t, p) {
  list(d1 = 1 / (1 + exp(p[["lambda"]] * (t - p[["tau"]]))),
       d2 = 1 / (1 + exp(p[["phi"]] * (t - p[["tau"]] - p[["delta"]]))))
}

#' Model value at times t.
#' @noRd
.dl_eval <- function(t, p) {
  D <- .dl_D(t, p)
  p[["alpha"]] + p[["beta"]] * (D$d1 - p[["c"]] * D$d2)
}

#' Exact Jacobian of the model (n x 7, canonical order).
#' @noRd
.dl_jacobian <- function(t, p) {
  D <- .dl_D(t, p)
  g1 <- D$d1 * (1 - D$d1)
  g2 <- D$d2 * (1 - D$d2)
  b <- p[["beta"]]; cc <- p[["c"]]
  cbind(
    alpha  = 1,
    beta   = D$d1 - cc * D$d2,
    c      = -b * D$d2,
    lambda = -b * g1 * (t - p[["tau"]]),
    phi    = cc * b * g2 * (t - p[["tau"]] - p[["delta"]]),
    tau    = b * g1 * p[["lambda"]] - cc * b * g2 * p[["phi"]],
    delta  = -cc * b * g2 * p[["phi"]]
  )
}

#' Loss rho, its derivative psi and the derivative of psi.
#' @noRd
.dl_rho <- function(r, loss, k) if (loss == "l2") 0.5 * r^2 else .huber(r, k)
.dl_psi <- function(r, loss, k) if (loss == "l2") r else pmin(pmax(r, -k), k)
.dl_dpsi <- function(r, loss, k) if (loss == "l2") rep(1, length(r)) else as.numeric(abs(r) <= k)

#' Sandwich covariance of the M-estimator (NULL if singular).
#' @noRd
.dl_vcov <- function(t, y, p, loss, k) {
  J <- .dl_jacobian(t, p)
  r <- y - .dl_eval(t, p)
  psi <- .dl_psi(r, loss, k)
  A <- crossprod(J * .dl_dpsi(r, loss, k), J)
  B <- crossprod(J * psi)
  Ai <- tryCatch(solve(A), error = function(e) NULL)
  if (is.null(Ai)) return(NULL)
  V <- Ai %*% B %*% Ai
  dimnames(V) <- list(.dl_names, .dl_names)
  V
}

.dl_diagnostics <- function(time, par, lower, upper, bounded = TRUE) {
  out <- character()
  n <- length(time)
  before <- mean(time < par[["tau"]])
  after <- mean(time > par[["tau"]] + par[["delta"]])
  if (before < 0.05)
    out <- c(out, sprintf("only %.0f%% of the beats come before the drop (tau): the recording may lack a rest period.",
                          100 * before))
  if (after < 0.05)
    out <- c(out, sprintf("only %.0f%% of the beats come after the recovery starts (tau + delta): the recording may lack a recovery.",
                          100 * after))
  if (bounded) {
    tol <- 1e-4 * (upper - lower)
    at <- names(par)[abs(par - lower) <= tol | abs(upper - par) <= tol]
    at <- setdiff(at, c("tau", "delta")[c(before < 0.05, after < 0.05)])
    if (length(at))
      out <- c(out, sprintf("%s ended at a bound (%s); widen `lower_lim`/`upper_lim` or check the recording.",
                            paste(at, collapse = ", "), paste(signif(par[at], 3), collapse = ", ")))
  }
  out
}
