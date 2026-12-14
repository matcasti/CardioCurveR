# HRV metrics in sliding windows

Computes HRV metrics in sliding time windows, to follow how variability
changes across rest, exercise and recovery.

## Usage

``` r
hrv_windowed(x, window = 60, step = 30, domains = "time", ...)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals in ms. Clean
  the series first (see
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)):
  corrected beats are used as they are, missing values are dropped and
  successive differences that span a missing beat are not used.

- window:

  Window length in seconds (default 60).

- step:

  Step between window starts in seconds (default 30).

- domains:

  Any of `"time"`, `"frequency"` and `"nonlinear"`.

- ...:

  Further arguments passed to
  [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md).

## Value

A data frame with one row per window: `start`, `end` and `mid` (in the
time unit of `x`), followed by the metrics. Windows where a metric
cannot be computed get `NA`.

## Examples

``` r
rr <- as_rri(sim_RRi$RRi_simulated, time = sim_RRi$time, time_unit = "min")
w <- hrv_windowed(rr, window = 60, step = 30, domains = "time")
head(w[, c("mid", "rmssd", "sdnn")])
#>   mid     rmssd      sdnn
#> 1 0.5  83.57244  68.08831
#> 2 1.0 129.64018  88.84836
#> 3 1.5 206.61307 140.46355
#> 4 2.0 232.18220 158.14266
#> 5 2.5 218.99121 153.41433
#> 6 3.0 175.96263 124.87315
```
