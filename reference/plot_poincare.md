# Poincaré plot

Scatter of each RR interval against the next, with the SD1/SD2 ellipse
centred on the mean RR.

## Usage

``` r
plot_poincare(x, ellipse = TRUE)
```

## Arguments

- x:

  An `rri` object, data frame or numeric vector of RR intervals (ms).

- ellipse:

  Draw the SD1/SD2 ellipse and its axes.

## Value

A `ggplot` object (drawn when printed).

## Examples

``` r
plot_poincare(as_rri(sim_RRi, time_unit = "min"))


# Clean first, then hide the SD1/SD2 ellipse
rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
plot_poincare(rr, ellipse = FALSE)


# Rest and exercise side by side
library(patchwork)
plot_poincare(window_rri(rr, to = 5)) + plot_poincare(window_rri(rr, from = 6, to = 9))
```
