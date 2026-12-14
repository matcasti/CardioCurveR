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

## See also

[`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md),
[`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md),
[`band_stan_data()`](https://matcasti.github.io/CardioCurveR/reference/band_stan_data.md),
[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md).

## Examples

``` r
fit <- fit_band(clean_rri(as_rri(sim_RRi, time_unit = "min")))
fit
#> <band_fit> BAND model, two-stage maximum likelihood
#> 
#> Timing   : tau = 5.988 min, delta = 2.981 min, lambda = -3.352 , phi = -2.233 
#> Mean RR  : alpha = 815.3 , beta = -404.16 , c = 0.7406 
#> SDNN     : alpha_s = 39.68 ms, f_s = -0.686 , c_s = 0.811 
#> Coupling : c_c = 0.812 , R2 of shares = 0.055 
#> 
#>  band baseline perturbation
#>    lf    0.286        0.383
#>    hf    0.714        0.617
plot(fit)


# Wider HF band for exercise, where breathing gets faster
# \donttest{
fit2 <- fit_band(clean_rri(as_rri(sim_RRi, time_unit = "min")),
                 bands = hrv_bands(vlf = NULL, hf = c(0.15, 0.6)))
coef(fit2)
#>        alpha         beta            c       lambda          phi          tau 
#>  815.2958970 -404.1592098    0.7405813   -3.3517692   -2.2329018    5.9875081 
#>        delta      alpha_s          f_s          c_s 
#>    2.9812450   39.6849017   -0.6856589    0.8112010 
# }

# The parameters with confidence intervals, as a table
tidy_fit(fit)
#>       term     estimate  std_error     conf_low    conf_high
#> 1    alpha  815.2958970 2.08692314  811.2056029  819.3861912
#> 2     beta -404.1592098 3.39866617 -410.8204731 -397.4979465
#> 3        c    0.7405813 0.00506557    0.7306530    0.7505096
#> 4   lambda   -3.3517692 0.10805372   -3.5635506   -3.1399878
#> 5      phi   -2.2329018 0.07935266   -2.3884301   -2.0773734
#> 6      tau    5.9875081 0.01054253    5.9668451    6.0081711
#> 7    delta    2.9812450 0.01999247    2.9420604    3.0204295
#> 8  alpha_s   39.6849017 1.35537896   37.0284078   42.3413957
#> 9      f_s   -0.6856589 0.02151967   -0.7278366   -0.6434811
#> 10     c_s    0.8112010 0.04954429    0.7140960    0.9083060
```
