# Group comparisons: per-recording fits, parameter tests and mixed models -------

#' Fit one model to every recording of a study
#'
#' Fits the same model to each recording and gathers the parameters in one
#' table, with one row per recording next to its design variables (group,
#' participant, session, age, ...). This is the first stage of a two-stage
#' analysis: the table goes to [compare_groups()] for the group comparison,
#' and the fits to [plot_cohort()] for the group curves. A recording that
#' fails is kept with its error message and does not stop the others.
#'
#' @param x A directory (or several), a character vector of file paths, a
#'   named list of recordings ([rri] objects, data frames or numeric vectors),
#'   or a long data frame with one row per beat and an `id` column.
#' @param design A data frame with one row per recording: an `id` column whose
#'   values match the recording names (file names without extension) and any
#'   design variables. `NULL` keeps only the id.
#' @param model `"dual-logistic"` ([estimate_RRi_curve()], default), `"band"`
#'   ([fit_band()]), `"hrr"` ([fit_hrr()]), or a function that takes an `rri`
#'   object and returns a fit that [tidy_fit()] understands.
#' @param ... Further arguments passed to the model function.
#' @param id Name of the id column in `design` (and in `x` when it is a long
#'   data frame).
#' @param pattern,recursive,read_args,clean,clean_args,workers,progress As in
#'   [rri_batch()].
#'
#' @returns An object of class `cohort_fit`: a list with `parameters` (one row
#'   per fitted recording: id, design variables and parameters), `status` (one
#'   row per recording: id, source, `"ok"` or `"error"`, message, beats and
#'   share of corrected beats), `fits` (the fitted models, named by id),
#'   `model`, `design_vars` and `id`. `as.data.frame()` returns `parameters`,
#'   and `plot()` draws the group curves of the fits.
#'
#' @seealso [compare_groups()] to test the parameters, [plot_parameters()] to
#'   see them, [fit_mixed_curve()] for a one-stage mixed model.
#'
#' @examples
#' # Four post-training recordings of the example study (one row per beat)
#' post <- subset(sim_cohort, session == "post" &
#'                  participant %in% c("P01", "P02", "P06", "P07"))
#' design <- unique(post[c("id", "participant", "group", "age")])
#'
#' cf <- fit_cohort(post, design, progress = FALSE)
#' cf
#' head(as.data.frame(cf))
#' plot_parameters(cf, group = "group", parameters = c("c", "phi"))
#'
#' \donttest{
#' # A named list of recordings works too
#' recs <- list(a = simulate_rri(duration = 15, seed = 1),
#'              b = simulate_rri(duration = 15, seed = 2))
#' as.data.frame(fit_cohort(recs, progress = FALSE))
#'
#' # The whole study: 10 participants before and after training
#' design <- unique(sim_cohort[c("id", "participant", "group", "session", "age")])
#' study <- fit_cohort(sim_cohort, design, progress = FALSE)
#' compare_groups(study, ~ group * session, random = ~ 1 | participant,
#'                parameters = c("alpha", "c", "phi"))
#' }
#' @aliases cohort_fit
#' @export
fit_cohort <- function(x, design = NULL, model = "dual-logistic", ..., id = "id",
                       pattern = "\\.(txt|csv|tsv|dat|rr|hrm|xlsx?|gz|fit|edf|bdf)$",
                       recursive = FALSE, read_args = list(), clean = TRUE,
                       clean_args = list(), workers = 1L, progress = interactive()) {
  .check_flag(clean, "clean"); .check_flag(progress, "progress")
  .check_scalar(workers, "workers", lower = 1)
  if (!is.character(id) || length(id) != 1L) stop("`id` must be one column name.", call. = FALSE)
  m <- .cohort_model(model)
  items <- .cohort_inputs(x, id, pattern, recursive)
  design <- .cohort_design(design, names(items), id)
  extra <- list(...)

  one <- function(i) {
    item <- items[[i]]
    warns <- character(0)
    res <- withCallingHandlers(tryCatch({
      r <- if (is.character(item)) do.call(read_rri, c(list(item), read_args)) else .as_rri_input(item)
      if (clean) r <- do.call(clean_rri, c(list(r), clean_args))
      fit <- do.call(m$fun, c(list(r), extra))
      est <- tidy_fit(fit)
      list(ok = TRUE, fit = fit, est = stats::setNames(est$estimate, est$term), n = nrow(r),
           pct = if (clean) 100 * attr(r, "cleaning")$share_flagged else NA_real_)
    }, error = function(e) list(ok = FALSE, msg = conditionMessage(e))),
    warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") })
    res$warn <- paste(unique(warns), collapse = " | ")
    res
  }
  n <- length(items); workers <- min(as.integer(workers), n)
  res <- if (workers > 1L && .Platform$OS.type == "unix") {
    parallel::mclapply(seq_len(n), one, mc.cores = workers)
  } else if (workers > 1L) {
    cl <- parallel::makeCluster(workers)
    on.exit(parallel::stopCluster(cl), add = TRUE)
    parallel::clusterEvalQ(cl, library(CardioCurveR))
    parallel::parLapply(cl, seq_len(n), one)
  } else {
    pb <- if (progress && n > 1L) utils::txtProgressBar(max = n, style = 3) else NULL
    out <- vector("list", n)
    for (i in seq_len(n)) {
      out[[i]] <- one(i)
      if (!is.null(pb)) utils::setTxtProgressBar(pb, i)
    }
    if (!is.null(pb)) close(pb)
    out
  }

  ok <- vapply(res, function(r) isTRUE(r$ok), logical(1))
  status <- data.frame(
    id = names(items),
    source = vapply(items, function(i) if (is.character(i)) i else NA_character_, "",
                    USE.NAMES = FALSE),
    status = ifelse(ok, "ok", "error"),
    message = vapply(res, function(r) if (isTRUE(r$ok)) r$warn else r$msg, "", USE.NAMES = FALSE),
    n_beats = vapply(res, function(r) if (isTRUE(r$ok)) as.numeric(r$n) else NA_real_, 0),
    artifact_pct = vapply(res, function(r) if (isTRUE(r$ok)) r$pct else NA_real_, 0),
    stringsAsFactors = FALSE)
  names(status)[1] <- id
  if (!any(ok))
    stop("No recording could be fitted. First error: ", status$message[1], call. = FALSE)
  terms <- unique(unlist(lapply(res[ok], function(r) names(r$est))))
  est <- do.call(rbind, lapply(res[ok], function(r) unname(r$est[terms])))
  est <- as.data.frame(matrix(est, ncol = length(terms), dimnames = list(NULL, terms)))
  ids <- names(items)[ok]
  params <- cbind(design[match(ids, design[[id]]), , drop = FALSE], est)
  rownames(params) <- NULL
  if (any(!ok))
    warning(sprintf("%d of %d recordings could not be fitted: %s. See `$status`.",
                    sum(!ok), n, paste(names(items)[!ok], collapse = ", ")), call. = FALSE)
  structure(list(parameters = params, status = status,
                 fits = stats::setNames(lapply(res[ok], `[[`, "fit"), ids),
                 model = m$label, terms = terms,
                 design_vars = setdiff(names(design), id), id = id),
            class = "cohort_fit")
}

#' @export
print.cohort_fit <- function(x, ...) {
  .check_dots(..., .fn = "print")
  n <- nrow(x$status); k <- sum(x$status$status == "ok")
  cat(sprintf("<cohort_fit> %s model on %d recording%s (%d fitted%s)\n", x$model, n,
              if (n == 1L) "" else "s", k, if (k < n) sprintf(", %d failed", n - k) else ""))
  if (length(x$design_vars))
    cat("  design:    ", paste(x$design_vars, collapse = ", "), "\n", sep = "")
  p <- x$parameters[x$terms]
  s <- vapply(p, function(v) sprintf("%s (%s)", .fmt_num(mean(v, na.rm = TRUE)),
                                     .fmt_num(stats::sd(v, na.rm = TRUE))), "")
  cat("  mean (SD): ", paste(sprintf("%s %s", names(s), s), collapse = ", "), "\n", sep = "")
  invisible(x)
}

#' @export
as.data.frame.cohort_fit <- function(x, ...) x$parameters

#' @param y Ignored.
#' @param group Name of a design column that defines the groups.
#' @rdname fit_cohort
#' @export
plot.cohort_fit <- function(x, y, group = NULL, ...) {
  g <- if (is.null(group)) NULL else .design_column(x$parameters, group)
  plot_cohort(x$fits, group = g, ...)
}

#' See the parameters of every recording by group
#'
#' Draws one panel per parameter with one point per recording over a box
#' plot of each group, so outliers, overlap and the direction of a group
#' difference can be seen before any test.
#'
#' @param x A [cohort_fit] object, or a data frame with one row per recording.
#' @param group Name of the column that defines the groups (`NULL` for none).
#' @param parameters Parameters to draw (default: all of them).
#' @param ncol Number of panel columns.
#'
#' @returns A `ggplot` object.
#' @seealso [fit_cohort()], [compare_groups()].
#' @examples
#' d <- data.frame(group = rep(c("A", "B"), each = 6),
#'                 phi = c(rnorm(6, -1.5, 0.3), rnorm(6, -3, 0.3)),
#'                 tau = rnorm(12, 6, 0.4))
#' plot_parameters(d, group = "group", parameters = c("phi", "tau"))
#'
#' # Every numeric column, without groups
#' plot_parameters(d[, -1])
#'
#' # Straight from a cohort fit
#' \donttest{
#' post <- subset(sim_cohort, session == "post")
#' cohort <- fit_cohort(post, unique(post[c("id", "group")]), progress = FALSE)
#' plot_parameters(cohort, group = "group", parameters = c("c", "phi"))
#' }
#' @export
plot_parameters <- function(x, group = NULL, parameters = NULL, ncol = NULL) {
  d <- if (inherits(x, "cohort_fit")) x$parameters else x
  if (!is.data.frame(d)) stop("`x` must be a cohort_fit or a data frame.", call. = FALSE)
  if (is.null(parameters))
    parameters <- if (inherits(x, "cohort_fit")) x$terms
                  else setdiff(names(d)[vapply(d, is.numeric, logical(1))], group)
  .check_columns(d, parameters, "parameters")
  if (!all(vapply(d[parameters], is.numeric, logical(1))))
    stop("`parameters` must name numeric columns.", call. = FALSE)
  g <- if (is.null(group)) rep("All", nrow(d)) else as.character(.design_column(d, group))
  long <- data.frame(group = factor(rep(g, length(parameters)), levels = unique(g)),
                     parameter = factor(rep(parameters, each = nrow(d)), levels = parameters),
                     value = unlist(d[parameters], use.names = FALSE))
  long <- long[is.finite(long$value), , drop = FALSE]
  col <- .group_colours(levels(long$group))
  ggplot2::ggplot(long, ggplot2::aes(.data$group, .data$value, colour = .data$group)) +
    ggplot2::geom_boxplot(ggplot2::aes(fill = .data$group), width = 0.5, alpha = 0.12,
                          outlier.shape = NA, linewidth = 0.4) +
    ggplot2::geom_point(position = ggplot2::position_jitter(width = 0.08, height = 0, seed = 1),
                        size = 1.8, alpha = 0.8) +
    ggplot2::facet_wrap(~ parameter, scales = "free_y", ncol = ncol) +
    ggplot2::scale_colour_manual(values = col, guide = "none") +
    ggplot2::scale_fill_manual(values = col, guide = "none") +
    ggplot2::labs(title = sprintf("Parameters of %d recording%s", nrow(d),
                                  if (nrow(d) == 1L) "" else "s"),
                  subtitle = "One point per recording", x = NULL, y = NULL) +
    .cardio_theme()
}

#' Compare model parameters between groups or sessions
#'
#' The second stage of a two-stage analysis. Each parameter of
#' [fit_cohort()] (or each numeric column you name) is regressed on the design
#' with a linear model, or with a linear mixed model when recordings are
#' repeated within participants (pre and post, several sessions). P-values are
#' adjusted across parameters for each term (Holm by default), because the
#' parameters are tested together.
#'
#' @param x A [cohort_fit] object, or a data frame with one row per recording.
#' @param formula One-sided formula with the design, e.g. `~ group`,
#'   `~ group * session` or `~ group + age`.
#' @param random `NULL` for independent recordings (linear model), or a random
#'   effects formula for repeated measures, e.g. `~ 1 | participant`
#'   (fitted with [nlme::lme()] by REML).
#' @param parameters Parameters to compare (default: all of them).
#' @param conf_level Confidence level of the intervals.
#' @param p_adjust Adjustment method passed to [stats::p.adjust()]
#'   (`"none"` to skip).
#'
#' @returns A data frame of class `group_comparison` with one row per
#'   parameter and term: `parameter`, `term`, `estimate`, `std_error`,
#'   `conf_low`, `conf_high`, `df`, `statistic`, `p_value`, `p_adjusted` and
#'   `n`. The fitted models are in `attr(, "models")`. `plot()` draws the
#'   estimates with their intervals.
#'
#' @references
#' Holm, S. (1979). A simple sequentially rejective multiple test procedure.
#' *Scandinavian Journal of Statistics*, 6(2), 65--70.
#' \url{https://www.jstor.org/stable/4615733}
#'
#' Pinheiro, J. C., & Bates, D. M. (2000). *Mixed-effects models in S and
#' S-PLUS*. Springer. \doi{10.1007/b98882}
#'
#' @seealso [fit_cohort()], [plot_parameters()], [fit_mixed_curve()].
#' @examples
#' set.seed(1)
#' d <- data.frame(group = rep(c("Control", "Training"), each = 8),
#'                 phi = c(rnorm(8, -1.5, 0.4), rnorm(8, -3, 0.4)),
#'                 tau = rnorm(16, 6, 0.4))
#' cmp <- compare_groups(d, ~ group, parameters = c("phi", "tau"))
#' cmp
#' plot(cmp)
#'
#' # Repeated measures: two sessions per participant
#' d2 <- data.frame(participant = rep(1:8, 2), session = rep(c("pre", "post"), each = 8),
#'                  phi = c(rnorm(8, -1.5, 0.4), rnorm(8, -2.2, 0.4)))
#' compare_groups(d2, ~ session, random = ~ 1 | participant, parameters = "phi")
#' @aliases group_comparison
#' @export
compare_groups <- function(x, formula = ~ group, random = NULL, parameters = NULL,
                           conf_level = 0.95, p_adjust = "holm") {
  d <- if (inherits(x, "cohort_fit")) x$parameters else x
  if (!is.data.frame(d)) stop("`x` must be a cohort_fit or a data frame.", call. = FALSE)
  if (!inherits(formula, "formula") || length(formula) != 2L)
    stop("`formula` must be one-sided, like `~ group`.", call. = FALSE)
  if (inherits(formula, "formula") && any(grepl("|", deparse(formula), fixed = TRUE)))
    stop(paste("Random effects go in `random`, not in the formula: e.g.",
               "compare_groups(x, ~ group * session, random = ~ 1 | participant)."),
         call. = FALSE)
  if (!is.null(random) && !inherits(random, "formula"))
    stop("`random` must be NULL or a formula such as `~ 1 | participant`.", call. = FALSE)
  .check_scalar(conf_level, "conf_level", 0, 1, lower_open = TRUE, upper_open = TRUE)
  p_adjust <- match.arg(p_adjust, stats::p.adjust.methods)
  vars <- unique(c(all.vars(formula), if (!is.null(random)) all.vars(random)))
  .check_columns(d, vars, "formula")
  if (is.null(parameters))
    parameters <- if (inherits(x, "cohort_fit")) x$terms
                  else setdiff(names(d)[vapply(d, is.numeric, logical(1))], vars)
  if (!length(parameters)) stop("No parameters to compare.", call. = FALSE)
  .check_columns(d, parameters, "parameters")
  if (!all(vapply(d[parameters], is.numeric, logical(1))))
    stop("`parameters` must name numeric columns.", call. = FALSE)
  if (length(intersect(parameters, vars)))
    stop("A parameter cannot also be a design variable.", call. = FALSE)

  a <- (1 - conf_level) / 2
  models <- list()
  rows <- lapply(parameters, function(p) {
    dd <- d[c(p, vars)]
    dd <- dd[stats::complete.cases(dd), , drop = FALSE]
    names(dd)[1] <- ".y"
    f <- stats::update(formula, .y ~ .)
    if (is.null(random)) {
      m <- stats::lm(f, data = dd)
      if (stats::df.residual(m) < 1)
        stop(sprintf("Too few recordings to compare `%s` (%d).", p, nrow(dd)), call. = FALSE)
      ct <- summary(m)$coefficients
      df <- rep(stats::df.residual(m), nrow(ct))
      est <- ct[, 1]; se <- ct[, 2]; tv <- ct[, 3]; pv <- ct[, 4]
    } else {
      m <- tryCatch(nlme::lme(f, random = random, data = dd, method = "REML"),
                    error = function(e) stop(sprintf("The mixed model for `%s` failed: %s",
                                                     p, conditionMessage(e)), call. = FALSE))
      ct <- summary(m)$tTable
      est <- ct[, "Value"]; se <- ct[, "Std.Error"]; df <- ct[, "DF"]
      tv <- ct[, "t-value"]; pv <- ct[, "p-value"]
    }
    models[[p]] <<- m
    q <- stats::qt(1 - a, df)
    data.frame(parameter = p, term = rownames(ct), estimate = unname(est),
               std_error = unname(se), conf_low = unname(est - q * se),
               conf_high = unname(est + q * se), df = unname(df), statistic = unname(tv),
               p_value = unname(pv), n = nrow(dd), stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  out$p_adjusted <- NA_real_
  for (t in setdiff(unique(out$term), "(Intercept)")) {
    i <- out$term == t
    out$p_adjusted[i] <- stats::p.adjust(out$p_value[i], method = p_adjust)
  }
  out <- out[c("parameter", "term", "estimate", "std_error", "conf_low", "conf_high", "df",
               "statistic", "p_value", "p_adjusted", "n")]
  rownames(out) <- NULL
  structure(out, class = c("group_comparison", "data.frame"), models = models,
            formula = formula, random = random, conf_level = conf_level, p_adjust = p_adjust)
}

#' @export
print.group_comparison <- function(x, ...) {
  .check_dots(..., .fn = "print")
  f <- paste(deparse(attr(x, "formula")), collapse = "")
  r <- attr(x, "random")
  cat(sprintf("<group_comparison> %s: value %s%s\n",
              if (is.null(r)) "linear model" else "linear mixed model", f,
              if (is.null(r)) "" else paste0(", random ", paste(deparse(r), collapse = ""))))
  d <- as.data.frame(unclass(x), stringsAsFactors = FALSE)
  d <- d[d$term != "(Intercept)", , drop = FALSE]
  if (!nrow(d)) { cat("  (intercepts only)\n"); return(invisible(x)) }
  show <- data.frame(parameter = d$parameter, term = d$term,
                     estimate = .fmt_num(d$estimate),
                     ci = sprintf("[%s, %s]", .fmt_num(d$conf_low), .fmt_num(d$conf_high)),
                     p = .fmt_p(d$p_value), p_adj = .fmt_p(d$p_adjusted))
  names(show)[4] <- sprintf("%g%% CI", 100 * attr(x, "conf_level"))
  names(show)[6] <- sprintf("p (%s)", attr(x, "p_adjust"))
  print(show, row.names = FALSE, right = FALSE)
  invisible(x)
}

#' @param y Ignored.
#' @param ... Ignored.
#' @param intercept Also draw the intercepts.
#' @rdname compare_groups
#' @export
plot.group_comparison <- function(x, y, ..., intercept = FALSE) {
  .check_dots(..., .fn = "plot")
  d <- as.data.frame(unclass(x), stringsAsFactors = FALSE)
  if (!intercept) d <- d[d$term != "(Intercept)", , drop = FALSE]
  if (!nrow(d)) stop("Nothing to draw: the model has intercepts only.", call. = FALSE)
  col <- cardio_colors()
  d$term <- .pretty_terms(d$term, all.vars(attr(x, "formula")))
  d$term <- factor(d$term, levels = rev(unique(d$term)))
  d$parameter <- factor(d$parameter, levels = unique(d$parameter))
  d$sig <- ifelse(!is.na(d$p_adjusted) & d$p_adjusted < 0.05, "p < 0.05", "p \u2265 0.05")
  ggplot2::ggplot(d, ggplot2::aes(.data$estimate, .data$term)) +
    ggplot2::geom_vline(xintercept = 0, colour = col[["neutral"]], linetype = 2, linewidth = 0.3) +
    ggplot2::geom_errorbar(ggplot2::aes(xmin = .data$conf_low, xmax = .data$conf_high),
                           width = 0.15, orientation = "y", colour = col[["signal"]],
                           linewidth = 0.5) +
    ggplot2::geom_point(ggplot2::aes(fill = .data$sig), shape = 21, size = 2.6,
                        colour = col[["fit"]], stroke = 0.7) +
    ggplot2::scale_fill_manual(values = stats::setNames(c(col[["fit"]], "white"),
                                                         c("p < 0.05", "p \u2265 0.05")),
                               name = sprintf("Adjusted (%s)", attr(x, "p_adjust")),
                               drop = FALSE) +
    ggplot2::facet_wrap(~ parameter, scales = "free_x") +
    ggplot2::scale_x_continuous(n.breaks = 4) +
    ggplot2::labs(title = "Differences in model parameters",
                  subtitle = sprintf("Estimate and %g%% confidence interval",
                                     100 * attr(x, "conf_level")),
                  x = "Estimate", y = NULL) +
    .cardio_theme()
}

#' One-stage mixed model of the dual-logistic curve
#'
#' Fits the dual-logistic model to all recordings at once as a nonlinear
#' mixed-effects model (Lindstrom and Bates, 1990). Every parameter can depend
#' on the design (`fixed`), and recordings differ from the group curve
#' through random effects that are shrunk towards it (partial pooling). This
#' borrows strength across participants, so short or noisy recordings do not
#' pull the group estimates as much as in a two-stage analysis.
#'
#' Beats are averaged in bins of `bin` seconds, which keeps the fit fast and
#' reduces the serial correlation of beat-to-beat data. Starting values come
#' from per-recording fits ([fit_cohort()]). If the full random-effects
#' structure does not converge, simpler ones are tried in turn (random
#' effects on `alpha`, `beta`, `c` and `tau`, then on `alpha` and `beta`),
#' and the one used is reported.
#'
#' Confidence intervals and p-values of the fixed effects use a t
#' distribution with the number of clusters minus the number of fixed effects
#' per parameter as degrees of freedom, a conservative choice for terms that
#' vary between participants.
#'
#' @inheritParams fit_cohort
#' @param fixed One-sided formula for the fixed effects of every parameter,
#'   e.g. `~ group` (`~ 1` for one curve for everyone).
#' @param random Parameters with random effects (default: all seven).
#' @param cluster Design column that identifies the units that share random
#'   effects: the recording (`id`, default) or the participant when each
#'   participant has several recordings.
#' @param bin Width of the averaging bins in seconds (`0` uses every beat).
#' @param control List passed to [nlme::nlmeControl()].
#'
#' @returns An object of class `mixed_curve`: a list with `model` (the
#'   [nlme::nlme()] fit), `data` (the binned data, time in minutes), `design`,
#'   `fixed`, `random` (the random effects used), `cluster`, `n_clusters` and
#'   `starts` (the per-recording fit). It has methods for [tidy_fit()],
#'   `coef()`, `predict()`, `logLik()`, `print()` and `plot()`.
#'
#' @references
#' Lindstrom, M. J., & Bates, D. M. (1990). Nonlinear mixed effects models for
#' repeated measures data. *Biometrics*, 46(3), 673--687.
#' \doi{10.2307/2532087}
#'
#' Castillo-Aguilar, M., et al. (2025). Enhancing cardiovascular monitoring: a
#' non-linear model for characterizing RR interval fluctuations in exercise and
#' recovery. *Scientific Reports*, 15, 8628. \doi{10.1038/s41598-025-93654-6}
#'
#' @seealso [fit_cohort()] and [compare_groups()] for the two-stage analysis.
#' @examples
#' \donttest{
#' # Post-training recordings of the example study
#' post <- subset(sim_cohort, session == "post")
#' mm <- fit_mixed_curve(post, unique(post[c("id", "group")]), ~ group,
#'                       progress = FALSE)
#' mm
#' plot(mm)
#' }
#' @aliases mixed_curve
#' @export
fit_mixed_curve <- function(x, design = NULL, fixed = ~ 1,
                            random = c("alpha", "beta", "c", "lambda", "phi", "tau", "delta"),
                            cluster = "id", bin = 5, id = "id",
                            pattern = "\\.(txt|csv|tsv|dat|rr|hrm|xlsx?|gz|fit|edf|bdf)$",
                            recursive = FALSE, read_args = list(), clean = TRUE,
                            clean_args = list(), control = list(), workers = 1L,
                            progress = interactive()) {
  if (!inherits(fixed, "formula") || length(fixed) != 2L)
    stop("`fixed` must be one-sided, like `~ group`.", call. = FALSE)
  if (!is.character(random) || !length(random) || !all(random %in% .dl_names))
    stop(sprintf("`random` must name parameters of the model: %s.",
                 paste(.dl_names, collapse = ", ")), call. = FALSE)
  .check_scalar(bin, "bin", lower = 0)
  if (!is.list(control)) stop("`control` must be a list.", call. = FALSE)

  st <- suppressWarnings(fit_cohort(x, design, model = "dual-logistic", id = id,
                                    pattern = pattern, recursive = recursive,
                                    read_args = read_args, clean = clean,
                                    clean_args = clean_args, workers = workers,
                                    progress = progress))
  vars <- all.vars(fixed)
  if (length(vars)) .check_columns(st$parameters, vars, "fixed")
  if (!identical(cluster, id)) .check_columns(st$parameters, cluster, "cluster")
  items <- .cohort_inputs(x, id, pattern, recursive)
  ids <- st$parameters[[id]]
  if (length(ids) < 3L) stop("At least 3 recordings must be fitted for a mixed model.",
                             call. = FALSE)

  d <- do.call(rbind, lapply(ids, function(i) {
    f <- st$fits[[i]]$data
    t <- f$time; y <- f$RRi
    if (bin > 0) {
      b <- floor(t * 60 / bin)
      t <- as.numeric(tapply(t, b, mean)); y <- as.numeric(tapply(y, b, mean))
    }
    data.frame(.id = i, time = t, RRi = y, stringsAsFactors = FALSE)
  }))
  des <- st$parameters[c(id, setdiff(st$design_vars, id))]
  d <- cbind(d, des[match(d$.id, des[[id]]), setdiff(names(des), id), drop = FALSE])
  d$.cluster <- factor(if (identical(cluster, id)) d$.id else d[[cluster]])
  for (v in vars) if (is.character(d[[v]])) d[[v]] <- factor(d[[v]], levels = unique(d[[v]]))
  rownames(d) <- NULL

  mm <- stats::model.matrix(fixed, d)
  k <- ncol(mm)
  start <- vapply(st$parameters[.dl_names], stats::median, numeric(1), na.rm = TRUE)
  start <- as.vector(rbind(start, matrix(0, k - 1L, length(start))))
  fixed_list <- list(stats::as.formula(paste(paste(.dl_names, collapse = " + "), "~",
                                             paste(deparse(fixed[[2]]), collapse = ""))))
  ctrl <- utils::modifyList(list(maxIter = 200, msMaxIter = 200, pnlsMaxIter = 20,
                                 returnObject = TRUE), control)
  tries <- unique(list(random, intersect(c("alpha", "beta", "c", "tau"), random),
                       intersect(c("alpha", "beta"), random)))
  tries <- tries[lengths(tries) > 0]
  fit <- NULL; used <- NULL; errs <- character()
  # written out, because nlme evaluates the model outside this namespace
  form <- RRi ~ alpha + beta / (1 + exp(lambda * (time - tau))) -
    c * beta / (1 + exp(phi * (time - tau - delta)))
  nl_control <- do.call(nlme::nlmeControl, ctrl)
  fit_one <- function(rf) nlme::nlme(form, data = d, fixed = fixed_list,
                                     random = nlme::pdDiag(rf), groups = ~ .cluster,
                                     start = start, control = nl_control)
  for (r in tries) {
    rf <- stats::as.formula(paste(paste(r, collapse = " + "), "~ 1"))
    fit <- tryCatch(suppressWarnings(fit_one(rf)),
      error = function(e) { errs <<- c(errs, conditionMessage(e)); NULL })
    if (!is.null(fit) && all(is.finite(nlme::fixef(fit)))) {
      used <- r
      # store values, not local names, so predict() works later
      fit$call$model <- form
      fit$call$fixed <- fixed_list[[1]]
      fit$call$random <- rf
      fit$call$start <- NULL
      fit$call$control <- NULL
      fit$call$data <- NULL
      break
    }
    fit <- NULL
  }
  if (is.null(fit))
    stop("The mixed model did not converge: ", errs[length(errs)], call. = FALSE)
  structure(list(model = fit, data = d, design = des, fixed = fixed, random = used,
                 cluster = cluster, id = id, n_clusters = nlevels(d$.cluster), k = k,
                 bin = bin, starts = st, time_unit = "min"),
            class = "mixed_curve")
}

#' @rdname fit_mixed_curve
#' @param object,x A `mixed_curve` object.
#' @param conf_level Confidence level.
#' @export
tidy_fit.mixed_curve <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  tt <- summary(x$model)$tTable
  df <- max(x$n_clusters - x$k, 1)
  est <- tt[, "Value"]; se <- tt[, "Std.Error"]
  q <- stats::qt(1 - (1 - conf_level) / 2, df)
  tv <- est / se
  nm <- rownames(tt)
  data.frame(term = nm, estimate = unname(est), std_error = unname(se),
             conf_low = unname(est - q * se), conf_high = unname(est + q * se),
             df = df, statistic = unname(tv), p_value = unname(2 * stats::pt(-abs(tv), df)),
             stringsAsFactors = FALSE)
}

#' @rdname fit_mixed_curve
#' @export
coef.mixed_curve <- function(object, ...) nlme::fixef(object$model)

#' @rdname fit_mixed_curve
#' @export
logLik.mixed_curve <- function(object, ...) stats::logLik(object$model)

#' @rdname fit_mixed_curve
#' @param newdata Data frame with `time` (minutes) and the design variables.
#'   `NULL` returns the fitted values.
#' @param level `0` for the population (group) curve, `1` for each cluster's
#'   own curve.
#' @export
predict.mixed_curve <- function(object, newdata = NULL, level = 0, ...) {
  if (!level %in% c(0, 1)) stop("`level` must be 0 or 1.", call. = FALSE)
  if (is.null(newdata)) return(as.numeric(stats::fitted(object$model, level = level)))
  if (!is.data.frame(newdata) || is.null(newdata$time))
    stop("`newdata` must be a data frame with a `time` column.", call. = FALSE)
  for (v in all.vars(object$fixed)) {
    if (is.null(newdata[[v]])) stop(sprintf("`newdata` needs the column `%s`.", v), call. = FALSE)
    if (is.factor(object$data[[v]]))
      newdata[[v]] <- factor(newdata[[v]], levels = levels(object$data[[v]]))
  }
  if (level == 1) {
    if (is.null(newdata$.cluster)) stop("For `level = 1`, `newdata` needs `.cluster`.",
                                        call. = FALSE)
    newdata$.cluster <- factor(newdata$.cluster, levels = levels(object$data$.cluster))
  }
  as.numeric(stats::predict(object$model, newdata = newdata, level = level))
}

#' @export
print.mixed_curve <- function(x, ...) {
  .check_dots(..., .fn = "print")
  f <- paste(deparse(x$fixed), collapse = "")
  cat(sprintf("<mixed_curve> dual-logistic mixed model, %d %s%s\n", x$n_clusters,
              if (identical(x$cluster, x$id)) "recordings" else paste0(x$cluster, "s"),
              if (f == "~1") "" else paste0(", fixed ", f)))
  cat("  random effects on: ", paste(x$random, collapse = ", "), "\n", sep = "")
  cat(sprintf("  %d %s, residual SD %s ms\n", nrow(x$data),
              if (x$bin > 0) sprintf("bins of %s s", format(x$bin)) else "beats",
              .fmt_num(x$model$sigma)))
  t <- tidy_fit(x)
  show <- data.frame(term = t$term, estimate = .fmt_num(t$estimate),
                     ci = sprintf("[%s, %s]", .fmt_num(t$conf_low), .fmt_num(t$conf_high)),
                     p = .fmt_p(t$p_value))
  names(show)[3] <- "95% CI"
  print(show, row.names = FALSE, right = FALSE)
  invisible(x)
}

#' @rdname fit_mixed_curve
#' @param points Draw the binned data of each recording.
#' @export
plot.mixed_curve <- function(x, y, ..., points = TRUE) {
  .check_dots(..., .fn = "plot")
  d <- x$data
  vars <- all.vars(x$fixed)
  combos <- if (length(vars)) unique(d[vars]) else data.frame(.all = 1)
  grid <- seq(min(d$time), max(d$time), length.out = 300)
  pop <- do.call(rbind, lapply(seq_len(nrow(combos)), function(i) {
    nd <- data.frame(time = grid, combos[rep(i, length(grid)), , drop = FALSE])
    names(nd)[-1] <- names(combos)
    data.frame(time = grid, value = predict.mixed_curve(x, nd),
               group = if (length(vars)) do.call(paste, c(unname(as.list(combos[i, vars, drop = FALSE])),
                                                          sep = " \u00b7 ")) else "All")
  }))
  d$group <- if (length(vars)) do.call(paste, c(unname(as.list(d[vars])), sep = " \u00b7 ")) else "All"
  groups <- unique(pop$group)
  col <- .group_colours(groups)
  p <- ggplot2::ggplot()
  if (points)
    p <- p + ggplot2::geom_line(data = d, ggplot2::aes(.data$time, .data$RRi, group = .data$.id,
                                                       colour = .data$group),
                                linewidth = 0.25, alpha = 0.35)
  p + ggplot2::geom_line(data = pop, ggplot2::aes(.data$time, .data$value, colour = .data$group),
                         linewidth = 1) +
    ggplot2::scale_colour_manual(values = col, name = NULL,
                                 guide = if (length(groups) > 1L) "legend" else "none") +
    ggplot2::labs(title = "Dual-logistic mixed model",
                  subtitle = sprintf("Population curve%s over %d recordings",
                                     if (length(groups) > 1L) "s by group" else "",
                                     length(unique(d$.id))),
                  x = "Time (min)", y = "RR interval (ms)") +
    .cardio_theme()
}

# Internal ----------------------------------------------------------------------

.cohort_model <- function(model) {
  if (is.function(model)) return(list(fun = model, label = "custom"))
  if (!is.character(model) || length(model) != 1L)
    stop("`model` must be a model name or a function.", call. = FALSE)
  switch(model,
         "dual-logistic" = list(fun = estimate_RRi_curve, label = "dual-logistic"),
         "band" = list(fun = fit_band, label = "BAND"),
         "hrr" = list(fun = fit_hrr, label = "heart rate recovery"),
         stop("`model` must be \"dual-logistic\", \"band\", \"hrr\" or a function.",
              call. = FALSE))
}

.cohort_inputs <- function(x, id, pattern, recursive) {
  if (is.data.frame(x) && !inherits(x, "rri")) {
    if (!id %in% names(x))
      stop(sprintf("`x` has no `%s` column; set `id` to the column that names each recording.",
                   id), call. = FALSE)
    parts <- split(x[setdiff(names(x), id)], as.character(x[[id]]), drop = TRUE)
    return(parts[unique(as.character(x[[id]]))])
  }
  items <- .batch_items(x, pattern, recursive)
  if (!length(items)) stop("No recordings found.", call. = FALSE)
  items
}

.cohort_design <- function(design, ids, id) {
  if (is.null(design)) return(stats::setNames(data.frame(ids, stringsAsFactors = FALSE), id))
  if (!is.data.frame(design)) stop("`design` must be a data frame.", call. = FALSE)
  if (!id %in% names(design))
    stop(sprintf("`design` has no `%s` column with the recording names.", id), call. = FALSE)
  design[[id]] <- as.character(design[[id]])
  if (anyDuplicated(design[[id]]))
    stop("`design` has repeated ids; give one row per recording.", call. = FALSE)
  miss <- setdiff(ids, design[[id]])
  if (length(miss))
    stop(sprintf("`design` has no row for: %s.", paste(utils::head(miss, 5), collapse = ", ")),
         call. = FALSE)
  design <- design[match(ids, design[[id]]), , drop = FALSE]
  rownames(design) <- NULL
  design
}

.design_column <- function(d, name) {
  if (!is.character(name) || length(name) != 1L || !name %in% names(d))
    stop(sprintf("`group` must name a column (`%s` was not found).", paste(name, collapse = " ")),
         call. = FALSE)
  d[[name]]
}

#' Turn model terms such as "groupTraining" into "group: Training".
#' @noRd
.pretty_terms <- function(terms, vars) {
  vars <- vars[order(-nchar(vars))]
  vapply(strsplit(terms, ":", fixed = TRUE), function(parts) {
    parts <- vapply(parts, function(t) {
      for (v in vars) if (startsWith(t, v) && nchar(t) > nchar(v))
        return(paste0(v, ": ", substring(t, nchar(v) + 1L)))
      t
    }, "")
    paste(parts, collapse = " \u00d7 ")
  }, "")
}

.check_columns <- function(d, cols, what) {
  miss <- setdiff(cols, names(d))
  if (length(miss))
    stop(sprintf("Unknown column(s) in `%s`: %s.", what, paste(miss, collapse = ", ")),
         call. = FALSE)
}

.fmt_num <- function(v) {
  out <- formatC(signif(v, 3), format = "fg", digits = 3, flag = "#")
  out <- sub("\\.$", "", trimws(out))
  out[!is.finite(v)] <- "NA"
  out
}

.fmt_p <- function(p) {
  out <- ifelse(p < 0.001, "<0.001", formatC(p, format = "f", digits = 3))
  out[is.na(p)] <- ""
  out
}
