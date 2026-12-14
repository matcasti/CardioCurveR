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

A data frame of class `rri_hrv_windowed` with one row per window:
`start`, `end` and `mid` (in the time unit of `x`), followed by the
metrics. Windows where a metric cannot be computed get `NA`. It has a
[plot()](https://matcasti.github.io/CardioCurveR/reference/plot.rri_hrv.md)
method, and
[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
describes it.

## See also

[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md),
[`plot.rri_hrv()`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_hrv.md),
and
[`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)
to find the phases from the data.

## Examples

``` r
rr <- as_rri(sim_RRi$RRi_simulated, time = sim_RRi$time, time_unit = "min")
w <- hrv_windowed(rr, window = 60, step = 30, domains = "time")
head(w[, c("mid", "rmssd", "sdnn")])
#>   mid    rmssd      sdnn
#> 1 0.5 103.8487  69.08385
#> 2 1.0 105.0828  71.08273
#> 3 1.5 126.9937  93.01357
#> 4 2.0 156.9316 106.63577
#> 5 2.5 169.8423 117.40963
#> 6 3.0 169.8035 117.94304

# Plot RMSSD across rest, exercise and recovery
plot(w, metrics = c("mean_hr", "rmssd"))


# Two-minute windows with the frequency domain
w2 <- hrv_windowed(clean_rri(rr), window = 120, step = 60, domains = "frequency")
head(w2[, c("mid", "lf_nu", "hf_nu")])
#>   mid    lf_nu    hf_nu
#> 1   1 35.29944 64.70056
#> 2   2 22.20865 77.79135
#> 3   3 29.52815 70.47185
#> 4   4 16.03361 83.96639
#> 5   5 23.90590 76.09410
#> 6   6 38.40052 61.59948
```
