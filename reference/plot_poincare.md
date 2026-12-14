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
```
