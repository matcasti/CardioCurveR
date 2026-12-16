# Estimate the dual-logistic RRi curve (Castillo-Aguilar et al., 2025)

Fits the dual-logistic model of RR interval dynamics during rest,
exercise and recovery (Castillo-Aguilar et al., 2025) with a robust
loss, analytical gradients and optional multi-start optimization.

## Usage

``` r
estimate_RRi_curve(
  time,
  RRi,
  start_params = c(alpha = 800, beta = -380, c = 0.85, lambda = -3, phi = -2, tau = 6,
    delta = 3),
  lower_lim = c(alpha = 300, beta = -750, c = 0.1, lambda = -10, phi = -10, tau =
    min(time), delta = min(time)),
  upper_lim = c(alpha = 2000, beta = -10, c = 2, lambda = -0.1, phi = -0.1, tau =
    max(time), delta = max(time)),
  method = "L-BFGS-B",
  loss = c("huber", "l2"),
  huber_delta = 50,
  n_starts = 10L
)
```

## Arguments

- time:

  A numeric vector of time points (minutes with the default bounds), or
  an [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object / data frame (then `RRi` is left empty and time is converted to
  minutes).

- RRi:

  A numeric vector of RR intervals (ms).

- start_params:

  Named vector of starting values.

- lower_lim, upper_lim:

  Named vectors of box constraints (used by `"L-BFGS-B"` only).

- method:

  Optimizer passed to
  [`stats::optim()`](https://rdrr.io/r/stats/optim.html); `"L-BFGS-B"`
  (default) respects the bounds.

- loss:

  `"huber"` (default, robust to remaining artifacts) or `"l2"` (least
  squares).

- huber_delta:

  Threshold (ms) between quadratic and linear Huber loss.

- n_starts:

  Number of starting points (default 10). Besides `start_params`,
  `n_starts - 1` starts are spread over the bounds with a deterministic
  Halton sequence, and the fit with the lowest loss is kept. The two
  logistic phases overlap, so the loss has local minima and a single
  start can stop in one (set `n_starts = 1` for the behaviour of version
  1.0).

## Value

An object of class `RRi_fit`, a list with:

- data:

  Data frame with `time`, `RRi`, `fitted` and `residual`.

- method:

  Optimizer used.

- parameters:

  Estimated parameters.

- objective_value:

  Final value of the loss.

- convergence:

  Convergence code of
  [`stats::optim()`](https://rdrr.io/r/stats/optim.html) (0 = success).

- vcov:

  Sandwich (M-estimator) covariance of the parameters.

- settings:

  Starting values, bounds, loss and `huber_delta`, reused by
  [`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md).

- diagnostics:

  Character vector of problems found after the fit (empty when none);
  see Details.

Methods: [`print()`](https://rdrr.io/r/base/print.html),
[`summary()`](https://rdrr.io/r/base/summary.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html),
[`coef()`](https://rdrr.io/r/stats/coef.html),
[`vcov()`](https://rdrr.io/r/stats/vcov.html),
[`confint()`](https://rdrr.io/r/stats/confint.html),
[`fitted()`](https://rdrr.io/r/stats/fitted.values.html),
[`residuals()`](https://rdrr.io/r/stats/residuals.html),
[`predict()`](https://rdrr.io/r/stats/predict.html) and
[`nobs()`](https://rdrr.io/r/stats/nobs.html); see also
[`dual_logistic_features()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic_features.md).

## Details

The model is

\$\$ RRi(t) = \alpha + \frac{\beta}{1 + e^{\lambda (t - \tau)}} -
\frac{c \cdot \beta}{1 + e^{\phi (t - \tau - \delta)}} \$\$

- \\\alpha\\:

  Baseline RRi (ms) before the drop.

- \\\beta\\:

  Amplitude of the drop (ms, negative).

- \\\lambda\\:

  Steepness of the drop (1/time, negative).

- \\\tau\\:

  Time at the centre of the drop.

- \\c\\:

  Proportion of the drop that is recovered.

- \\\phi\\:

  Steepness of the recovery (1/time, negative).

- \\\delta\\:

  Delay from the drop to the centre of the recovery.

**Checks after the fit.** The model expects a rest period, a drop and a
recovery. When fewer than 5% of the beats fall before \\\tau\\, or after
\\\tau + \delta\\, the recording probably lacks the rest or the
recovery, and the function warns. It also warns when a parameter ends at
one of its bounds, which usually means that the bound, or the recording,
does not fit the protocol. The same messages are kept in `$diagnostics`
and shown by [`print()`](https://rdrr.io/r/base/print.html).

The gradient of the loss is computed analytically, so the optimizer does
not rely on finite differences. The covariance is the exact asymptotic
covariance of an M-estimator, \\A^{-1} B A^{-1}\\ with \\A = J^T
\mathrm{diag}(\psi'(r)) J\\ and \\B = J^T \mathrm{diag}(\psi(r)^2) J\\,
where \\J\\ is the Jacobian of the model and \\\psi\\ the derivative of
the loss. For least squares it is the heteroscedasticity-consistent
(HC0) covariance. Standard errors ignore autocorrelation of the
residuals, so they are optimistic for beat-to-beat data; prefer
[`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md)
for inference, and treat parameters at a bound with caution.

The default starting values and bounds suit a rest-exercise-recovery
test with time in minutes; adjust them for other protocols.

## References

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
[doi:10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)

Huber, P. J. (1964). Robust estimation of a location parameter. *The
Annals of Mathematical Statistics*, 35(1), 73-101.
[doi:10.1214/aoms/1177703732](https://doi.org/10.1214/aoms/1177703732)

## See also

[`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md),
[`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md),
[`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md),
and
[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
for many recordings.

## Examples

``` r
true_params <- c(alpha = 800, beta = -300, c = 0.80,
                 lambda = -3, phi = -1, tau = 6, delta = 3)
time_vec <- seq(0, 20, by = 0.01)
set.seed(1234)
RRi_simulated <- dual_logistic(time_vec, true_params) +
  rnorm(length(time_vec), sd = 30)

fit <- estimate_RRi_curve(time = time_vec, RRi = RRi_simulated)
fit
#> RRi_fit Object
#> Optimization Method: L-BFGS-B 
#> Estimated Parameters:
#>       alpha        beta           c      lambda         phi         tau 
#>  800.179397 -294.331927    0.797985   -3.071095   -1.031995    5.976790 
#>       delta 
#>    3.111951 
#> Objective Value (Huber loss): 852816.2
#> Convergence Code: 0 
summary(fit)
#> Summary of RRi_fit Object
#> Optimization Method: L-BFGS-B 
#> Estimated Parameters:
#>          Estimate Std. Error z value Pr(>|z|)    
#> alpha   800.17940    1.39593  573.22   <2e-16 ***
#> beta   -294.33193   10.87693  -27.06   <2e-16 ***
#> c         0.79799    0.01043   76.53   <2e-16 ***
#> lambda   -3.07110    0.18063  -17.00   <2e-16 ***
#> phi      -1.03199    0.06601  -15.63   <2e-16 ***
#> tau       5.97679    0.02093  285.56   <2e-16 ***
#> delta     3.11195    0.12931   24.07   <2e-16 ***
#> (Sandwich standard errors; they ignore autocorrelation, see boot_RRi_parameters())
#> 
#> Objective Value (Huber loss): 852816.2
#> Residual Sum of Squares (RSS): 1758806 
#> Total Sum of Squares (TSS): 12795299 
#> R-squared: 0.8625 
#> Root Mean Squared Error (RMSE): 29.6  ms 
#> Mean Absolute Percentage Error (MAPE): 3.3  % 
#> Number of observations: 2001 
#> Convergence Code: 0 
confint(fit)
#>              2.5 %       97.5 %
#> alpha   797.443421  802.9153718
#> beta   -315.650311 -273.0135424
#> c         0.777549    0.8184210
#> lambda   -3.425127   -2.7170629
#> phi      -1.161365   -0.9026242
#> tau       5.935769    6.0178116
#> delta     2.858500    3.3654022
dual_logistic_features(fit)
#>   baseline_rr exercise_rr recovery_rr nadir_rr nadir_time drop_amplitude
#> 1    800.1794    505.8475    740.7199 541.6065   7.126662      -294.3319
#>   recovery_amplitude recovery_fraction drop_time recovery_time max_drop_rate
#> 1           234.8725          0.797985   5.97679      9.088742     -225.9803
#>   max_recovery_rate drop_duration recovery_duration
#> 1          60.59678      1.430906          4.258209
plot(fit)

```
