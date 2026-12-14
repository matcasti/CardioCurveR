#' Print method for boot_RRi_fit objects
#'
#' Displays a concise summary of the bootstrap RRi model parameter estimates.
#' The printed output shows the number of bootstrap replicates and a preview
#' of the parameter estimates from the first few replicates.
#'
#' @param x An object of class "boot_RRi_fit".
#' @param ... Additional arguments passed to \code{print}.
#'
#' @returns A message (of class `NULL`) with the number of bootstrap replicates and a preview
#' of  the first 6 bootstrap samples. Additionally, returns the input object
#' invisibly.
#'
#' @importFrom utils head
#'
#' @examples
#' \donttest{
#' fit <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
#' boot <- boot_RRi_parameters(fit, nboot = 50)
#' boot
#' summary(boot)
#' plot(boot)
#' }
#'
#' @export
print.boot_RRi_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("Bootstrap RRi Parameter Estimates\n")
  cat("Number of bootstrap replicates:", nrow(x), "\n")
  cat("Preview of estimated parameters (first 6 replicates):\n")
  print.data.frame(utils::head(x, 6))
  invisible(x)
}

#' Summary method for boot_RRi_fit objects
#'
#' Computes summary statistics for each estimated parameter across the
#' bootstrap replicates. For each parameter, the summary includes the mean,
#' standard deviation, and the 2.5%, 50%, and 97.5% quantiles.
#'
#' @param object An object of class "boot_RRi_fit".
#' @param robust Logical. If TRUE (default) then uses median and MAD as
#' centrality and dispersion measures. If FALSE then uses mean and standard
#' deviation instead.
#' @param ... Additional arguments (unused).
#'
#' @returns A list with summary statistics for each parameter.
#'
#' @importFrom data.table as.data.table transpose `:=` .SD
#' @importFrom stats median IQR quantile sd
#'
#' @examples
#' \donttest{
#' fit <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
#' boot <- boot_RRi_parameters(fit, nboot = 50)
#' boot
#' summary(boot)
#' plot(boot)
#' }
#'
#' @export
summary.boot_RRi_fit <- function(object, robust = TRUE, ...) {
  .check_dots(..., .fn = "summary")
  dt <- data.table::as.data.table(object)
  # Exclude the replicate identifier "nboot" from the parameters
  summary_list <- dt[, lapply(.SD, function(x) {
    if (isTRUE(robust)) {
    estimate <- round(stats::median(x), 2)
    scale <- round(stats::mad(x), 2)
    } else {
    estimate <- round(mean(x), 2)
    scale <- round(stats::sd(x), 2)
    }
    Q2.5 <-  round(stats::quantile(x, probs = 0.025), 2)
    Q97.5 <- round(stats::quantile(x, probs = 0.975), 2)
    c(
      estimate,
      scale,
      paste0("[", Q2.5, ", ", Q97.5, "]")
    )
  }), .SDcols = -c("nboot")]

  summary_list[, `:=`(
    Parameter = c("Estimate", "SE", "95% CI")
  )]

  summary_list <- data.table::transpose(summary_list,
                        keep.names = "Parameter",
                        make.names = "Parameter")

  class(summary_list) <- c("summary.boot_RRi_fit", class(summary_list))
  attr(summary_list, which = "robust") <- robust
  return(summary_list)
}

#' Print summary of boot_RRi_fit objects
#'
#' Prints a human-readable summary of the bootstrap RRi model parameter
#' estimates, including the mean, standard deviation, and selected quantiles
#' for each parameter.
#'
#' @param x An object of class "summary.boot_RRi_fit".
#' @param ... Additional arguments.
#'
#' @returns A message (of class `NULL`) with bootstrapped parameter estimates, standard
#' errors (SE) and 95% quantile-based confidence intervals.
#'
#' @examples
#' \donttest{
#' fit <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
#' boot <- boot_RRi_parameters(fit, nboot = 50)
#' boot
#' summary(boot)
#' plot(boot)
#' }
#'
#' @export
print.summary.boot_RRi_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat("Summary of Bootstrap RRi Parameter Estimates\n\n")
  print.data.frame(x)
  cat("\nNote: Estimates and SE correspond to ")
  if(isTRUE(attr(x, "robust"))) {
  cat("median and median absolute deviation\n")
  } else {
  cat("mean and standard deviation\n")
  }
  cat("95% confidence intervals are quantile-based\n")
  invisible(x)
}

#' Plot method for boot_RRi_fit objects
#'
#' Generates a panel of density plots to visualize the bootstrap distributions
#' of the RRi model parameters. The method converts the bootstrap results to
#' long format and creates one density plot per parameter.
#'
#' @param x An object of class "boot_RRi_fit".
#' @param ... Additional arguments (unused).
#'
#' @import ggplot2
#' @importFrom data.table melt
#'
#' @returns A ggplot object with panel of density plots to visualize the
#' bootstrap distributions of the RRi model parameters.
#'
#' @examples
#' \donttest{
#' fit <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
#' boot <- boot_RRi_parameters(fit, nboot = 50)
#' boot
#' summary(boot)
#' plot(boot)
#' }
#'
#' @export
plot.boot_RRi_fit <- function(x, ...) {
  .check_dots(..., .fn = "plot")
  # Global variables
  assign("estimate", NULL); assign("density", NULL)

  dt <- as.data.table(x)
  # Melt the data.table to long format (excluding the replicate index)
  dt_long <- data.table::melt(dt, id.vars = "nboot",
                            variable.name = "parameter",
                            value.name = "estimate")

  col <- cardio_colors()
  med <- dt_long[, list(estimate = stats::median(estimate)), by = "parameter"]
  p <- ggplot2::ggplot(dt_long, ggplot2::aes(x = estimate)) +
    ggplot2::geom_histogram(ggplot2::aes(y = ggplot2::after_stat(density)), bins = 30,
                            fill = col[["band"]], colour = "white", linewidth = 0.2) +
    ggplot2::geom_density(colour = col[["fit"]], linewidth = 0.6) +
    ggplot2::geom_vline(data = med, ggplot2::aes(xintercept = estimate),
                        colour = col[["fit"]], linetype = 2) +
    ggplot2::facet_wrap(~ parameter, scales = "free", ncol = 2,
                        labeller = ggplot2::label_parsed) +
    ggplot2::labs(title = "Bootstrap distribution of the dual-logistic parameters",
                  subtitle = "Dashed line: bootstrap median",
                  x = "Estimate", y = "Density") +
    ggplot2::scale_x_continuous(n.breaks = 4) +
    .cardio_theme() +
    ggplot2::theme(axis.text.y = ggplot2::element_blank(),
                   panel.grid.major.y = ggplot2::element_blank(),
                   panel.spacing = ggplot2::unit(1.5, "lines"),
                   plot.margin = ggplot2::margin(5.5, 14, 5.5, 5.5))

  .draw(p)
}
