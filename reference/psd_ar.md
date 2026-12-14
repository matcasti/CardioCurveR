# Autoregressive (parametric) spectrum of an RR series

Fits an autoregressive (AR) model to the evenly resampled RR series and
returns its spectrum, the parametric alternative to the Welch
periodogram used in the classic work of Pagani et al. (1986) and
accepted by the Task Force (1996). The AR spectrum is smooth, resolves
close peaks in short recordings and splits into components: each pair of
complex poles of the model is one oscillation, with its frequency given
by the pole angle and its sharpness by the pole modulus.

## Usage

``` r
psd_ar(
  x,
  order = NULL,
  max_order = 20,
  fs = 4,
  detrend = c("linear", "mean", "smoothness_priors"),
  ar_method = c("burg", "yule-walker", "ols", "mle"),
  f_max = 0.5,
  n_freq = 512L
)

# S3 method for class 'rri_ar'
summary(object, bands = hrv_bands(), ...)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals.

- order:

  Model order. `NULL` (default) chooses it by AIC up to `max_order`.

- max_order:

  Largest order considered when `order` is `NULL`.

- fs:

  Resampling rate (Hz) for `"welch"`.

- detrend:

  Detrending applied first: `"linear"` (default), `"mean"`,
  `"smoothness_priors"` (see
  [`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md))
  or `"none"`.

- ar_method:

  Estimation method passed to
  [`stats::ar()`](https://rdrr.io/r/stats/ar.html): `"burg"` (default,
  stable for short series), `"yule-walker"`, `"ols"` or `"mle"`.

- f_max:

  Highest frequency (Hz) for `"lomb"`; the Welch range ends at `fs / 2`.

- n_freq:

  Number of frequencies for `"lomb"`.

- object:

  An `rri_ar` object.

- bands:

  Frequency bands, see
  [`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md).

- ...:

  Unused.

## Value

An object of class `rri_ar` (also an `rri_psd`, so
[`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md)
style band integration and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) work) with
columns `freq` and `power` and attributes `order`, `coef`, `sigma2`,
`aic` (AIC by order) and `poles` (a data frame with the frequency,
modulus and band of each pole).
[`summary()`](https://rdrr.io/r/base/summary.html) gives the band
powers.

## Details

The spectrum (one-sided, ms\\^2\\/Hz) is \$\$P(f) = \frac{2\\\sigma^2 /
f_s}{\left\|1 - \sum\_{k=1}^{p} a_k e^{-i 2\pi f k / f_s}\right\|^2}\$\$
with AR coefficients \\a_k\\, innovation variance \\\sigma^2\\ and
sampling rate \\f_s\\. The order is chosen by AIC unless given; the Task
Force suggests orders between 8 and 20 for 2-5 minute recordings.

## References

Pagani, M., Lombardi, F., Guzzetti, S., Rimoldi, O., Furlan, R.,
Pizzinelli, P., Sandrone, G., Malfatto, G., Dell'Orto, S., & Piccaluga,
E. (1986). Power spectral analysis of heart rate and arterial pressure
variabilities as a marker of sympatho-vagal interaction in man and
conscious dog. *Circulation Research*, 59(2), 178-193.
[doi:10.1161/01.RES.59.2.178](https://doi.org/10.1161/01.RES.59.2.178)

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
[doi:10.1161/01.CIR.93.5.1043](https://doi.org/10.1161/01.CIR.93.5.1043)

## See also

[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md)
for the Welch and Lomb-Scargle spectra.

## Examples

``` r
rr <- simulate_ipfm(duration = 300, seed = 1)
ar <- psd_ar(rr)
ar
#> <rri_ar> autoregressive spectrum, order 19 (chosen by AIC)
#>   Poles in the HRV bands:
#>  band  freq modulus
#>    LF 0.099   0.996
#>    HF 0.251   0.996
#>   LF 512 ms^2, HF 413 ms^2, LF/HF 1.24
summary(ar)
#>   band      power       peak    relative normalised
#> 1  VLF   3.484617 0.03913894 0.003750378         NA
#> 2   LF 512.423421 0.09882583 0.551504356  0.5535805
#> 3   HF 413.229540 0.25146771 0.444745266  0.4464195
plot(ar)
```
