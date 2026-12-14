# Diagnostics of a SPARK fit

Checks the standardized innovations of the filter: if the model is
adequate they are independent standard normal. Beats with an artifact
gate multiplier at or above `diag_gate_max` (see
[`spark_control()`](https://matcasti.github.io/CardioCurveR/reference/spark_control.md))
are left out.

## Usage

``` r
spark_diagnostics(fit)

# S3 method for class 'spark_diagnostics'
print(x, ...)

# S3 method for class 'spark_diagnostics'
plot(x, ...)
```

## Arguments

- fit:

  A `spark_fit` object.

- x:

  A `spark_diagnostics` object (for
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html)).

- ...:

  Unused.

## Value

A `spark_diagnostics` list with the innovations `z`, the time-rescaled
values `U = pnorm(z)`, the Kolmogorov-Smirnov test of `U` against
Uniform(0, 1), the PACF with its 95% band and the number of lags outside
it. [`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws a Q-Q
plot, the KS plot, the PACF and a histogram.

## Examples

``` r
# \donttest{
fit <- fit_spark(simulate_spark(300, seed = 1))
d <- spark_diagnostics(fit)
d
#> SPARK innovation diagnostics (347 of 347 beats)
#>   KS vs Uniform: D = 0.038, p = 0.698 (95% bound 0.073)
#>   PACF lags outside the 95% band: 6 of 40
plot(d)

# }
```
