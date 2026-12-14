# Fit the BAND model (two-stage maximum likelihood)

BAND describes an RR recording around a perturbation (exercise, a
postural change, ...) as a time-varying mean, a time-varying standard
deviation and a time-varying spectral composition, all driven by the
same dual-logistic timing (onset `tau`, rates `lambda` and `phi`, delay
`delta`). `fit_band()` estimates it in two exact, fast stages:

## Usage

``` r
fit_band(x, bands = hrv_bands(vlf = NULL), fs = 4, inside_coi = TRUE, ...)
```

## Arguments

- x:

  An `rri` object, a data frame with time and RR columns, or an
  `RRi_fit` from
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
  (its data and estimates are reused). Time is taken in minutes, as in
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md).

- bands:

  Frequency bands for stage 2, see
  [`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md).
  Shares are relative to the total power of these bands. The default, LF
  and HF, gives shares in normalized units. VLF can be added
  (`bands = hrv_bands()`), but its cone of influence removes about five
  minutes at each end of the recording, so it needs long recordings with
  several minutes of rest.

- fs:

  Resampling frequency (Hz) for the wavelet transform.

- inside_coi:

  Use only times where every band lies inside the wavelet cone of
  influence. If fewer than 30 such times remain, all times are used with
  a warning.

- ...:

  Passed to
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
  when `x` is not an `RRi_fit`.

## Value

An object of class `band_fit` with `data` (time, RRi, mean, sd,
residual), `parameters`, `vcov` (inverse observed information of stage
1), `loglik`, `convergence`, `shares` (observed and fitted band shares)
and `coupling` (`c_c`, baseline and perturbation shares, `r_squared`).
Methods: `print`, `summary`, `coef`, `vcov`, `predict`, `plot`.

## Details

1.  **Mean and SDNN.** A heteroscedastic Gaussian likelihood with
    \$\$\mu(t) = \alpha_r + \beta_r\\D_1(t) - c_r D_2(t)\\\$\$ \$\$s(t)
    = \alpha_s\\\[1 + f_s\\D_1(t) - c_s D_2(t)\\\]\$\$ sharing \\D_1,
    D_2\\ (the logistic components of
    [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)),
    maximised with an analytic gradient and started from the
    dual-logistic fit.

2.  **Spectral composition.** The residual \\y - \mu(t)\\ is resampled
    and transformed with a Morlet wavelet; the observed band shares
    \\q_j(t)\\ are fitted as \\q_j(t) = q_j^{base} + (q_j^{pert} -
    q_j^{base}) C(t)\\, with the coupling \\C(t) = D_1(t)\\1 - c_c
    D_2(t)\\\\. For each \\c_c\\ this is an exact linear least-squares
    problem, and \\c_c \in \[0, 1\]\\ is profiled.

The full Bayesian BAND model (oscillator basis with Gaussian-process
amplitudes) ships with the package as a Stan program; see
[`band_stan_data()`](https://matcasti.github.io/CardioCurveR/reference/band_stan_data.md).
`fit_band()` is a fast point estimator of the same mean, SDNN and
coupling structure, not a replacement for the posterior.

## References

Castillo-Aguilar, M., Medina-Ortiz, D., Méndez Muñoz, R., Mabe-Castro,
D., Beelders, N., Uribe-Ojeda, A., Navarrete, M. A., & Núñez-Espinosa,
C. (2026). BAND: a probabilistic framework for modeling non-stationary
heart rate variability in rest-stress-rest dynamics. *Technologies*,
14(9), 528.
[doi:10.3390/technologies14090528](https://doi.org/10.3390/technologies14090528)

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
[doi:10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)

## Examples

``` r
fit <- fit_band(clean_rri(as_rri(sim_RRi, time_unit = "min")))
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
fit
#> <band_fit> BAND model, two-stage maximum likelihood
#> 
#> Timing   : tau = 5.943 min, delta = 3.112 min, lambda = -3.421 , phi = -1.911 
#> Mean RR  : alpha = 798.99 , beta = -394.06 , c = 0.7404 
#> SDNN     : alpha_s = 47.6 ms, f_s = -0.0339 , c_s = 2 
#> Coupling : c_c = 0.836 , R2 of shares = 0.305 
#> 
#>  band baseline perturbation
#>    lf    0.368        0.737
#>    hf    0.632        0.263
plot(fit)

```
