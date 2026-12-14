# Internal helpers --------------------------------------------------------------
# Small, single-purpose validators and helpers shared across the package. None
# of them are exported.

`%||%` <- function(x, y) if (is.null(x)) y else x

#' Assert a numeric vector (optionally of a given length, with no NAs).
#' @noRd
.check_numeric <- function(x, name, len = NULL, allow_na = TRUE, min_len = 1L) {
  if (!is.numeric(x))
    stop(sprintf("`%s` must be a numeric vector.", name), call. = FALSE)
  if (!is.null(len) && length(x) != len)
    stop(sprintf("`%s` must have length %d.", name, len), call. = FALSE)
  if (length(x) < min_len)
    stop(sprintf("`%s` must have at least %d element(s).", name, min_len), call. = FALSE)
  if (!allow_na && anyNA(x))
    stop(sprintf("`%s` must not contain missing values.", name), call. = FALSE)
  invisible(x)
}

#' Assert a finite scalar within optional (open or closed) bounds.
#' @noRd
.check_scalar <- function(x, name, lower = -Inf, upper = Inf,
                          lower_open = FALSE, upper_open = FALSE) {
  ok <- is.numeric(x) && length(x) == 1L && is.finite(x) &&
    (if (lower_open) x > lower else x >= lower) &&
    (if (upper_open) x < upper else x <= upper)
  if (!ok)
    stop(sprintf("`%s` must be a single finite number in %s%g, %g%s.", name,
                 if (lower_open) "(" else "[", lower, upper,
                 if (upper_open) ")" else "]"), call. = FALSE)
  invisible(x)
}

#' Assert a single TRUE/FALSE value.
#' @noRd
.check_flag <- function(x, name) {
  if (!is.logical(x) || length(x) != 1L || is.na(x))
    stop(sprintf("`%s` must be TRUE or FALSE.", name), call. = FALSE)
  invisible(x)
}

#' Assert an increasing positive interval c(lower, upper).
#' @noRd
.check_interval <- function(x, name, positive = TRUE) {
  ok <- is.numeric(x) && length(x) == 2L && all(is.finite(x)) && x[1] < x[2] &&
    (!positive || all(x > 0))
  if (!ok)
    stop(sprintf("`%s` must be an increasing length-2 %sinterval, e.g. c(lower, upper).",
                 name, if (positive) "positive " else ""), call. = FALSE)
  invisible(x)
}

#' Trapezoidal integral of y over (possibly non-uniform) x.
#' @noRd
.trapz <- function(x, y) {
  n <- length(x)
  if (n < 2L) return(0)
  sum(diff(x) * (y[-1L] + y[-n]) / 2)
}

#' Standard logistic function, numerically stable for large |x|.
#' @noRd
.inv_logit <- function(x) 1 / (1 + exp(-x))

#' Softmax of a numeric vector (stable).
#' @noRd
.softmax <- function(x) {
  e <- exp(x - max(x))
  e / sum(e)
}

#' Huber loss per residual.
#' @noRd
.huber <- function(r, delta) {
  a <- abs(r)
  ifelse(a <= delta, 0.5 * r^2, delta * (a - 0.5 * delta))
}

#' Round only numeric columns of a data.frame (for printing).
#' @noRd
.round_df <- function(df, digits = 3) {
  num <- vapply(df, is.numeric, logical(1))
  df[num] <- lapply(df[num], round, digits = digits)
  df
}

#' Warn about named arguments that fall into an unused `...`, with a
#' suggestion when one is close to a real argument (`conf.level` ->
#' `conf_level`). Call it as `.check_dots(..., .fn = "name")` from the function
#' whose arguments should be checked.
#' @noRd
.check_dots <- function(..., .fn) {
  nm <- names(substitute(list(...)))[-1]
  nm <- nm[!is.na(nm) & nzchar(nm)]
  if (!length(nm)) return(invisible(NULL))
  allowed <- setdiff(names(formals(sys.function(sys.parent()))), "...")
  parts <- vapply(nm, function(a) {
    d <- if (length(allowed)) utils::adist(a, allowed, ignore.case = TRUE)[1, ] else Inf
    if (min(d) <= max(2, nchar(a) %/% 3))
      sprintf("`%s` (did you mean `%s`?)", a, allowed[which.min(d)])
    else sprintf("`%s`", a)
  }, character(1))
  warning(sprintf("`%s()` ignored unknown argument(s): %s.", .fn, paste(parts, collapse = ", ")),
          call. = FALSE)
  invisible(NULL)
}
