#' Plot an RR series
#'
#' Tachogram of an [rri] object. Beats corrected by [correct_artifacts()] or
#' [clean_rri()] are marked: the original value as a cross and the corrected
#' value as a dot. When the recording has a `phase` column (from
#' [simulate_protocol()]) or a `segment` column (from [segment_rri()]), the
#' phases are shaded and named.
#'
#' @param x An `rri` object.
#' @param y Plot RR intervals (`"rr"`, ms) or heart rate (`"hr"`, bpm).
#' @param phases Shade and name the phases or segments when the recording has
#'   them (default `TRUE`).
#' @param ... Not used; a misspelled argument gives a warning.
#'
#' @returns A `ggplot` object, drawn when printed, so it can
#'   be modified (see [theme_cardio()]).
#'
#' @examples
#' rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"), max_artifacts = 1)
#' plot(rr)
#' plot(rr, y = "hr")
#'
#' # Phases of a simulated protocol, or segments cut by segment_rri()
#' plot(simulate_protocol("orthostatic", seed = 1))
#' plot(segment_rri(rr, breaks = c(-Inf, 5, 10, Inf),
#'                  labels = c("rest", "exercise", "recovery")))
#' @export
plot.rri <- function(x, y = c("rr", "hr"), phases = TRUE, ...) {
  .check_dots(..., .fn = "plot")
  y <- match.arg(y)
  .check_flag(phases, "phases")
  col <- cardio_colors()
  tr <- function(v) if (y == "hr") 60000 / v else v
  d <- data.frame(time = x$time, value = tr(x$RRi))
  unit <- attr(x, "time_unit") %||% "s"
  p <- ggplot2::ggplot(d, ggplot2::aes(.data$time, .data$value))
  if (phases) p <- p + .phase_layers(x)
  p <- p +
    ggplot2::geom_line(colour = col[["signal"]], linewidth = 0.35) +
    ggplot2::labs(title = if (y == "hr") "Heart rate" else "RR intervals",
                  x = sprintf("Time (%s)", unit),
                  y = if (y == "hr") "Heart rate (bpm)" else "RR interval (ms)") +
    .cardio_theme()
  if (!is.null(x$artifact) && any(x$artifact)) {
    a <- x[x$artifact, ]
    fl <- data.frame(time = a$time, corrected = tr(a$RRi),
                     raw = if (is.null(a$RRi_raw)) NA_real_ else tr(a$RRi_raw))
    # Keep the axis on the corrected signal; originals beyond it sit on the edge as triangles
    lim <- range(d$value, na.rm = TRUE); lim <- lim + c(-1, 1) * 0.08 * diff(lim)
    fl$off <- ifelse(fl$raw > lim[2], "up", ifelse(fl$raw < lim[1], "down", "in"))
    fl$raw_y <- pmin(pmax(fl$raw, lim[1]), lim[2])
    n_off <- sum(fl$off != "in", na.rm = TRUE)
    p <- p +
      ggplot2::geom_point(data = fl, ggplot2::aes(.data$time, .data$raw_y, shape = .data$off),
                          colour = col[["artifact"]], fill = col[["artifact"]], size = 1.3,
                          alpha = 0.8, na.rm = TRUE, show.legend = FALSE) +
      ggplot2::scale_shape_manual(values = c(`in` = 4, up = 24, down = 25)) +
      ggplot2::geom_point(data = fl, ggplot2::aes(.data$time, .data$corrected),
                          colour = col[["artifact"]], size = 1.2) +
      ggplot2::coord_cartesian(ylim = lim) +
      ggplot2::labs(subtitle = paste0(
        sprintf("%d corrected beat(s): original (x) and corrected (dot)", nrow(fl)),
        if (n_off) sprintf("; %d original(s) off the scale (triangles)", n_off) else ""))
  }
  .draw(p)
}

#' Plot a power spectral density
#'
#' @param x An `rri_psd` object from [psd_rri()].
#' @param bands Bands to shade, see [hrv_bands()]; `NULL` for none.
#' @param log Use a logarithmic power axis.
#' @param max_freq Highest frequency shown (Hz). By default the upper edge of
#'   the bands plus a quarter, so the plot is not dominated by the empty part
#'   of the spectrum up to the Nyquist frequency; `Inf` shows everything.
#' @param ... Unused.
#' @returns A `ggplot` object (drawn when printed).
#' @examples
#' psd <- psd_rri(as_rri(sim_RRi, time_unit = "min"))
#' plot(psd)
#' plot(psd, log = TRUE)
#' @export
plot.rri_psd <- function(x, bands = hrv_bands(), log = FALSE, max_freq = NULL, ...) {
  .check_dots(..., .fn = "plot")
  col <- cardio_colors(); d <- as.data.frame(x)
  if (is.null(max_freq)) max_freq <- if (length(bands)) 1.25 * max(unlist(bands)) else Inf
  d <- d[d$freq <= max_freq, , drop = FALSE]
  p <- ggplot2::ggplot(d, ggplot2::aes(.data$freq, .data$power))
  if (length(bands)) {
    pos <- d$power[d$power > 0]
    bd <- data.frame(band = toupper(names(bands)), lo = vapply(bands, `[`, 0, 1),
                     hi = vapply(bands, `[`, 0, 2),
                     ymin = if (log) min(pos) else -Inf, ymax = if (log) max(pos) else Inf)
    bd$band <- factor(bd$band, bd$band)
    pal <- col[tolower(levels(bd$band))]; pal[is.na(pal)] <- col[["neutral"]]
    names(pal) <- levels(bd$band)
    p <- p + ggplot2::geom_rect(data = bd, inherit.aes = FALSE, alpha = 0.18,
                                ggplot2::aes(xmin = .data$lo, xmax = .data$hi, ymin = .data$ymin,
                                             ymax = .data$ymax, fill = .data$band)) +
      ggplot2::scale_fill_manual(values = pal)
  }
  p <- p + ggplot2::geom_line(colour = col[["fit"]], linewidth = 0.6) +
    ggplot2::labs(title = sprintf("Power spectral density (%s)",
                                  switch(attr(x, "method") %||% "welch",
                                         lomb = "Lomb-Scargle",
                                         ar = sprintf("autoregressive, order %d", attr(x, "order")),
                                         "Welch")),
                  x = "Frequency (Hz)", y = expression(Power~(ms^2/Hz)), fill = NULL) +
    .cardio_theme()
  if (log) {
    rng <- log10(range(d$power[d$power > 0]))
    k <- seq(floor(rng[1]), ceiling(rng[2]))
    if (diff(rng) < 2) { # narrow range: 1-2-5 steps, written out
      br <- as.vector(outer(c(1, 2, 5), 10^k))
      lab <- format(br, big.mark = ",", scientific = FALSE, trim = TRUE)
    } else {
      br <- 10^k; lab <- parse(text = paste0("10^", k))
    }
    p <- p + ggplot2::scale_y_log10(breaks = br, labels = lab)
  }
  .draw(p)
}

#' Plot a wavelet scalogram
#'
#' Time-frequency power of an `rri_cwt` object from [cwt_rri()]. The region
#' outside the cone of influence, where edge effects bias the power, is
#' shaded.
#'
#' @param x An `rri_cwt` object.
#' @param bands Band limits drawn as horizontal lines; `NULL` for none.
#' @param log Colour by log10 power.
#' @param ... Unused.
#' @returns A `ggplot` object (drawn when printed).
#' @examples
#' w <- cwt_rri(as_rri(sim_RRi, time_unit = "min"), f_max = 0.5)
#' plot(w)
#' @export
plot.rri_cwt <- function(x, bands = hrv_bands(), log = TRUE, ...) {
  .check_dots(..., .fn = "plot")
  # Show the frequencies of the bands (if any); thin the time axis for drawing
  fr <- range(x$freq)
  if (length(bands)) fr <- c(max(fr[1], min(unlist(bands))), min(fr[2], max(unlist(bands))))
  fi <- x$freq >= fr[1] & x$freq <= fr[2]
  keep <- seq(1L, length(x$time), by = max(1L, ceiling(length(x$time) / 600)))
  pw <- x$power[fi, keep, drop = FALSE]
  d <- data.frame(time = rep(x$time[keep], each = sum(fi)),
                  freq = rep(x$freq[fi], length(keep)),
                  power = as.vector(if (log) log10(pw + .Machine$double.eps) else pw))
  coi <- data.frame(time = x$time[keep], freq = pmin(pmax(1 / x$coi[keep], fr[1]), fr[2]))
  # Fade the cone of influence inside the raster itself: an alpha layer drawn
  # over a raster (or an interpolated raster) makes the svg device cut the
  # image into strips with visible seams.
  d$alpha <- ifelse(d$freq < rep(1 / x$coi[keep], each = sum(fi)), 0.45, 1)
  p <- ggplot2::ggplot(d, ggplot2::aes(.data$time, .data$freq)) +
    ggplot2::geom_raster(ggplot2::aes(fill = .data$power, alpha = .data$alpha)) +
    ggplot2::scale_alpha_identity() +
    ggplot2::scale_fill_viridis_c(name = if (log) "log10 power" else "Power") +
    ggplot2::geom_line(data = coi, inherit.aes = FALSE, colour = "white", linewidth = 0.4,
                       ggplot2::aes(x = .data$time, y = .data$freq)) +
    ggplot2::scale_y_log10(expand = c(0, 0)) + ggplot2::scale_x_continuous(expand = c(0, 0)) +
    ggplot2::labs(title = sprintf("Wavelet power of %s", if (x$signal == "hr") "heart rate" else "RR"),
                  subtitle = "Shaded: cone of influence (edge effects)",
                  x = "Time (s)", y = "Frequency (Hz)") +
    .cardio_theme() + ggplot2::theme(legend.position = "right", panel.grid.major = ggplot2::element_blank(),
                                     panel.grid.minor = ggplot2::element_blank())
  if (length(bands)) {
    lim <- unique(unlist(bands)); lim <- lim[lim > fr[1] & lim < fr[2]]
    lab <- data.frame(band = toupper(names(bands)),
                      y = vapply(bands, function(b) sqrt(max(b[1], fr[1]) * min(b[2], fr[2])), 0))
    p <- p + ggplot2::geom_hline(yintercept = lim, colour = "white", linetype = 2, linewidth = 0.3) +
      ggplot2::geom_text(data = lab, inherit.aes = FALSE, colour = "white", fontface = "bold",
                         size = 3, hjust = 0, ggplot2::aes(x = min(d$time) + 0.01 * diff(range(d$time)),
                                                          y = .data$y, label = .data$band))
  }
  .draw(p)
}

#' Poincaré plot
#'
#' Scatter of each RR interval against the next, with the SD1/SD2 ellipse
#' centred on the mean RR.
#'
#' @param x An `rri` object, data frame or numeric vector of RR intervals (ms).
#' @param ellipse Draw the SD1/SD2 ellipse and its axes.
#' @returns A `ggplot` object (drawn when printed).
#' @seealso [hrv_nonlinear()].
#'
#' @examples
#' plot_poincare(as_rri(sim_RRi, time_unit = "min"))
#'
#' # Clean first, then hide the SD1/SD2 ellipse
#' rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
#' plot_poincare(rr, ellipse = FALSE)
#'
#' # Rest and exercise side by side
#' library(patchwork)
#' plot_poincare(window_rri(rr, to = 5)) + plot_poincare(window_rri(rr, from = 6, to = 9))
#' @export
plot_poincare <- function(x, ellipse = TRUE) {
  rri <- .as_rri_input(x)
  col <- cardio_colors()
  rr <- rri$RRi
  d <- data.frame(x = rr[-length(rr)], y = rr[-1])
  d <- d[stats::complete.cases(d), ]
  nl <- hrv_nonlinear(rri)
  p <- ggplot2::ggplot(d, ggplot2::aes(.data$x, .data$y)) +
    ggplot2::geom_abline(slope = 1, intercept = 0, colour = "grey80", linewidth = 0.3) +
    ggplot2::geom_point(colour = col[["signal"]], alpha = 0.35, size = 0.9) +
    ggplot2::coord_equal() +
    ggplot2::labs(title = "Poincar\u00e9 plot",
                  subtitle = sprintf("SD1 = %.1f ms, SD2 = %.1f ms", nl$sd1, nl$sd2),
                  x = expression(RR[n]~(ms)), y = expression(RR[n+1]~(ms))) +
    .cardio_theme()
  if (ellipse) {
    m <- mean(rr, na.rm = TRUE); th <- seq(0, 2 * pi, length.out = 200)
    u <- nl$sd2 * cos(th); v <- nl$sd1 * sin(th)
    el <- data.frame(x = m + (u - v) / sqrt(2), y = m + (u + v) / sqrt(2))
    ax <- data.frame(x = m - c(nl$sd2, nl$sd1 * -1) / sqrt(2), y = m - c(nl$sd2, nl$sd1) / sqrt(2),
                     xend = m + c(nl$sd2, -nl$sd1) / sqrt(2), yend = m + c(nl$sd2, nl$sd1) / sqrt(2))
    p <- p + ggplot2::geom_path(data = el, colour = col[["fit"]], linewidth = 0.6) +
      ggplot2::geom_segment(data = ax, ggplot2::aes(xend = .data$xend, yend = .data$yend),
                            colour = c(col[["sympathetic"]], col[["vagal"]]), linewidth = 0.6)
  }
  .draw(p)
}

# Shaded, named phases for plot.rri(): runs of the `phase` or `segment` column.
.phase_layers <- function(x) {
  lab <- if (!is.null(x$phase)) x$phase else x$segment
  if (is.null(lab) || length(lab) != nrow(x)) return(list())
  lab <- as.character(lab)
  ok <- !is.na(lab)
  if (!any(ok)) return(list())
  r <- rle(lab)
  if (length(r$values) < 2L || length(r$values) > 30L) return(list())
  end_i <- cumsum(r$lengths); start_i <- end_i - r$lengths + 1L
  tt <- x$time
  bounds <- c(tt[start_i], tt[length(tt)])
  rs <- data.frame(xmin = bounds[-length(bounds)], xmax = bounds[-1], label = r$values,
                   shade = seq_along(r$values) %% 2L == 1L)
  rs <- rs[!is.na(rs$label), , drop = FALSE]
  list(
    ggplot2::geom_rect(data = rs[rs$shade, , drop = FALSE],
                       ggplot2::aes(xmin = .data$xmin, xmax = .data$xmax, ymin = -Inf, ymax = Inf),
                       inherit.aes = FALSE, fill = "grey50", alpha = 0.08),
    ggplot2::geom_vline(xintercept = rs$xmin[-1], linetype = "dashed", colour = "grey55",
                        linewidth = 0.3),
    ggplot2::geom_text(data = rs, ggplot2::aes(x = (.data$xmin + .data$xmax) / 2, y = Inf,
                                               label = .data$label),
                       inherit.aes = FALSE, vjust = 1.4, size = 3.2, colour = "grey30")
  )
}
