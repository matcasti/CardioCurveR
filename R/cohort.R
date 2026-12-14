#' Average curves across recordings and groups
#'
#' Puts many recordings (or fitted curves) on a common time grid and averages
#' them, per group if you give one, with a confidence interval for the mean.
#' [plot_cohort()] draws the result; `cohort_summary()` returns it as a table,
#' for your own plots or statistics.
#'
#' Each recording is reduced to the mean of its beats in each grid step, which
#' also smooths beat-to-beat variability; a fitted model contributes its
#' fitted curve at each grid time. Grid steps with fewer than two recordings
#' get no interval.
#'
#' @param x One of:
#'   * a list of recordings ([rri] objects, data frames or numeric vectors of
#'     RR intervals) and/or fitted models with a `predict()` method (such as
#'     [estimate_RRi_curve()] and [fit_band()] fits); names are used as ids;
#'   * a data frame in long format with columns `time`, `RRi` and the column
#'     named by `id`.
#' @param group Groups: for a list, a vector with one value per element; for
#'   a data frame, the name of a column. `NULL` (default) pools everything.
#' @param id For a data frame, the name of the column that identifies each
#'   recording (default `"id"`).
#' @param y Summarise RR intervals (`"rr"`, ms) or heart rate (`"hr"`, bpm).
#' @param step Width of the time grid, in the time unit of the data. `NULL`
#'   (default) uses 1/150 of the common time range.
#' @param conf_level Confidence level of the interval for the mean (default 0.95).
#'
#' @returns `cohort_summary()` returns a list with `curves` (one row per
#'   recording and grid time: `id`, `group`, `time`, `value`) and `summary`
#'   (one row per group and grid time: `n`, `mean`, `sd`, `lower`, `upper`).
#'   `plot_cohort()` returns a `ggplot` object.
#'
#' @seealso [rri_batch()] to read a folder of recordings, [theme_cardio()].
#'
#' @examples
#' # eight simulated participants; the trained group recovers faster
#' set.seed(1)
#' grp <- rep(c("Control", "Training"), each = 4)
#' recs <- lapply(grp, function(g) {
#'   p <- c(alpha = rnorm(1, 820, 30), beta = rnorm(1, -330, 25), c = 0.85,
#'          lambda = -3, phi = if (g == "Training") -3 else -1.2, tau = 6, delta = 3)
#'   simulate_rri(duration = 15, params = p, artifacts = 0)
#' })
#' names(recs) <- paste0("S", 1:8)
#'
#' plot_cohort(recs, group = grp)
#' plot_cohort(recs, group = grp, y = "hr", individual = FALSE)
#'
#' s <- cohort_summary(recs, group = grp)
#' head(s$summary)
#'
#' @export
cohort_summary <- function(x, group = NULL, id = "id", y = c("rr", "hr"), step = NULL,
                           conf_level = 0.95) {
  y <- match.arg(y)
  .check_scalar(conf_level, "conf_level", lower = 0, upper = 1, lower_open = TRUE,
                upper_open = TRUE)
  if (!is.null(step)) .check_scalar(step, "step", lower = 0, lower_open = TRUE)
  items <- .cohort_items(x, group, id)
  n_items <- length(items$x)
  if (n_items < 1L) stop("`x` has no recordings.", call. = FALSE)

  # time range of each item (fits: their data)
  rng <- lapply(items$x, .cohort_range)
  lo <- min(vapply(rng, `[`, 0, 1)); hi <- max(vapply(rng, `[`, 0, 2))
  if (!is.finite(lo) || !is.finite(hi) || hi <= lo)
    stop("The recordings have no usable time range.", call. = FALSE)
  step <- step %||% ((hi - lo) / 150)
  grid <- seq(lo, hi, by = step)
  if (length(grid) < 2L) stop("`step` is too large for the time range of the recordings.",
                              call. = FALSE)

  curves <- lapply(seq_len(n_items), function(i) {
    v <- .cohort_curve(items$x[[i]], grid, step)
    if (y == "hr") v <- 60000 / v
    data.frame(id = unname(items$id[i]), group = unname(items$group[i]), time = grid,
               value = v, row.names = NULL)
  })
  curves <- do.call(rbind, curves)
  curves <- curves[is.finite(curves$value), , drop = FALSE]
  rownames(curves) <- NULL

  key <- interaction(curves$group, curves$time, drop = TRUE, lex.order = TRUE)
  summ <- lapply(split(curves, key), function(d) {
    n <- nrow(d); m <- mean(d$value); s <- if (n > 1L) stats::sd(d$value) else NA_real_
    h <- if (n > 1L) stats::qt((1 + conf_level) / 2, n - 1L) * s / sqrt(n) else NA_real_
    data.frame(group = d$group[1], time = d$time[1], n = n, mean = m, sd = s,
               lower = m - h, upper = m + h)
  })
  summ <- do.call(rbind, summ)
  summ <- summ[order(summ$group, summ$time), , drop = FALSE]
  rownames(summ) <- NULL
  structure(list(curves = curves, summary = summ, y = y, time_unit = items$unit,
                 conf_level = conf_level), class = "cohort_summary")
}

#' @rdname cohort_summary
#' @param individual Draw each recording as a thin line (default `TRUE`).
#' @param ... Arguments passed from `plot_cohort()` to `cohort_summary()`.
#' @export
plot_cohort <- function(x, group = NULL, ..., individual = TRUE) {
  .check_flag(individual, "individual")
  s <- if (inherits(x, "cohort_summary")) x else cohort_summary(x, group = group, ...)
  col <- cardio_colors()
  groups <- unique(s$summary$group)
  pooled <- length(groups) == 1L && identical(groups, "All")
  p <- ggplot2::ggplot()
  if (individual && pooled)
    p <- p + ggplot2::geom_line(data = s$curves,
                                ggplot2::aes(.data$time, .data$value, group = .data$id),
                                colour = col[["signal"]], linewidth = 0.25, alpha = 0.45)
  if (individual && !pooled)
    p <- p + ggplot2::geom_line(data = s$curves,
                                ggplot2::aes(.data$time, .data$value, group = .data$id,
                                             colour = .data$group),
                                linewidth = 0.25, alpha = 0.35)
  ribbon <- s$summary[is.finite(s$summary$lower), , drop = FALSE]
  if (pooled) {
    p <- p +
      ggplot2::geom_ribbon(data = ribbon, ggplot2::aes(.data$time, ymin = .data$lower,
                           ymax = .data$upper), fill = col[["band"]], alpha = 0.5) +
      ggplot2::geom_line(data = s$summary, ggplot2::aes(.data$time, .data$mean),
                         colour = col[["fit"]], linewidth = 0.9)
  } else {
    p <- p +
      ggplot2::geom_ribbon(data = ribbon, ggplot2::aes(.data$time, ymin = .data$lower,
                           ymax = .data$upper, fill = .data$group), alpha = 0.2) +
      ggplot2::geom_line(data = s$summary, ggplot2::aes(.data$time, .data$mean,
                         colour = .data$group), linewidth = 0.9) +
      ggplot2::scale_colour_manual(values = .group_colours(groups), name = NULL) +
      ggplot2::scale_fill_manual(values = .group_colours(groups), name = NULL)
  }
  n_rec <- length(unique(s$curves$id))
  p + ggplot2::labs(
    title = sprintf("%s across %d recording%s", if (s$y == "hr") "Heart rate" else "RR intervals",
                    n_rec, if (n_rec == 1L) "" else "s"),
    subtitle = sprintf("Mean and %g%% confidence interval", 100 * s$conf_level),
    x = if (is.null(s$time_unit)) "Time" else sprintf("Time (%s)", s$time_unit),
    y = if (s$y == "hr") "Heart rate (bpm)" else "RR interval (ms)") +
    .cardio_theme()
}

#' Colours for groups: the package palette first, then a colour-blind safe set.
#' @noRd
.group_colours <- function(groups) {
  col <- cardio_colors()
  base <- c(col[["fit"]], col[["sympathetic"]], col[["lf"]], "#009E73", "#CC79A7",
            "#56B4E9", "#F0E442", "grey30")
  stats::setNames(rep_len(base, length(groups)), groups)
}

#' Split the input of cohort_summary() into items, ids, groups and a time unit.
#' @noRd
.cohort_items <- function(x, group, id) {
  if (is.data.frame(x) && !inherits(x, "rri")) {
    if (!is.character(id) || length(id) != 1L || !id %in% names(x))
      stop(sprintf("`x` has no `%s` column; set `id` to the column that names each recording.",
                   id), call. = FALSE)
    if (!is.null(group) && (!is.character(group) || length(group) != 1L || !group %in% names(x)))
      stop("For a data frame, `group` must name one of its columns.", call. = FALSE)
    parts <- split(x, x[[id]], drop = TRUE)
    grp <- if (is.null(group)) rep("All", length(parts))
           else vapply(parts, function(d) as.character(d[[group]][1]), "", USE.NAMES = FALSE)
    xs <- lapply(parts, function(d) d[, setdiff(names(d), c(id, group)), drop = FALSE])
    return(list(x = xs, id = names(parts), group = grp, unit = NULL))
  }
  if (inherits(x, "rri") || !is.list(x))
    stop("`x` must be a list of recordings or fits, or a data frame with an id column.",
         call. = FALSE)
  n <- length(x)
  ids <- names(x) %||% rep("", n)
  ids[!nzchar(ids)] <- paste0("rec", which(!nzchar(ids)))
  if (anyDuplicated(ids)) stop("Recordings must have unique names.", call. = FALSE)
  if (is.null(group)) {
    grp <- rep("All", n)
  } else {
    if (length(group) != n)
      stop(sprintf("`group` must have one value per recording (%d), not %d.", n, length(group)),
           call. = FALSE)
    grp <- as.character(group)
    if (anyNA(grp)) stop("`group` has missing values.", call. = FALSE)
  }
  xs <- lapply(x, function(e) if (.is_fit(e)) e else .as_rri_input(e))
  units <- unique(unlist(lapply(xs, function(e)
    if (inherits(e, "rri")) attr(e, "time_unit") else e$time_unit %||% e$settings$time_unit)))
  if (length(units) > 1L)
    stop("Recordings use different time units (", paste(units, collapse = ", "),
         "); convert them first.", call. = FALSE)
  list(x = xs, id = ids, group = grp, unit = if (length(units)) units else NULL)
}

#' A fitted model with a predict() method and the data it was fitted to.
#' @noRd
.is_fit <- function(e) {
  is.list(e) && !is.data.frame(e) && is.data.frame(e$data) && "time" %in% names(e$data) &&
    !is.null(utils::getS3method("predict", class(e)[1], optional = TRUE))
}

.cohort_range <- function(e) {
  t <- if (.is_fit(e)) e$data$time else e$time
  range(t[is.finite(t)])
}

#' Mean of the beats in each grid step, or the fitted curve at grid times.
#' @noRd
.cohort_curve <- function(e, grid, step) {
  if (.is_fit(e)) {
    v <- as.numeric(stats::predict(e, newdata = grid))
    r <- range(e$data$time)
    v[grid < r[1] - step / 2 | grid > r[2] + step / 2] <- NA_real_
    return(v)
  }
  ok <- is.finite(e$RRi) & is.finite(e$time)
  bin <- findInterval(e$time[ok], grid - step / 2)
  m <- tapply(e$RRi[ok], bin, mean)
  v <- rep(NA_real_, length(grid))
  idx <- as.integer(names(m))
  keep <- idx >= 1L & idx <= length(grid)
  v[idx[keep]] <- as.numeric(m)[keep]
  v
}
