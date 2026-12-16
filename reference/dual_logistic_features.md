# Derived physiological features of a dual-logistic curve

Turns the seven parameters of the dual-logistic model into quantities
that are easier to report: RRi levels at each phase, amplitudes, rates
and durations of the drop and of the recovery.

## Usage

``` r
dual_logistic_features(x)
```

## Arguments

- x:

  An `RRi_fit` object (see
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md))
  or a named vector of the seven parameters.

## Value

A one-row data frame with:

- baseline_rr:

  \\\alpha\\, RRi before the drop (ms).

- exercise_rr:

  \\\alpha + \beta\\, RRi plateau after the drop if the recovery started
  much later (ms).

- recovery_rr:

  \\\alpha + \beta (1 - c)\\, final RRi (ms).

- nadir_rr, nadir_time:

  Lowest RRi of the curve and its time, found between \\\tau -
  5/\|\lambda\|\\ and \\\tau + \delta\\.

- drop_amplitude:

  \\\beta\\ (ms).

- recovery_amplitude:

  \\-c\beta\\ (ms).

- recovery_fraction:

  \\c\\.

- drop_time, recovery_time:

  \\\tau\\ and \\\tau + \delta\\.

- max_drop_rate:

  Steepest slope of the drop, \\-\beta\lambda/4\\ (ms per time unit,
  negative).

- max_recovery_rate:

  Steepest slope of the recovery, \\c\beta\phi/4\\ (ms per time unit,
  positive).

- drop_duration, recovery_duration:

  10-90% duration of each logistic phase, \\2\ln 9/\|\lambda\|\\ and
  \\2\ln 9/\|\phi\|\\.

Rates and durations are in the time unit of the fit (minutes by
default).

## See also

[`dual_logistic()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic.md),
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md).

## Examples

``` r
p <- c(alpha = 800, beta = -300, c = 0.8, lambda = -3, phi = -1, tau = 6, delta = 3)
dual_logistic_features(p)
#>   baseline_rr exercise_rr recovery_rr nadir_rr nadir_time drop_amplitude
#> 1         800         500         740 541.8309   7.136255           -300
#>   recovery_amplitude recovery_fraction drop_time recovery_time max_drop_rate
#> 1                240               0.8         6             9          -225
#>   max_recovery_rate drop_duration recovery_duration
#> 1                60      1.464816          4.394449

# From a fitted curve
fit <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
dual_logistic_features(coef(fit))
#>   baseline_rr exercise_rr recovery_rr nadir_rr nadir_time drop_amplitude
#> 1    816.6551    411.0656    709.9535 423.9364    7.34385      -405.5895
#>   recovery_amplitude recovery_fraction drop_time recovery_time max_drop_rate
#> 1           298.8879         0.7369222   5.97867      8.962891     -320.9531
#>   max_recovery_rate drop_duration recovery_duration
#> 1          168.5675       1.38832          1.947955

# Compare two people: a deeper drop and a slower recovery
p2 <- replace(p, c("beta", "phi"), c(-400, -0.5))
rbind(p1 = dual_logistic_features(p), p2 = dual_logistic_features(p2))
#>    baseline_rr exercise_rr recovery_rr nadir_rr nadir_time drop_amplitude
#> p1         800         500         740 541.8309   7.136255           -300
#> p2         800         400         720 503.1180   7.181396           -400
#>    recovery_amplitude recovery_fraction drop_time recovery_time max_drop_rate
#> p1                240               0.8         6             9          -225
#> p2                320               0.8         6             9          -300
#>    max_recovery_rate drop_duration recovery_duration
#> p1                60      1.464816          4.394449
#> p2                40      1.464816          8.788898
```
