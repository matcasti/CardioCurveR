# Power spectral density of an RR series

Estimates the power spectral density (PSD) of the tachogram with the
Welch periodogram (on the series resampled at `fs`) or the Lomb-Scargle
periodogram (directly on the unevenly spaced beats, no resampling).

## Usage

``` r
psd_rri(
  x,
  method = c("welch", "lomb"),
  fs = 4,
  window = 120,
  overlap = 0.5,
  detrend = c("linear", "mean", "smoothness_priors", "none"),
  f_max = 0.5,
  n_freq = 512L
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals.

- method:

  `"welch"` (default) or `"lomb"`.

- fs:

  Resampling rate (Hz) for `"welch"`.

- window:

  Segment length in seconds for `"welch"` (default 120 s; shorter
  recordings use a single segment).

- overlap:

  Fraction of overlap between Welch segments (default 0.5).

- detrend:

  Detrending applied first: `"linear"` (default), `"mean"`,
  `"smoothness_priors"` (see
  [`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md))
  or `"none"`.

- f_max:

  Highest frequency (Hz) for `"lomb"`; the Welch range ends at `fs / 2`.

- n_freq:

  Number of frequencies for `"lomb"`.

## Value

An object of class `rri_psd`: a data frame with columns `freq` (Hz) and
`power` (ms^2/Hz), with the method stored in the attribute `"method"`.
It has a
[plot()](https://matcasti.github.io/CardioCurveR/reference/plot.rri_psd.md)
method.

## Details

The Welch PSD uses Hann-windowed segments, is one-sided and is scaled so
that its integral equals the variance of the series. The Lomb-Scargle
periodogram is computed exactly on the beat times and is rescaled so
that its integral up to `f_max` equals the variance of the series.

## References

Welch, P. (1967). The use of fast Fourier transform for the estimation
of power spectra. *IEEE Transactions on Audio and Electroacoustics*,
15(2), 70-73.
[doi:10.1109/TAU.1967.1161901](https://doi.org/10.1109/TAU.1967.1161901)

Lomb, N. R. (1976). Least-squares frequency analysis of unequally spaced
data. *Astrophysics and Space Science*, 39, 447-462.
[doi:10.1007/BF00648343](https://doi.org/10.1007/BF00648343)

## See also

[`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md)
for band powers.

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
psd <- psd_rri(rr, method = "welch")
plot(psd)


# Lomb-Scargle, without resampling
plot(psd_rri(rr, method = "lomb"))


# The rest period only, with 60 s Welch windows
rest <- clean_rri(window_rri(as_rri(sim_RRi, time_unit = "min"), to = 5))
#> Warning: 6.2% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
psd5 <- psd_rri(rest, window = 60)
psd5[which.max(psd5$power), ]   # dominant frequency
#>    freq    power
#> 10 0.15 6080.778
```
