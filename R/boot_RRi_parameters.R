#' Bootstrap RRi Model Parameter Estimates
#'
#' This function performs a bootstrap procedure on a fitted RRi model (as produced by
#' \code{estimate_RRi_curve()}) to assess the uncertainty of the parameter estimates. It
#' resamples the original data (using either a specified number of samples or a proportion of
#' the available data) and re-estimates the dual-logistic model parameters for each bootstrap
#' sample. The approach leverages the speed and efficiency of the \pkg{data.table} package.
#'
#' The bootstrap procedure returns a data.table with a row for each bootstrap replicate,
#' containing the estimated parameters. This enables users to construct confidence intervals
#' and assess the variability of the fitted model parameters.
#'
#' @param fit An object of class \code{"RRi_fit"} produced by \code{estimate_RRi_curve()}. This fitted
#'   object must contain a \code{data} component with the original time and RRi values as well as the fitted
#'   values.
#' @param n_samples A numeric value specifying the number of data points to sample for each bootstrap replicate.
#'   The default is \code{nrow(fit$data)} (all data points). Must not exceed the total number of rows in the data.
#' @param prop_of_samples A numeric value (between 0 and 1) specifying the proportion of data to use in each
#'   bootstrap sample. If specified, it overrides \code{n_samples} by computing the number as \code{floor(nrow(fit$data) * prop_of_samples)}.
#' @param nboot A numeric value indicating the number of bootstrap replicates to perform. The default is \code{100}.
#' @param type `"pairs"` (default) resamples (time, RRi) pairs with replacement.
#'   `"block"` keeps every time point and adds moving blocks of the fitted
#'   residuals to the fitted curve, which respects the autocorrelation of
#'   beat-to-beat data and usually gives more honest intervals.
#' @param block_length Block length (in observations) for `type = "block"`.
#'   Defaults to \eqn{\lceil n^{1/3} \rceil}.
#'
#' @returns An object of class \code{"boot_RRi_fit"}, which is a data.table with one row per bootstrap replicate.
#'   Each row contains the estimated parameters from that bootstrap sample.
#'
#' @details
#' The function first checks that the input \code{fit} object is not NULL and that \code{n_samples} and \code{nboot}
#' are numeric and valid. If \code{prop_of_samples} is provided, it is used to compute the number of samples
#' per replicate. The data from the \code{fit} object is converted to a data.table for efficient subsetting.
#'
#' Bootstrap indices are drawn with replacement from all observations, and each replicate is refitted with
#' \code{estimate_RRi_curve()} using the same loss and bounds as \code{fit}, started at the original estimates.
#' The output has one row per bootstrap replicate.
#'
#' @seealso [estimate_RRi_curve()] for the fit, [tidy_fit()] and [fit_table()] for the intervals.
#'
#' @examples
#' \donttest{
#' library(CardioCurveR)
#' library(data.table)
#'
#' # Simulate an example RRi signal:
#' set.seed(123)
#' t <- seq(0, 20, by = 0.01)
#' true_params <- c(alpha = 800, beta = -350, c = 0.80,
#'                  lambda = -3, phi = -2, tau = 6, delta = 3)
#' RRi_true <- dual_logistic(t, true_params)
#' RRi_sim <- RRi_true + rnorm(n = length(t), sd = 30)
#'
#' # Estimate the model parameters:
#' fit <- estimate_RRi_curve(time = t, RRi = RRi_sim)
#'
#' # Bootstrap the parameter estimates using 50% of the data per replicate and 100 replicates
#' boot_fit <- boot_RRi_parameters(fit = fit, prop_of_samples = 0.5, nboot = 100)
#'
#' # View the bootstrap estimates
#' print(boot_fit)
#' }
#'
#' @importFrom stats complete.cases rnorm runif
#' @importFrom data.table as.data.table setkeyv `:=`
#' @aliases boot_RRi_fit
#' @export
boot_RRi_parameters <- function(fit = NULL,
                                n_samples = nrow(fit$data),
                                prop_of_samples = NULL,
                                nboot = 100,
                                type = c("pairs", "block"),
                                block_length = NULL) {
  if (is.null(fit)) stop("`fit` can't be NULL")
  if (!is.numeric(n_samples))
    stop("`n_samples` must be a numeric.")
  if (n_samples > nrow(fit$data))
    stop("`n_samples` can't be greater than the number of rows in the data used in the model.")
  if (!is.null(prop_of_samples) && !is.numeric(prop_of_samples))
    stop("`prop_of_samples` must be a numeric.")
  if (is.null(nboot)) stop("`nboot` can't be NULL")
  if (!is.numeric(nboot))
    stop("`nboot` must be a numeric.")
  type <- match.arg(type)
  if (!is.null(prop_of_samples)) n_samples <- floor(nrow(fit$data) * prop_of_samples)

  s <- fit$settings
  refit <- function(time, RRi) {
    args <- list(time = time, RRi = RRi, start_params = fit$parameters, method = fit$method,
                 n_starts = 1L)
    if (!is.null(s)) args <- c(args, s[c("lower_lim", "upper_lim", "loss", "huber_delta")])
    est <- tryCatch(suppressWarnings(do.call(estimate_RRi_curve, args))$parameters,
                    error = function(e) stats::setNames(rep(NA_real_, 7L), .dl_names))
    as.list(est)
  }

  d <- fit$data
  n <- nrow(d)
  reps <- lapply(seq_len(nboot), function(b) {
    if (type == "pairs") {
      i <- sort(sample.int(n, size = n_samples, replace = TRUE))
      refit(d$time[i], d$RRi[i])
    } else {
      L <- block_length %||% ceiling(n^(1 / 3))
      res <- d$RRi - d$fitted
      starts <- sample.int(n - L + 1L, ceiling(n / L), replace = TRUE)
      r_star <- res[as.vector(outer(seq_len(L) - 1L, starts, `+`))][seq_len(n)]
      refit(d$time, d$fitted + r_star)
    }
  })
  boot_params <- data.table::rbindlist(reps)
  boot_params <- data.table::data.table(nboot = seq_len(nboot), boot_params)
  boot_params <- as.data.frame(boot_params)
  class(boot_params) <- c("boot_RRi_fit", class(boot_params))
  boot_params
}
