#' Plot an RR series
#'
#' Tachogram of an [rri] object. Beats corrected by [correct_artifacts()] or
#' [clean_rri()] are marked: the original value as a cross and the corrected
#' value as a dot.
#'
#' @param x An `rri` object.
#' @param y Plot RR intervals (`"rr"`, ms) or heart rate (`"hr"`, bpm).
#' @param ... Unused.
#'
#' @returns A `ggplot` object, drawn when printed, so it can
#'   be modified (see [theme_cardio()]).
#'
#' @examples
#' rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"), max_artifacts = 1)
#' plot(rr)
#' plot(rr, y = "hr")
#' @export
plot.rri <- function(x, y = c("rr", "hr"), ...) {
  y <- match.arg(y)
  col <- cardio_colors()
  tr <- function(v) if (y == "hr") 60000 / v else v
  d <- data.frame(time = x$time, value = tr(x$RRi))
  unit <- attr(x, "time_unit") %||% "s"
  p <- ggplot2::ggplot(d, ggplot2::aes(.data$time, .data$value)) +
    ggplot2::geom_line(colour = col[["signal"]], linewidth = 0.35) +
    ggplot2::labs(title = if (y == "hr") "Heart rate" else "RR intervals",
                  x = sprintf("Time (%s)", unit),
                  y = if (y == "hr") "Heart rate (bpm)" else "RR interval (ms)") +
    .cardio_theme()
  if (!is.null(x$artifact) && any(x$artifact)) {
    a <- x[x$artifact, ]
    fl <- data.frame(time = a$time, corrected = tr(a$RRi),
                     raw = if (is.null(a$RRi_raw)) NA_real_ else tr(a$RRi_raw))
    p <- p +
      ggplot2::geom_point(data = fl, ggplot2::aes(.data$time, .data$raw), shape = 4,
                          colour = col[["artifact"]], size = 1.6, na.rm = TRUE) +
      ggplot2::geom_point(data = fl, ggplot2::aes(.data$time, .data$corrected),
                          colour = col[["artifact"]], size = 1.2) +
      ggplot2::labs(subtitle = sprintf("%d corrected beat(s): original (x) and corrected (dot)",
                                       nrow(fl)))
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
                                  if (identical(attr(x, "method"), "lomb")) "Lomb-Scargle" else "Welch"),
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
  col <- cardio_colors()
  # Thin the time axis for drawing; the analysis keeps every sample.
  keep <- seq(1L, length(x$time), by = max(1L, ceiling(length(x$time) / 1200)))
  pw <- x$power[, keep, drop = FALSE]
  d <- data.frame(time = rep(x$time[keep], each = length(x$freq)),
                  freq = rep(x$freq, length(keep)),
                  power = as.vector(if (log) log10(pw + .Machine$double.eps) else pw))
  coi <- data.frame(time = x$time[keep], freq = pmin(pmax(1 / x$coi[keep], min(x$freq)), max(x$freq)))
  p <- ggplot2::ggplot(d, ggplot2::aes(.data$time, .data$freq)) +
    ggplot2::geom_raster(ggplot2::aes(fill = .data$power), interpolate = TRUE) +
    ggplot2::scale_fill_viridis_c(name = if (log) "log10 power" else "Power") +
    ggplot2::geom_ribbon(data = coi, inherit.aes = FALSE, fill = "white", alpha = 0.45,
                         ggplot2::aes(x = .data$time, ymin = min(x$freq), ymax = .data$freq)) +
    ggplot2::scale_y_log10(expand = c(0, 0)) + ggplot2::scale_x_continuous(expand = c(0, 0)) +
    ggplot2::labs(title = sprintf("Wavelet power of %s", if (x$signal == "hr") "heart rate" else "RR"),
                  x = "Time (s)", y = "Frequency (Hz)") +
    .cardio_theme() + ggplot2::theme(legend.position = "right")
  if (length(bands)) {
    lim <- unique(unlist(bands))
    lim <- lim[lim >= min(x$freq) & lim <= max(x$freq)]
    p <- p + ggplot2::geom_hline(yintercept = lim, colour = "white", linetype = 2, linewidth = 0.3)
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
#' @examples
#' plot_poincare(as_rri(sim_RRi, time_unit = "min"))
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
