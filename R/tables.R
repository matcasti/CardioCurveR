# Tidy parameters, publication tables and model comparison ----------------------

#' Parameters of any CardioCurveR fit as a tidy data frame
#'
#' One format for every model in the package: a row per parameter with its
#' estimate, standard error and confidence interval. Bootstrap fits use
#' percentile intervals; the others use Wald intervals
#' (estimate +/- z * SE).
#'
#' @param x A fitted model: `RRi_fit` ([estimate_RRi_curve()]),
#'   `boot_RRi_fit` ([boot_RRi_parameters()]), `band_fit` ([fit_band()]),
#'   `spark_fit` ([fit_spark()]), `hrr_fit` ([fit_hrr()]) or `pp_fit`
#'   ([fit_pointprocess()]).
#' @param conf_level Confidence level of the intervals.
#' @param ... Unused.
#'
#' @returns A data frame with `term`, `estimate`, `std_error`, `conf_low` and
#'   `conf_high`.
#'
#' @seealso [fit_table()] for a table ready for a paper, [compare_fits()].
#' @examples
#' fit <- estimate_RRi_curve(clean_rri(simulate_rri(seed = 1)))
#' tidy_fit(fit)
#'
#' # 90% intervals
#' tidy_fit(fit, conf_level = 0.90)
#'
#' # The same columns for every model, so results stack
#' rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
#' rbind(cbind(model = "dual-logistic", tidy_fit(fit)),
#'       cbind(model = "hrr", tidy_fit(fit_hrr(rr, end = 7.5))))
#' @export
tidy_fit <- function(x, conf_level = 0.95, ...) {
  .check_scalar(conf_level, "conf_level", 0, 1, lower_open = TRUE, upper_open = TRUE)
  UseMethod("tidy_fit")
}

#' @export
tidy_fit.default <- function(x, conf_level = 0.95, ...) {
  stop(sprintf("`tidy_fit()` does not know objects of class <%s>.",
               paste(class(x), collapse = "/")), call. = FALSE)
}

.wald <- function(term, est, se, conf_level) {
  z <- stats::qnorm(1 - (1 - conf_level) / 2)
  se <- as.numeric(se)
  data.frame(term = term, estimate = unname(as.numeric(est)), std_error = se,
             conf_low = unname(est - z * se), conf_high = unname(est + z * se))
}

#' @export
tidy_fit.RRi_fit <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  est <- x$parameters
  se <- if (is.null(x$vcov)) rep(NA_real_, length(est)) else sqrt(pmax(diag(x$vcov), 0))
  .wald(names(est), est, se, conf_level)
}

#' @export
tidy_fit.band_fit <- tidy_fit.RRi_fit

#' @export
tidy_fit.boot_RRi_fit <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  d <- as.data.frame(x); d$nboot <- NULL
  a <- (1 - conf_level) / 2
  data.frame(term = names(d),
             estimate = vapply(d, stats::median, numeric(1), na.rm = TRUE),
             std_error = vapply(d, stats::sd, numeric(1), na.rm = TRUE),
             conf_low = vapply(d, stats::quantile, numeric(1), probs = a, na.rm = TRUE),
             conf_high = vapply(d, stats::quantile, numeric(1), probs = 1 - a, na.rm = TRUE),
             row.names = NULL)
}

#' @export
tidy_fit.spark_fit <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  s <- summary(x)
  .wald(as.character(s$parameter), s$estimate, s$se, conf_level)
}

#' @export
tidy_fit.hrr_fit <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  p <- x$parameters
  out <- .wald(p$term, p$estimate, p$std_error, conf_level)
  idx <- x$indices[c("hr_end", "hrr30", "hrr60", "hrr120", "t30")]
  rbind(out, data.frame(term = names(idx), estimate = unlist(idx, use.names = FALSE),
                        std_error = NA_real_, conf_low = NA_real_, conf_high = NA_real_))
}

#' @export
tidy_fit.pp_fit <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  .wald(names(x$coefficients), x$coefficients, x$std_error[names(x$coefficients)], conf_level)
}

#' A parameter table ready for a paper
#'
#' Formats the parameters of one fit, or of several fits side by side (for
#' instance one per participant or condition), as "estimate \[low, high\]".
#'
#' @param ... One or more fitted models (see [tidy_fit()]), or a single
#'   (named) list of them. Names become column headers.
#' @param digits Significant digits kept for each number.
#' @param conf_level Confidence level of the intervals.
#' @param format `"wide"` (one column per fit), `"long"` (one row per fit and
#'   parameter, numbers unformatted, ready for further analysis) or
#'   `"markdown"` (a character vector of a Markdown table, to paste into a
#'   report or print with `cat(sep = "\n")`).
#' @param terms Optional subset of parameter names, in the order wanted.
#'
#' @returns A data frame (`"wide"`, `"long"`) or a character vector
#'   (`"markdown"`).
#'
#' @seealso [tidy_fit()], [compare_fits()].
#' @examples
#' fits <- lapply(1:2, function(s) estimate_RRi_curve(clean_rri(simulate_rri(seed = s))))
#' names(fits) <- c("Participant 1", "Participant 2")
#' fit_table(fits)
#' cat(fit_table(fits, format = "markdown"), sep = "\n")
#'
#' # long format, for a group analysis
#' head(fit_table(fits, format = "long"))
#' @export
fit_table <- function(..., digits = 3, conf_level = 0.95,
                      format = c("wide", "long", "markdown"), terms = NULL) {
  format <- match.arg(format)
  .check_scalar(digits, "digits", 1, 15)
  fits <- list(...)
  if (length(fits) == 1L && is.list(fits[[1]]) && is.null(attr(fits[[1]], "class")))
    fits <- fits[[1]]
  if (!length(fits)) stop("Give at least one fitted model.", call. = FALSE)
  nm <- names(fits)
  if (is.null(nm)) nm <- rep("", length(fits))
  nm[nm == ""] <- paste("Model", which(nm == ""))
  long <- do.call(rbind, Map(function(f, n) {
    d <- tidy_fit(f, conf_level = conf_level)
    cbind(model = n, d, stringsAsFactors = FALSE)
  }, fits, nm))
  rownames(long) <- NULL
  if (!is.null(terms)) {
    miss <- setdiff(terms, long$term)
    if (length(miss)) stop(sprintf("Unknown term(s): %s.", paste(miss, collapse = ", ")),
                           call. = FALSE)
    long <- long[long$term %in% terms, , drop = FALSE]
    long <- long[order(match(long$term, terms)), , drop = FALSE]
  }
  if (format == "long") return(long)

  num <- function(v) {
    out <- formatC(signif(v, digits), digits = digits, format = "fg")
    out[!is.finite(v)] <- ""
    trimws(out)
  }
  cell <- ifelse(is.finite(long$conf_low),
                 sprintf("%s [%s, %s]", num(long$estimate), num(long$conf_low),
                         num(long$conf_high)),
                 num(long$estimate))
  term_order <- unique(long$term)
  wide <- data.frame(term = term_order, stringsAsFactors = FALSE)
  for (n in unique(long$model)) {
    s <- long$model == n
    wide[[n]] <- cell[s][match(term_order, long$term[s])]
  }
  wide[is.na(wide)] <- ""
  attr(wide, "conf_level") <- conf_level
  if (format == "wide") return(wide)

  head <- c("Parameter", names(wide)[-1])
  rows <- apply(wide, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  c(paste0("| ", paste(head, collapse = " | "), " |"),
    paste0("|", paste(rep("---", length(head)), collapse = "|"), "|"),
    rows,
    "",
    sprintf("Values are estimate [%g%% CI].", 100 * conf_level))
}

#' Compare models fitted to the same recording
#'
#' Ranks fits by information criteria, with Akaike weights (the relative
#' support for each model within the set) and the root mean square error of
#' the fitted RR or heart rate when available. Use it, for instance, to choose
#' the order of [fit_pointprocess()] or to compare a dual-logistic fit with
#' Huber and least-squares loss.
#'
#' @param ... Fitted models with a [stats::logLik()] method (all CardioCurveR
#'   fits but `spark_fit` and `boot_RRi_fit`, and any other R model), or a
#'   single named list of them. Names label the rows.
#'
#' @returns A data frame sorted by AIC with `model`, `nobs`, `df`, `logLik`,
#'   `AIC`, `BIC`, `delta_AIC`, `weight` and `rmse`.
#'
#' @details Information criteria are only comparable between models fitted to
#'   the same observations; a warning is given when the number of observations
#'   differs. For `RRi_fit` and `hrr_fit` the log-likelihood assumes Gaussian
#'   residuals; for a Huber-loss fit it is an approximation.
#'
#' @references
#' Burnham, K. P., & Anderson, D. R. (2004). Multimodel inference:
#' understanding AIC and BIC in model selection. *Sociological Methods &
#' Research*, 33(2), 261-304. \doi{10.1177/0049124104268644}
#'
#' @seealso [fit_table()].
#' @examples
#' rr <- simulate_ipfm(duration = 300, seed = 1)
#' compare_fits(order_2 = fit_pointprocess(rr, order = 2, burn_in = 8),
#'              order_4 = fit_pointprocess(rr, order = 4, burn_in = 8),
#'              order_8 = fit_pointprocess(rr, order = 8, burn_in = 8))
#'
#' # Huber versus least squares for the dual-logistic curve
#' x <- clean_rri(simulate_rri(seed = 1))
#' compare_fits(huber = estimate_RRi_curve(x), l2 = estimate_RRi_curve(x, loss = "l2"))
#' @export
compare_fits <- function(...) {
  fits <- list(...)
  if (length(fits) == 1L && is.list(fits[[1]]) && is.null(attr(fits[[1]], "class")))
    fits <- fits[[1]]
  if (length(fits) < 2L) stop("Give at least two fitted models.", call. = FALSE)
  nm <- names(fits)
  if (is.null(nm)) nm <- rep("", length(fits))
  nm[nm == ""] <- paste("Model", which(nm == ""))
  ll <- lapply(seq_along(fits), function(i) {
    out <- tryCatch(stats::logLik(fits[[i]]), error = function(e) NULL)
    if (is.null(out)) stop(sprintf("No log-likelihood for `%s` (class <%s>).", nm[i],
                                   class(fits[[i]])[1]), call. = FALSE)
    out
  })
  n <- vapply(ll, function(l) as.numeric(attr(l, "nobs") %||% NA), numeric(1))
  if (length(unique(n[is.finite(n)])) > 1L)
    warning("The models were fitted to different numbers of observations; ",
            "their information criteria are not comparable.", call. = FALSE)
  df <- vapply(ll, function(l) as.numeric(attr(l, "df")), numeric(1))
  lv <- vapply(ll, as.numeric, numeric(1))
  aic <- -2 * lv + 2 * df; bic <- -2 * lv + log(n) * df
  rmse <- vapply(fits, .fit_rmse, numeric(1))
  d <- aic - min(aic)
  out <- data.frame(model = nm, nobs = n, df = df, logLik = lv, AIC = aic, BIC = bic,
                    delta_AIC = d, weight = exp(-d / 2) / sum(exp(-d / 2)), rmse = rmse)
  out <- out[order(out$AIC), , drop = FALSE]
  rownames(out) <- NULL
  out
}

.fit_rmse <- function(f) {
  r <- if (inherits(f, "RRi_fit")) stats::residuals(f)
       else if (inherits(f, "hrr_fit")) f$data$hr - f$data$fitted
       else if (inherits(f, "pp_fit")) f$instant$RRi - f$instant$mu
       else tryCatch(stats::residuals(f), error = function(e) NULL)
  if (is.null(r)) NA_real_ else sqrt(mean(r^2, na.rm = TRUE))
}

.gauss_loglik <- function(r, k) {
  r <- r[is.finite(r)]; n <- length(r)
  s2 <- sum(r^2) / n
  structure(-n / 2 * (log(2 * pi * s2) + 1), df = k + 1L, nobs = n, class = "logLik")
}

#' @rdname RRi_fit-methods
#' @export
logLik.RRi_fit <- function(object, ...) .gauss_loglik(stats::residuals(object),
                                                      length(object$parameters))

#' @rdname hrr_fit-methods
#' @export
logLik.hrr_fit <- function(object, ...) .gauss_loglik(object$data$hr - object$data$fitted, 3L)

#' @rdname hrr_fit-methods
#' @export
nobs.hrr_fit <- function(object, ...) nrow(object$data)

#' @rdname band_fit-methods
#' @export
logLik.band_fit <- function(object, ...) {
  structure(object$loglik, df = length(object$parameters), nobs = nrow(object$data),
            class = "logLik")
}
