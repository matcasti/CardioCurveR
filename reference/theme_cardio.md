# CardioCurveR plotting theme and colours

A clean `ggplot2` theme used by every plot in the package, and the
colour palette that goes with it.

## Usage

``` r
theme_cardio(base_size = 11, base_family = "")

cardio_colors()
```

## Arguments

- base_size:

  Base font size.

- base_family:

  Base font family.

## Value

`theme_cardio()` returns a `ggplot2` theme; `cardio_colors()` returns a
named character vector of colours.

## Details

Every [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method in
CardioCurveR returns a `ggplot` (one panel) or a `patchwork` object
(several panels). As with any `ggplot`, the figure is drawn when the
object is printed (automatically at the console; use `print(plot(x))`
inside loops and functions), and it can be adjusted for publication
before it is drawn:

- one panel: `p + ggplot2::theme_bw(base_size = 9)`,
  `p + ggplot2::labs(...)`;

- every panel at once: `p & ggplot2::theme_classic(base_size = 9)`;

- save it:
  `ggplot2::ggsave("fig1.pdf", p, width = 85, height = 70, units = "mm")`.

To change the look of every package plot in a session, set the options
`CardioCurveR.theme` (a `ggplot2` theme) and `CardioCurveR.colors` (a
named character vector that overrides any of the colours below), e.g.
`options(CardioCurveR.theme = ggplot2::theme_classic(base_size = 9), CardioCurveR.colors = c(fit = "black", band = "grey80"))`.

## See also

`cardio_colors()`.

## Examples

``` r
library(ggplot2)
ggplot(sim_RRi, aes(time, RRi_simulated)) +
  geom_line(colour = cardio_colors()[["signal"]]) +
  theme_cardio()


# Publication tweaks on a package plot
fit <- estimate_RRi_curve(sim_RRi$time, sim_RRi$RRi_simulated)
p <- plot(fit, which = c("fit", "residuals"))
p & theme_classic(base_size = 9)

```
