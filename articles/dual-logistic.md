# The dual-logistic model

During exercise RR intervals fall and during recovery they rise again.
The dual-logistic model ([Castillo-Aguilar et al.,
2025](https://doi.org/10.1038/s41598-025-93654-6), *Scientific Reports*)
describes this with two logistic curves:

``` math
RRi(t) = \alpha + \frac{\beta}{1 + e^{\lambda (t - \tau)}}
- \frac{c\,\beta}{1 + e^{\phi (t - \tau - \delta)}}
```

## What each parameter does

| Parameter | Meaning                                     | Typical value |
|-----------|---------------------------------------------|---------------|
| `alpha`   | resting RR (ms)                             | 700-1000      |
| `beta`    | size of the drop (ms, negative)             | -200 to -500  |
| `c`       | share of the drop recovered                 | 0.6-1         |
| `lambda`  | steepness of the drop (1/min, negative)     | -1 to -5      |
| `phi`     | steepness of the recovery (1/min, negative) | -0.5 to -3    |
| `tau`     | time of the drop (min)                      | protocol      |
| `delta`   | delay from the drop to the recovery (min)   | protocol      |

The panels below change one parameter at a time around a reference curve
(black), so you can see what each one controls.

``` r

t <- seq(0, 20, by = 0.05)
ref <- c(alpha = 800, beta = -380, c = 0.85, lambda = -3, phi = -2, tau = 6, delta = 3)
vary <- list(alpha = c(700, 900), beta = c(-250, -500), c = c(0.6, 1),
             lambda = c(-1, -8), phi = c(-0.7, -5), delta = c(2, 5))
curves <- do.call(rbind, lapply(names(vary), function(nm) {
  do.call(rbind, lapply(vary[[nm]], function(v) {
    p <- ref; p[[nm]] <- v
    data.frame(t = t, RRi = dual_logistic(t, p), parameter = nm,
               value = format(v),
               level = if (v == vary[[nm]][1]) "smaller |value|" else "larger |value|")
  }))
}))
curves$parameter <- factor(curves$parameter, names(vary))
curves$level <- factor(curves$level, c("smaller |value|", "larger |value|"))
reference <- data.frame(t = t, RRi = dual_logistic(t, ref))

ggplot(curves, aes(t, RRi)) +
  geom_line(data = reference, colour = "black", linewidth = 0.4) +
  geom_line(aes(colour = level), linewidth = 0.9) +
  facet_wrap(~parameter, ncol = 3, labeller = label_parsed) +
  scale_colour_manual(values = unname(cardio_colors()[c("hf", "sympathetic")])) +
  labs(subtitle = "Black: reference curve", x = "Time (min)", y = "RR interval (ms)",
       colour = NULL) +
  theme_cardio()
```

![](dual-logistic_files/figure-html/unnamed-chunk-2-1.svg)

## Fitting

[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
takes an `rri` object, a data frame or two vectors. Time is in minutes.

``` r

rr <- clean_rri(simulate_rri(seed = 3))
fit <- estimate_RRi_curve(rr)
summary(fit)
#> Summary of RRi_fit Object
#> Optimization Method: L-BFGS-B 
#> Estimated Parameters:
#>          Estimate Std. Error z value Pr(>|z|)    
#> alpha   8.004e+02  1.995e+00  401.25   <2e-16 ***
#> beta   -3.910e+02  4.864e+00  -80.40   <2e-16 ***
#> c       8.360e-01  5.875e-03  142.28   <2e-16 ***
#> lambda -2.891e+00  1.086e-01  -26.62   <2e-16 ***
#> phi    -1.879e+00  7.987e-02  -23.52   <2e-16 ***
#> tau     5.973e+00  1.275e-02  468.61   <2e-16 ***
#> delta   3.040e+00  3.039e-02  100.02   <2e-16 ***
#> (Sandwich standard errors; they ignore autocorrelation, see boot_RRi_parameters())
#> 
#> Objective Value (Huber loss): 876644.6
#> Residual Sum of Squares (RSS): 1811715 
#> Total Sum of Squares (TSS): 26965798 
#> R-squared: 0.9328 
#> Root Mean Squared Error (RMSE): 32.2  ms 
#> Mean Absolute Percentage Error (MAPE): 3.8  % 
#> Number of observations: 1742 
#> Convergence Code: 0
```

``` r

plot(fit)
```

![](dual-logistic_files/figure-html/unnamed-chunk-4-1.svg)

What happens under the hood, and why it matters:

- **Huber loss** (default, `loss = "huber"`): beats far from the curve
  count linearly instead of quadratically, so a few remaining artifacts
  do not pull the fit. Use `loss = "l2"` for ordinary least squares.
- **Analytic gradient** and **multiple starts** (`n_starts = 10`, spread
  over the bounds with a Halton sequence): the optimizer converges fast
  and is much less likely to stop in a local minimum.
- **Sandwich standard errors** in
  [`summary()`](https://rdrr.io/r/base/summary.html) and
  [`vcov()`](https://rdrr.io/r/stats/vcov.html): valid under
  heteroscedastic residuals, but optimistic for autocorrelated
  beat-to-beat data. For reporting, use the block bootstrap below.

Bounds and starting values can be changed for unusual protocols:

``` r

fit_long <- estimate_RRi_curve(rr, upper_lim = c(alpha = 1500, beta = 0, c = 2,
                                                 lambda = 0, phi = 0, tau = 20, delta = 20))
round(coef(fit_long), 3)
#>    alpha     beta        c   lambda      phi      tau    delta 
#>  800.374 -391.053    0.836   -2.890   -1.878    5.973    3.040
```

## Features for reporting

[`dual_logistic_features()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic_features.md)
turns the parameters into quantities that are easy to read in a table:
the nadir and when it happens, how much of the drop is recovered, and
the maximum rates of change.

``` r

t(round(dual_logistic_features(fit), 2))
#>                       [,1]
#> baseline_rr         800.38
#> exercise_rr         409.35
#> recovery_rr         736.23
#> nadir_rr            430.19
#> nadir_time            7.31
#> drop_amplitude     -391.03
#> recovery_amplitude  326.89
#> recovery_fraction     0.84
#> drop_time             5.97
#> recovery_time         9.01
#> max_drop_rate      -282.59
#> max_recovery_rate   153.53
#> drop_duration         1.52
#> recovery_duration     2.34
```

``` r

f <- dual_logistic_features(fit)
plot(fit, which = "fit") +
  geom_vline(xintercept = c(f$drop_time, f$recovery_time), linetype = 2, colour = "grey40") +
  annotate("point", x = f$nadir_time, y = f$nadir_rr, size = 3,
           colour = cardio_colors()[["sympathetic"]]) +
  annotate("text", x = f$nadir_time + 1, y = f$nadir_rr - 15, hjust = 0,
           label = sprintf("nadir %.0f ms at %.1f min", f$nadir_rr, f$nadir_time))
```

![](dual-logistic_files/figure-html/unnamed-chunk-7-1.svg)

## Uncertainty with the bootstrap

[`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md)
refits the model on resampled data. The block bootstrap
(`type = "block"`) resamples blocks of residuals and keeps their
autocorrelation, so its intervals are the ones to report.

``` r

set.seed(1)
boot <- boot_RRi_parameters(fit, nboot = 200, type = "block")
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.18 2.23   [795.25, 804.59]
#> 2      beta  -391.13 9.29 [-408.21, -376.84]
#> 3         c     0.84 0.01       [0.82, 0.85]
#> 4    lambda     -2.9 0.18     [-3.27, -2.59]
#> 5       phi    -1.87 0.13     [-2.11, -1.68]
#> 6       tau     5.97 0.02       [5.93, 6.02]
#> 7     delta     3.03 0.06       [2.92, 3.15]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
```

``` r

plot(boot)
```

![](dual-logistic_files/figure-html/unnamed-chunk-9-1.svg)

## Several subjects

Fit each recording and stack the estimates, or let
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
do it for a folder (see [Batch
processing](https://matcasti.github.io/CardioCurveR/articles/batch-processing.md)):

``` r

subjects <- lapply(1:4, function(i) clean_rri(simulate_rri(seed = 100 + i)))
names(subjects) <- paste0("S", 1:4)
estimates <- rri_batch(subjects, fun = function(x) coef(estimate_RRi_curve(x)),
                       clean = FALSE)
estimates[, c("id", "alpha", "beta", "c", "tau", "delta")]
#>   id    alpha      beta         c      tau    delta
#> 1 S1 799.9178 -377.7363 0.8908158 5.993067 2.873597
#> 2 S2 801.4709 -417.3184 0.8578078 6.123239 2.636852
#> 3 S3 788.9495 -351.1810 0.8760318 5.978864 3.038776
#> 4 S4 808.5619 -377.5609 0.8240293 5.998878 3.038123
```

## Reference

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
<https://doi.org/10.1038/s41598-025-93654-6>
