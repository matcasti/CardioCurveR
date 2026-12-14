# BAND: mean, variability and spectrum on one clock

The dual-logistic model describes the mean RR. But exercise also changes
how much RR varies and which rhythms carry that variability. BAND models
the three together, driven by the same logistic timing (onset `tau`,
rates `lambda` and `phi`, delay `delta`):

- **Mean**: $`\mu(t) = \alpha_r + \beta_r\{D_1(t) - c_r D_2(t)\}`$
- **SDNN**: $`s(t) = \alpha_s\,[1 + f_s\{D_1(t) - c_s D_2(t)\}]`$
- **Spectral shares**:
  $`q_j(t) = q_j^{base} + (q_j^{pert} - q_j^{base})\,C(t)`$, with
  $`C(t) = D_1(t)\{1 - c_c D_2(t)\}`$

$`D_1`$ and $`D_2`$ are the two logistic components of the dual-logistic
model. $`f_s`$ is the relative change of SDNN during exercise (−0.6
means it falls to 40% of rest) and $`c_s`$ how much of that change is
recovered.

## Fitting

[`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)
estimates the mean and SDNN by maximum likelihood with an analytic
gradient, then the spectral shares from a Morlet wavelet transform of
the residuals. It takes a second or two.

``` r

# Simulated session: SDNN falls by 70% during exercise and the breathing (HF)
# share of the variability drops from 70% to 20%.
rr <- clean_rri(simulate_rri(seed = 21, sd_params = c(alpha_s = 45, f_s = -0.7, c_s = 0.9),
                             hf_share = c(0.7, 0.2)))
band <- fit_band(rr)
band
#> <band_fit> BAND model, two-stage maximum likelihood
#> 
#> Timing   : tau = 6.016 min, delta = 3.001 min, lambda = -2.697 , phi = -1.484 
#> Mean RR  : alpha = 802.15 , beta = -405.01 , c = 0.8598 
#> SDNN     : alpha_s = 40.36 ms, f_s = -0.771 , c_s = 0.986 
#> Coupling : c_c = 0.925 , R2 of shares = 0.419 
#> 
#>  band baseline perturbation
#>    lf    0.205        0.597
#>    hf    0.795        0.403
```

``` r

plot(band)
```

![](band_files/figure-html/unnamed-chunk-3-1.svg)

- **Top**: RR with the fitted mean and a band of ±1 SDNN.
- **Middle**: the SDNN trajectory. It shrinks during exercise and comes
  back in recovery.
- **Bottom**: the share of wavelet power in each band, observed (thin)
  and fitted (thick). HF loses share during exercise and LF gains it;
  both come back in recovery.

By default the shares are LF and HF relative to their sum (normalized
units). Add VLF with `bands = hrv_bands()` only for long recordings: its
cone of influence removes about five minutes at each end.

## Estimates and uncertainty

``` r

summary(band)
#> BAND model: stage 1 (mean and SDNN)
#> 
#>            Estimate  Std. Error z value
#> alpha    8.0215e+02  2.1587e+00 371.590
#> beta    -4.0501e+02  6.4976e+00 -62.333
#> c        8.5980e-01  6.2043e-03 138.581
#> lambda  -2.6966e+00  1.0101e-01 -26.698
#> phi     -1.4841e+00  5.8936e-02 -25.182
#> tau      6.0165e+00  1.2836e-02 468.707
#> delta    3.0005e+00  3.6426e-02  82.372
#> alpha_s  4.0361e+01  1.3227e+00  30.514
#> f_s     -7.7123e-01  2.2409e-02 -34.416
#> c_s      9.8589e-01  5.1108e-02  19.291
#> 
#> log-likelihood: -8443.51 on 1731 beats
#> 
#> Stage 2 (spectral coupling): c_c = 0.925, R2 = 0.419, 4524 time points
```

The estimates are close to the values used in the simulation (`alpha_s`
45, `f_s` −0.7, `c_s` 0.9, HF share 0.7 at rest and 0.2 in exercise).
Standard errors come from the observed information of the likelihood.
Like any beat-to-beat model that ignores autocorrelation, they are a
lower bound; the full Bayesian model below accounts for it.

## Predictions

[`predict()`](https://rdrr.io/r/stats/predict.html) gives the mean, SDNN
and band shares at any time, for example to compare subjects at fixed
moments of the protocol:

``` r

predict(band, newdata = c(2, 7.5, 12, 18))
#>   time     mean       sd        lf        hf
#> 1  2.0 802.1526 40.36115 0.2049850 0.7950150
#> 2  7.5 437.5826 12.71532 0.5558234 0.4441766
#> 3 12.0 741.2553 39.55923 0.2387743 0.7612257
#> 4 18.0 745.3665 39.92154 0.2344975 0.7655025
```

``` r

grid <- predict(band, newdata = seq(0, 20, by = 0.1))
ggplot(grid, aes(time, sd)) +
  geom_line(colour = cardio_colors()[["fit"]], linewidth = 1) +
  geom_hline(yintercept = coef(band)[["alpha_s"]], linetype = 2, colour = "grey50") +
  labs(x = "Time (min)", y = "SDNN (ms)", title = "Predicted SDNN",
       subtitle = "Dashed: resting SDNN (alpha_s)") +
  theme_cardio()
```

![](band_files/figure-html/unnamed-chunk-6-1.svg)

## Starting from a dual-logistic fit

If you already fitted the mean, pass the fit: BAND reuses its data and
estimates as starting values.

``` r

fit <- estimate_RRi_curve(rr)
band2 <- fit_band(fit)
all.equal(coef(band), coef(band2), tolerance = 1e-3)
#> [1] TRUE
```

## The full Bayesian model

The fast estimator above shares the structure of the full BAND model,
whose spectral part is an oscillator basis with Gaussian-process
amplitudes. That [Stan](https://mc-stan.org/) program ships with the
package, and
[`band_stan_data()`](https://matcasti.github.io/CardioCurveR/reference/band_stan_data.md)
prepares its data from a dual-logistic fit (its priors are centred on
that fit). Sample it with [cmdstanr](https://mc-stan.org/cmdstanr/):

``` r

library(cmdstanr)
model <- cmdstan_model(system.file("stan", "band.stan", package = "CardioCurveR"))
posterior <- model$sample(data = band_stan_data(fit), chains = 4, parallel_chains = 4)
```

Use the fast fit for exploration, large samples and as a starting point,
and the posterior when you need full uncertainty for a final analysis.

## References

Castillo-Aguilar, M., Medina-Ortiz, D., Méndez Muñoz, R., Mabe-Castro,
D., Beelders, N., Uribe-Ojeda, A., Navarrete, M. A., & Núñez-Espinosa,
C. (2026). BAND: a probabilistic framework for modeling non-stationary
heart rate variability in rest-stress-rest dynamics. *Technologies*,
14(9), 528. <https://doi.org/10.3390/technologies14090528>

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
<https://doi.org/10.1038/s41598-025-93654-6>
