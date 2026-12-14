#' CardioCurveR plotting theme and colours
#'
#' A clean `ggplot2` theme used by every plot in the package, and the colour
#' palette that goes with it.
#'
#' Every `plot()` method in CardioCurveR returns a `ggplot` (one panel) or a
#' `patchwork` object (several panels). As with any `ggplot`, the figure is
#' drawn when the object is printed (automatically at the console; use
#' `print(plot(x))` inside loops and functions), and it can be adjusted for
#' publication before it is drawn:
#'
#' * one panel: `p + ggplot2::theme_bw(base_size = 9)`, `p + ggplot2::labs(...)`;
#' * every panel at once: `p & ggplot2::theme_classic(base_size = 9)`;
#' * save it: `ggplot2::ggsave("fig1.pdf", p, width = 85, height = 70, units = "mm")`.
#'
#' To change the look of every package plot in a session, set the options
#' `CardioCurveR.theme` (a `ggplot2` theme) and `CardioCurveR.colors` (a named
#' character vector that overrides any of the colours below), e.g.
#' `options(CardioCurveR.theme = ggplot2::theme_classic(base_size = 9),
#' CardioCurveR.colors = c(fit = "black", band = "grey80"))`.
#'
#' @param base_size Base font size.
#' @param base_family Base font family.
#'
#' @returns `theme_cardio()` returns a `ggplot2` theme; `cardio_colors()` returns
#'   a named character vector of colours.
#'
#' @seealso [cardio_colors()].
#'
#' @examples
#' library(ggplot2)
#' ggplot(sim_RRi, aes(time, RRi_simulated)) +
#'   geom_line(colour = cardio_colors()[["signal"]]) +
#'   theme_cardio()
#'
#' # Publication tweaks on a package plot
#' fit <- estimate_RRi_curve(sim_RRi$time, sim_RRi$RRi_simulated)
#' p <- plot(fit, which = c("fit", "residuals"))
#' p & theme_classic(base_size = 9)
#'
#' @export
theme_cardio <- function(base_size = 11, base_family = "") {
  ggplot2::theme_minimal(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold"),
      plot.title.position = "plot",
      plot.background = ggplot2::element_rect(fill = "white", colour = NA), # readable on dark pages
      panel.grid.minor = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold", hjust = 0),
      legend.position = "bottom",
      plot.tag = ggplot2::element_text(face = "bold"),
      plot.tag.location = "margin"
    )
}

#' @rdname theme_cardio
#' @export
cardio_colors <- function() {
  col <- c(signal = "#7A7A8C", fit = "#2E5C85", band = "#9DBDDB", artifact = "#D7301F",
    vlf = "#B8B8C8", lf = "#E69F00", hf = "#0072B2", vagal = "#0072B2",
    sympathetic = "#D55E00", neutral = "grey40")
  user <- getOption("CardioCurveR.colors")
  if (length(user)) col[names(user)] <- unlist(user)
  col
}

#' Theme used by the package plots (option `CardioCurveR.theme` or theme_cardio()).
#' @noRd
.cardio_theme <- function() getOption("CardioCurveR.theme") %||% theme_cardio()

#' Combine several ggplots in a column (or grid) with patchwork.
#' @noRd
.stack_plots <- function(plots, ncol = 1L, heights = NULL) {
  plots <- plots[!vapply(plots, is.null, logical(1))]
  if (length(plots) == 1L) return(plots[[1]])
  if (!is.null(heights)) heights <- unname(heights[names(plots)])
  patchwork::wrap_plots(plots, ncol = ncol, heights = heights)
}

#' Return a plot like ggplot2 does: drawn when printed, so it can be modified first.
#' @noRd
.draw <- function(p) p
