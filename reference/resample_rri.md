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

## See also

[`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md),
[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md),
[`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md).

## Examples

``` r
rs <- resample_rri(clean_rri(sim_RRi$RRi_simulated), fs = 4)
head(rs)
#>     time      RRi
#> 1 0.8483 848.3000
#> 2 1.0983 855.9390
#> 3 1.3483 864.2152
#> 4 1.5983 869.1165
#> 5 1.8483 866.9733
#> 6 2.0983 858.2939

# Linear interpolation at 2 Hz
head(resample_rri(clean_rri(sim_RRi$RRi_simulated), fs = 2, method = "linear"))
#>     time      RRi
#> 1 0.8483 848.3000
#> 2 1.3483 860.2664
#> 3 1.8483 863.7706
#> 4 2.3483 843.4137
#> 5 2.8483 816.4219
#> 6 3.3483 785.1263

# An evenly spaced series for other tools, e.g. stats::spectrum()
s <- stats::spectrum(stats::ts(rs$RRi - mean(rs$RRi), frequency = 4), plot = FALSE)
s$freq[which.max(s$spec)]
#> [1] 0.0008333333
```
