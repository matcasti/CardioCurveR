# Resample an RR series at a constant rate

RR intervals are unevenly spaced in time. Spectral methods based on the
FFT (Welch periodogram, wavelets) need an evenly sampled series; this
function interpolates the tachogram at `fs` Hz.

## Usage

``` r
resample_rri(x, fs = 4, method = c("spline", "linear"))
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals.

- fs:

  Sampling rate in Hz (default 4 Hz, the usual choice for HRV).

- method:

  `"spline"` (monotone cubic, default; does not overshoot between beats)
  or `"linear"`.

## Value

A data frame with columns `time` (seconds, evenly spaced) and `RRi`
(ms). The attribute `"fs"` stores the sampling rate.

## Examples

``` r
rs <- resample_rri(clean_rri(sim_RRi$RRi_simulated), fs = 4)
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
head(rs)
#>    time      RRi
#> 1 1.312 698.0000
#> 2 1.562 726.8703
#> 3 1.812 755.7854
#> 4 2.062 783.8614
#> 5 2.312 814.2223
#> 6 2.562 847.1689

# Linear interpolation at 2 Hz
head(resample_rri(clean_rri(sim_RRi$RRi_simulated), fs = 2, method = "linear"))
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
#>    time      RRi
#> 1 1.312 698.0000
#> 2 1.812 755.1066
#> 3 2.312 809.7312
#> 4 2.812 860.9841
#> 5 3.312 847.2587
#> 6 3.812 804.0744

# An evenly spaced series for other tools, e.g. stats::spectrum()
s <- stats::spectrum(stats::ts(rs$RRi - mean(rs$RRi), frequency = 4), plot = FALSE)
s$freq[which.max(s$spec)]
#> [1] 0.001422222
```
