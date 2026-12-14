#' Methods for dual-logistic fits
#'
#' Print, summarize, plot and query `RRi_fit` objects returned by
#' [estimate_RRi_curve()].
#'
#' @param x,object An object of class `RRi_fit`.
#' @param which For `plot()`: any of `"fit"`, `"residuals"` and `"histogram"`.
#' @param band Draw the 95% confidence band of the curve in the `"fit"` panel
#'   (needs a covariance matrix).
#' @param newdata For `predict()`: a numeric vector of times or a data frame
#'   with a `time` column. Defaults to the fitted times.
#' @param se.fit For `predict()`: also return standard errors (delta method).
#' @param parm,level For `confint()`: parameters and confidence level.
#' @param ... Unused.
#'
#' @returns
#' * `print()` returns `x` invisibly.
#' * `summary()` returns a `summary.RRi_fit` list with the parameters, a
#'   `coefficients` table (estimate, standard error, z and p value), RSS, TSS,
#'   `R_squared`, RMSE, MAPE, `n` and the convergence code.
#' * `plot()` returns the selected panels as a `ggplot`/`patchwork` object (drawn when printed).
#' * `coef()`, `vcov()`, `fitted()`, `residuals()` and `nobs()` return the
#'   usual quantities.
#' * `confint()` returns a matrix of Wald intervals (see
#'   [boot_RRi_parameters()] for bootstrap intervals).
#' * `predict()` returns a numeric vector, or with `se.fit = TRUE` a data frame
#'   with `time`, `fit` and `se`.
#'
#' @examples
#' fit <- estimate_RRi_curve(sim_RRi$time, sim_RRi$RRi_simulated)
#' coef(fit)
#' confint(fit)
#' head(predict(fit, newdata = seq(0, 20, by = 0.5), se.fit = TRUE))
#' plot(fit, which = "fit")
#'
#' @name RRi_fit-methods
NULL

#' @rdname RRi_fit-methods
#' @export
print.RRi_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("RRi_fit Object\n")
  cat("Optimization Method:", x$method, "\n")
  cat("Estimated Parameters:\n")
  print(x$parameters)
  cat("Objective Value (", .loss_label(x), "): ", x$objective_value, "\n", sep = "")
  cat("Convergence Code:", x$convergence, "\n")
  .print_diagnostics(x$diagnostics)
  invisible(x)
}

.print_diagnostics <- function(d) {
  if (length(d)) cat("Check:\n", paste0("  * ", d, "\n"), sep = "")
}

#' @rdname RRi_fit-methods
#' @export
summary.RRi_fit <- function(object, ...) {
  .check_dots(..., .fn = "summary")
  res <- object$data$RRi - object$data$fitted
  rss <- sum(res^2)
  tss <- sum((object$data$RRi - mean(object$data$RRi))^2)
  out <- list(
    method = object$method,
    loss = .loss_label(object),
    parameters = object$parameters,
    coefficients = .coef_table(object),
    objective_value = object$objective_value,
    convergence = object$convergence,
    RSS = rss,
    TSS = tss,
    R_squared = 1 - rss / tss,
    RMSE = sqrt(mean(res^2)),
    MAPE = mean(abs(res / object$data$RRi)),
    diagnostics = object$diagnostics,
    n = nrow(object$data)
  )
  class(out) <- "summary.RRi_fit"
  out
}

#' @rdname RRi_fit-methods
#' @export
print.summary.RRi_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("Summary of RRi_fit Object\n")
  cat("Optimization Method:", x$method, "\n")
  cat("Estimated Parameters:\n")
  if (!is.null(x$coefficients)) {
    stats::printCoefmat(x$coefficients, digits = 4, signif.legend = FALSE)
    cat("(Sandwich standard errors; they ignore autocorrelation, see boot_RRi_parameters())\n")
  } else {
    print(x$parameters)
  }
  cat("\nObjective Value (", x$loss %||% "Huber loss", "): ", x$objective_value, "\n", sep = "")
  cat("Residual Sum of Squares (RSS):", x$RSS, "\n")
  cat("Total Sum of Squares (TSS):", x$TSS, "\n")
  cat("R-squared:", round(x$R_squared, 4), "\n")
  cat("Root Mean Squared Error (RMSE):", round(x$RMSE, 1), " ms \n")
  cat("Mean Absolute Percentage Error (MAPE):", round(x$MAPE * 100, 1), " % \n")
  cat("Number of observations:", x$n, "\n")
  cat("Convergence Code:", x$convergence, "\n")
  .print_diagnostics(x$diagnostics)
  invisible(x)
}

#' @rdname RRi_fit-methods
#' @export
plot.RRi_fit <- function(x, which = c("fit", "residuals", "histogram"), band = TRUE, ...) {
  .check_dots(..., .fn = "plot")
  which <- match.arg(which, several.ok = TRUE)
  col <- cardio_colors()
  df <- x$data
  df$residual <- df$RRi - df$fitted

  panels <- list(
    fit = if ("fit" %in% which) {
      p <- ggplot2::ggplot(df, ggplot2::aes(x = .data$time))
      if (isTRUE(band) && !is.null(x$vcov)) {
        pr <- predict.RRi_fit(x, se.fit = TRUE)
        df$lo <- pr$fit - 1.96 * pr$se
        df$hi <- pr$fit + 1.96 * pr$se
        p <- ggplot2::ggplot(df, ggplot2::aes(x = .data$time)) +
          ggplot2::geom_ribbon(ggplot2::aes(ymin = .data$lo, ymax = .data$hi),
                               fill = col[["band"]], alpha = 0.6)
      }
      p + ggplot2::geom_line(ggplot2::aes(y = .data$RRi), colour = col[["signal"]],
                             linewidth = 0.4) +
        ggplot2::geom_line(ggplot2::aes(y = .data$fitted), colour = col[["fit"]],
                           linewidth = 1) +
        ggplot2::labs(title = "Observed RRi and dual-logistic fit",
                      x = "Time (min)", y = "RR interval (ms)") +
        .cardio_theme()
    },
    residuals = if ("residuals" %in% which) {
      ggplot2::ggplot(df, ggplot2::aes(.data$time, .data$residual)) +
        ggplot2::geom_line(colour = col[["signal"]], linewidth = 0.4) +
        ggplot2::geom_hline(yintercept = 0, linetype = "dashed") +
        ggplot2::labs(title = "Residuals over time", x = "Time (min)", y = "Residual (ms)") +
        .cardio_theme()
    },
    histogram = if ("histogram" %in% which) {
      ggplot2::ggplot(df, ggplot2::aes(.data$residual)) +
        ggplot2::geom_histogram(fill = col[["band"]], colour = "white", bins = 30) +
        ggplot2::labs(title = "Distribution of residuals", x = "Residual (ms)", y = "Count") +
        .cardio_theme()
    }
  )
  panels <- panels[!vapply(panels, is.null, logical(1))]
  # Residuals over time and their histogram share a row below the fit.
  if (all(c("residuals", "histogram") %in% names(panels))) {
    bottom <- patchwork::wrap_plots(panels$residuals, panels$histogram, widths = c(2, 1))
    panels <- c(panels["fit"], list(bottom = bottom))
  }
  .draw(.stack_plots(panels, heights = c(fit = 3, residuals = 2, histogram = 2, bottom = 2)))
}

#' @rdname RRi_fit-methods
#' @export
coef.RRi_fit <- function(object, ...) object$parameters

#' @rdname RRi_fit-methods
#' @export
vcov.RRi_fit <- function(object, ...) {
  if (is.null(object$vcov)) stop("This fit has no covariance matrix.", call. = FALSE)
  object$vcov
}

#' @rdname RRi_fit-methods
#' @export
confint.RRi_fit <- function(object, parm, level = 0.95, ...) {
  est <- object$parameters
  se <- sqrt(diag(vcov.RRi_fit(object)))
  if (!missing(parm)) { est <- est[parm]; se <- se[parm] }
  z <- stats::qnorm(1 - (1 - level) / 2)
  ci <- cbind(est - z * se, est + z * se)
  pct <- paste0(format(100 * c((1 - level) / 2, 1 - (1 - level) / 2), trim = TRUE), " %")
  dimnames(ci) <- list(names(est), pct)
  ci
}

#' @rdname RRi_fit-methods
#' @export
fitted.RRi_fit <- function(object, ...) object$data$fitted

#' @rdname RRi_fit-methods
#' @export
residuals.RRi_fit <- function(object, ...) object$data$RRi - object$data$fitted

#' @rdname RRi_fit-methods
#' @export
nobs.RRi_fit <- function(object, ...) nrow(object$data)

#' @rdname RRi_fit-methods
#' @export
predict.RRi_fit <- function(object, newdata = NULL, se.fit = FALSE, ...) {
  t <- if (is.null(newdata)) object$data$time
       else if (is.data.frame(newdata)) newdata$time else newdata
  if (!is.numeric(t)) stop("`newdata` must be numeric times or have a `time` column.",
                           call. = FALSE)
  p <- .dl_order(object$parameters, "parameters")
  fit <- .dl_eval(t, p)
  if (!isTRUE(se.fit)) return(fit)
  J <- .dl_jacobian(t, p)
  se <- sqrt(rowSums((J %*% vcov.RRi_fit(object)) * J))
  data.frame(time = t, fit = fit, se = se)
}

# Internal ---------------------------------------------------------------------

.loss_label <- function(x) {
  s <- x$settings
  if (is.null(s) || identical(s$loss, "huber")) "Huber loss" else "least squares"
}

.coef_table <- function(x) {
  if (is.null(x$vcov)) return(NULL)
  est <- x$parameters
  se <- sqrt(pmax(diag(x$vcov), 0))
  z <- est / se
  cbind(Estimate = est, `Std. Error` = se, `z value` = z,
        `Pr(>|z|)` = 2 * stats::pnorm(-abs(z)))
}
