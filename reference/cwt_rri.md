# Continuous wavelet transform of an RR series

Computes the Morlet continuous wavelet transform (CWT) of the tachogram
resampled at `fs`, following Torrence and Compo (1998). The wavelet
scalogram shows how the power at each frequency changes over time, which
is what non-stationary recordings (rest-exercise-recovery) need. It is
also the spectral anchor of the SPARK model and the time-varying
spectrum of BAND.

## Usage

``` r
cwt_rri(
  x,
  fs = 4,
  omega0 = 6,
  dj = 1/12,
  f_min = NULL,
  f_max = 0.5,
  signal = c("rr", "hr")
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals. With
  `signal = "hr"` the transform uses the heart rate in Hz (1000 / RRi).

- fs:

  Resampling rate in Hz (default 4).

- omega0:

  Morlet nondimensional frequency (default 6).

- dj:

  Scale resolution in octaves (default 1/12).

- f_min, f_max:

  Frequency range (Hz) of the scales. With `f_min = NULL` the largest
  scale is 17% of the series length (Torrence & Compo, 1998); with
  `f_max = NULL` the smallest scale is twice the sampling interval.

- signal:

  `"rr"` (default, ms) or `"hr"` (Hz).

## Value

An object of class `rri_cwt`, a list with `time` (s), `freq` (Hz),
`period` (s), `power` (frequency x time matrix of \\\|W\|^2\\), `coi`
(cone of influence, as a period in s for each time) and `fs`. It has a
[plot()](https://matcasti.github.io/CardioCurveR/reference/plot.rri_cwt.md)
method.

## References

Torrence, C., & Compo, G. P. (1998). A practical guide to wavelet
analysis. *Bulletin of the American Meteorological Society*, 79(1),
61-78.
[doi:10.1175/1520-0477(1998)079\<0061:APGTWA\>2.0.CO;2](https://doi.org/10.1175/1520-0477%281998%29079%3C0061%3AAPGTWA%3E2.0.CO%3B2)

## Examples

``` r
w <- cwt_rri(clean_rri(sim_RRi$RRi_simulated))
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
plot(w)


# Heart rate instead of RR intervals, and only up to 0.4 Hz
rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
plot(cwt_rri(rr, signal = "hr", f_max = 0.4))


# A finer scale resolution, at a higher computing cost
w2 <- cwt_rri(rr, dj = 1 / 24)
dim(w2$power)
#> [1]  186 4801
```
