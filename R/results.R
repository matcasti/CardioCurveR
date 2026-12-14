# Methods that give every result the same reach: print, plot, a tidy table and a
# sentence for methods_text(). See vignettes/articles/style-guide.Rmd.

# HRV tables -------------------------------------------------------------------

#' Mark a data frame of HRV metrics.
#' @noRd
.as_hrv <- function(x, cls = "rri_hrv", ...) {
  extra <- list(...)
  for (nm in names(extra)) attr(x, nm) <- extra[[nm]]
  class(x) <- unique(c(cls, "rri_hrv", "data.frame"))
  x
}

#' Plot HRV metrics
#'
#' Draws the result of [hrv_metrics()] or [hrv_windowed()]. A table from
#' `hrv_metrics()` is drawn as one panel per metric, with one point per row
#' (per phase or group when `by` was used). A table from `hrv_windowed()` is
#' drawn as one line per metric over time.
#'
#' @param x A table from [hrv_metrics()] or [hrv_windowed()].
#' @param metrics Columns to draw. By default the mean heart rate, RMSSD,
#'   SDNN, the LF/HF ratio and SD1, those of them that were computed.
#' @param ... Not used.
#'
#' @returns A ggplot object.
#'
#' @seealso [hrv_metrics()], [hrv_windowed()].
#'
#' @examples
#' rr <- clean_rri(sim_RRi$RRi_simulated)
#' phases <- segment_rri(rr, breaks = c(0, 300, 600, Inf),
#'                       labels = c("rest", "exercise", "recovery"))
#' plot(hrv_metrics(phases, domains = "time", by = "segment"))
#'
#' # Over time, in two-minute windows
#' w <- hrv_windowed(rr, window = 120, step = 60, domains = "time")
#' plot(w, metrics = c("mean_hr", "rmssd"))
#' @name plot.rri_hrv
#' @export
plot.rri_hrv <- function(x, metrics = NULL, ...) {
  .check_dots(..., .fn = "plot")
  metrics <- .hrv_plot_metrics(x, metrics)
  key <- names(x)[1]
  lab <- if (!is.numeric(x[[key]])) {
    v <- x[[key]]
    if (is.factor(v)) v else factor(v, levels = unique(v))
  } else factor(if (nrow(x) == 1L) "recording" else as.character(seq_len(nrow(x))))
  long <- do.call(rbind, lapply(metrics, function(m)
    data.frame(row = lab, metric = .hrv_label(m), value = as.numeric(x[[m]]))))
  long$metric <- factor(long$metric, levels = unique(long$metric))
  col <- cardio_colors()
  p <- ggplot2::ggplot(long, ggplot2::aes(.data$row, .data$value)) +
    ggplot2::geom_segment(ggplot2::aes(xend = .data$row, y = 0, yend = .data$value),
                          colour = "grey80", linewidth = 0.6,
                          na.rm = TRUE) +
    ggplot2::geom_point(colour = col[["fit"]], size = 2.6, na.rm = TRUE) +
    ggplot2::facet_wrap(~ metric, scales = "free_y") +
    ggplot2::labs(x = if (!is.numeric(x[[key]])) key else NULL, y = NULL,
                  title = "Heart rate variability") +
    .cardio_theme()
  .draw(p)
}

#' @rdname plot.rri_hrv
#' @export
plot.rri_hrv_windowed <- function(x, metrics = NULL, ...) {
  .check_dots(..., .fn = "plot")
  metrics <- .hrv_plot_metrics(x, metrics)
  long <- do.call(rbind, lapply(metrics, function(m)
    data.frame(mid = x$mid, metric = .hrv_label(m), value = as.numeric(x[[m]]))))
  long$metric <- factor(long$metric, levels = unique(long$metric))
  unit <- attr(x, "time_unit") %||% "s"
  col <- cardio_colors()
  p <- ggplot2::ggplot(long, ggplot2::aes(.data$mid, .data$value)) +
    ggplot2::geom_line(colour = col[["fit"]], linewidth = 0.7, na.rm = TRUE) +
    ggplot2::geom_point(colour = col[["fit"]], size = 1.2, na.rm = TRUE) +
    ggplot2::facet_wrap(~ metric, scales = "free_y", ncol = 1) +
    ggplot2::labs(x = sprintf("Time (%s), window centre", unit), y = NULL,
                  title = "Heart rate variability over time",
                  subtitle = sprintf("Windows of %s s every %s s",
                                     format(attr(x, "window") %||% NA),
                                     format(attr(x, "step") %||% NA))) +
    .cardio_theme()
  .draw(p)
}

.hrv_plot_metrics <- function(x, metrics) {
  if (is.null(metrics)) {
    metrics <- intersect(c("mean_hr", "rmssd", "sdnn", "lf_hf", "sd1"), names(x))
    if (!length(metrics)) metrics <- setdiff(names(x)[vapply(x, is.numeric, logical(1))],
                                             c("start", "end", "mid", "n_beats"))[1:2]
  }
  if (!is.character(metrics) || !length(metrics) || !all(metrics %in% names(x)))
    stop(sprintf("`metrics` must be columns of `x`, such as %s.",
                 paste(utils::head(setdiff(names(x), c("start", "end", "mid")), 6),
                       collapse = ", ")), call. = FALSE)
  metrics[!is.na(metrics)]
}

.hrv_label <- function(m) {
  lab <- c(mean_hr = "Mean HR (bpm)", rmssd = "RMSSD (ms)", sdnn = "SDNN (ms)",
           lf_hf = "LF/HF", sd1 = "SD1 (ms)", sd2 = "SD2 (ms)", hf_power = "HF power (ms\u00b2)",
           lf_power = "LF power (ms\u00b2)", hf_nu = "HF (n.u.)", lf_nu = "LF (n.u.)",
           pnn50 = "pNN50 (%)", mean_rr = "Mean RR (ms)", sampen = "Sample entropy",
           dfa_alpha1 = "DFA \u03b11", dfa_alpha2 = "DFA \u03b12")
  ifelse(m %in% names(lab), lab[m], m)
}

# Quality checks ---------------------------------------------------------------

#' Plot quality checks
#'
#' Draws the result of [quality_rri()]: the share of beats flagged as
#' artifacts against the length of each recording, with the limits as dashed
#' lines, so that the recordings that fail stand out.
#'
#' @param x A table from [quality_rri()], one row or many (for example from
#'   [rri_batch()] with `fun = quality_rri`).
#' @param ... Not used.
#'
#' @returns A ggplot object.
#'
#' @examples
#' q <- do.call(rbind, lapply(1:6, function(i)
#'   quality_rri(simulate_rri(duration = 3 + 2 * i, artifacts = 0.01 * i, seed = i))))
#' plot(q)
#' @export
plot.rri_quality <- function(x, ...) {
  .check_dots(..., .fn = "plot")
  lim <- attr(x, "limits")
  d <- as.data.frame(unclass(x)[c("duration_s", "artifact_pct", "ok")])
  d$label <- if ("id" %in% names(x)) x$id else if ("file" %in% names(x)) basename(x$file) else
    as.character(seq_len(nrow(d)))
  d$status <- factor(ifelse(d$ok, "Accepted", "Rejected"), levels = c("Accepted", "Rejected"))
  col <- cardio_colors()
  p <- ggplot2::ggplot(d, ggplot2::aes(.data$duration_s / 60, .data$artifact_pct)) +
    ggplot2::geom_point(ggplot2::aes(colour = .data$status), size = 2.6) +
    ggplot2::scale_colour_manual(values = c(Accepted = col[["fit"]], Rejected = col[["artifact"]]),
                                 drop = FALSE, name = NULL) +
    ggplot2::labs(x = "Duration (min)", y = "Beats flagged as artifacts (%)",
                  title = "Recording quality",
                  subtitle = sprintf("%d of %d recordings accepted", sum(d$ok), nrow(d))) +
    .cardio_theme()
  if (nrow(d) <= 20L)
    p <- p + ggplot2::geom_text(ggplot2::aes(label = .data$label), vjust = -0.9, size = 3,
                                colour = col[["neutral"]])
  if (!is.null(lim))
    p <- p + ggplot2::geom_vline(xintercept = lim$min_duration / 60, linetype = 2,
                                 colour = "grey60") +
      ggplot2::geom_hline(yintercept = 100 * lim$max_artifacts, linetype = 2, colour = "grey60")
  .draw(p)
}

# Wavelet spectrum -------------------------------------------------------------

#' @rdname cwt_rri
#' @param x An `rri_cwt` object.
#' @param bands For `tidy_fit()`, frequency bands from [hrv_bands()].
#' @param ... Not used.
#' @export
print.rri_cwt <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat(sprintf("<rri_cwt> Morlet wavelet spectrum of %s: %d frequencies (%.3g to %.3g Hz) x %d times (%.0f s)\n",
              if (identical(x$signal, "hr")) "heart rate" else "RR intervals", length(x$freq),
              min(x$freq), max(x$freq), length(x$time), diff(range(x$time))))
  cat("  Use plot() for the scalogram and tidy_fit() for band power over time.\n")
  invisible(x)
}

#' @rdname cwt_rri
#' @param conf_level Not used; kept for the shape of [tidy_fit()].
#' @export
tidy_fit.rri_cwt <- function(x, conf_level = 0.95, bands = hrv_bands(vlf = NULL), ...) {
  .check_dots(..., .fn = "tidy_fit")
  inside <- outer(1 / x$freq, x$coi, `<=`)
  rows <- lapply(names(bands), function(b) {
    f <- x$freq >= bands[[b]][1] & x$freq < bands[[b]][2]
    if (!any(f)) return(NULL)
    pw <- x$power[f, , drop = FALSE]
    ok <- inside[f, , drop = FALSE]
    data.frame(time = x$time, band = b, power = colMeans(pw),
               inside_coi = colSums(ok) == sum(f))
  })
  out <- do.call(rbind, rows[!vapply(rows, is.null, logical(1))])
  if (is.null(out)) stop("None of `bands` falls inside the frequencies of the wavelet.", call. = FALSE)
  rownames(out) <- NULL
  out
}

# Groups and studies -----------------------------------------------------------

#' @rdname fit_cohort
#' @param conf_level Not used; kept for the shape of [tidy_fit()].
#' @export
tidy_fit.cohort_fit <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  p <- x$parameters
  terms <- intersect(x$terms %||% c("alpha", "beta", "c", "lambda", "phi", "tau", "delta"),
                     names(p))
  keys <- setdiff(names(p), terms)
  out <- do.call(rbind, lapply(terms, function(tm)
    cbind(p[keys], term = tm, estimate = p[[tm]])))
  out <- out[order(match(out$id, p$id)), , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' @rdname cohort_summary
#' @param ... Passed on by `plot()` to [plot_cohort()]; not used otherwise.
#' @export
print.cohort_summary <- function(x, ...) {
  .check_dots(..., .fn = "print")
  s <- x$summary
  cat(sprintf("<cohort_summary> %d recording(s) in %d group(s): %s\n",
              length(unique(x$curves$id)), length(unique(s$group)),
              paste(unique(s$group), collapse = ", ")))
  cat(sprintf("  Mean %s with %g%% intervals on a grid of %d points.\n",
              if (identical(x$y, "hr")) "heart rate" else "RR interval", 100 * x$conf_level,
              length(unique(s$time))))
  cat("  Use plot() to draw it and tidy_fit() for the table.\n")
  invisible(x)
}

#' @rdname cohort_summary
#' @export
plot.cohort_summary <- function(x, ...) plot_cohort(x, ...)

#' @rdname cohort_summary
#' @export
tidy_fit.cohort_summary <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  x$summary
}

#' @rdname simulate_study
#' @param conf_level Not used; kept for the shape of [tidy_fit()].
#' @param x An `rri_study` object.
#' @param ... Not used.
#' @export
tidy_fit.rri_study <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  tr <- x$truth
  keys <- c("id", "participant", "group", "session")
  terms <- setdiff(names(tr), keys)
  out <- do.call(rbind, lapply(terms, function(tm)
    cbind(tr[keys], term = tm, estimate = tr[[tm]])))
  out <- out[order(match(out$id, tr$id)), , drop = FALSE]
  rownames(out) <- NULL
  out
}

# SPARK and STATE --------------------------------------------------------------

#' @rdname spark_diagnostics
#' @param conf_level Not used; kept for the shape of [tidy_fit()].
#' @export
tidy_fit.spark_diagnostics <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  data.frame(check = c("uniform_innovations", "pacf"),
             statistic = c(unname(x$ks$statistic), x$pacf_violations / length(x$pacf)),
             bound = c(x$ks_bound, 0.10),
             p_value = c(x$ks$p.value, NA_real_),
             pass = c(unname(x$ks$statistic) <= x$ks_bound,
                      x$pacf_violations / length(x$pacf) <= 0.10),
             n = x$N)
}

#' @rdname simulate_state
#' @param conf_level Not used; kept for the shape of [tidy_fit()].
#' @export
tidy_fit.state_sim <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  summary(x)
}

#' @rdname state_landscape
#' @param x A `state_landscape` table.
#' @param ... Not used.
#' @export
plot.state_landscape <- function(x, ...) {
  .check_dots(..., .fn = "plot")
  col <- cardio_colors()
  long <- rbind(data.frame(S = x$S, panel = "Potential", value = x$potential),
                data.frame(S = x$S, panel = "Drift", value = x$drift))
  long$panel <- factor(long$panel, levels = c("Potential", "Drift"))
  p <- ggplot2::ggplot(long, ggplot2::aes(.data$S, .data$value)) +
    ggplot2::geom_hline(yintercept = 0, colour = "grey80") +
    ggplot2::geom_line(colour = col[["fit"]], linewidth = 0.8) +
    ggplot2::facet_wrap(~ panel, ncol = 1, scales = "free_y") +
    ggplot2::labs(x = "Autonomic state S", y = NULL, title = "STATE landscape",
                  subtitle = "Valleys of the potential are the stable states") +
    .cardio_theme()
  .draw(p)
}
