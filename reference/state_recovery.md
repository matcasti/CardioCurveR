# STATE recovery descriptors

Describes how a signal leaves and returns to its resting regime around a
challenge (exercise, orthostatic test, ...), following the STATE
framework (Systems Theory of cardiac-Autonomic Trajectories and
Equilibria). The distance from rest is \\\|x(t) - \bar x\_{rest}\|\\.
Recovery is the earliest entry after the challenge into the tolerance
band \\\delta\\ that is held for at least `tau` seconds. Recovery not
reached within the horizon is right-censored (`returned = FALSE`,
`T_rec = NA`).

## Usage

``` r
state_recovery(x, ...)

# Default S3 method
state_recovery(
  x,
  rest_end,
  challenge_end,
  horizon = NULL,
  tau = 5,
  q = 0.999,
  delta = NULL,
  time,
  ...
)

# S3 method for class 'data.frame'
state_recovery(
  x,
  rest_end,
  challenge_end,
  horizon = NULL,
  tau = 5,
  q = 0.999,
  delta = NULL,
  ...
)

# S3 method for class 'RRi_fit'
state_recovery(
  x,
  rest_end,
  challenge_end,
  horizon = NULL,
  tau = 5,
  q = 0.999,
  delta = NULL,
  ...
)

# S3 method for class 'spark_fit'
state_recovery(
  x,
  rest_end,
  challenge_end,
  horizon = NULL,
  tau = 5,
  q = 0.999,
  delta = NULL,
  ...
)

# S3 method for class 'state_recovery'
plot(x, ...)
```

## Arguments

- x:

  An `rri` object, a data frame with time and RR columns, a numeric
  vector of values (with `time`), an `RRi_fit` from
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
  or a `spark_fit`. For a `spark_fit` the signal is the distance of the
  reconstructed state from the origin, \\\sqrt{x_p^2 + x_s^2}\\.

- ...:

  Not used; a misspelled argument gives a warning.

- rest_end, challenge_end:

  End of the resting segment and of the challenge, in seconds. When both
  are left out for an RR series (or given an `RRi_fit`), they are taken
  from the dual-logistic fit as \\\tau\\ and \\\tau + \delta\\, with a
  message saying so.

- horizon:

  Length of the recovery window after `challenge_end`, in seconds.
  Defaults to the rest of the recording.

- tau:

  Dwell time in seconds that the signal must stay inside the band.

- q:

  Coverage of the tolerance band under the resting Gaussian.

- delta:

  Tolerance, in the units of the signal. Overrides `q`.

- time:

  Sample times in seconds when `x` is a numeric vector.

## Value

A one-row data frame of class `state_recovery` with `rest_mean`,
`rest_sd`, `delta`, `D_max` (largest distance during the challenge),
`returned`, `T_rec` (seconds after `challenge_end`), `horizon` and
`censored`.

## Details

By default \\\delta\\ is the `q`-quantile of the distance under a
Gaussian fit to the resting segment, \\\delta = z\_{(1+q)/2}\\
s\_{rest}\\, because a few minutes of rest cannot support an extreme
empirical quantile. Fix `delta`, `tau`, `horizon` and `q` before looking
at the outcome.

## References

Castillo-Aguilar, M., Mabe-Castro, D., & Núñez-Espinosa, C. (2026). A
systems theory of cardiac-autonomic trajectories and equilibria.
*bioRxiv* (preprint).
[doi:10.64898/2026.11.02.763675](https://doi.org/10.64898/2026.11.02.763675)

## See also

[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
[`simulate_state()`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md),
[`state_params()`](https://matcasti.github.io/CardioCurveR/reference/state_params.md).

## Examples

``` r
set.seed(1)
t <- seq(0, 600, by = 0.8)
rr <- 800 + rnorm(length(t), 0, 20) +
  ifelse(t >= 300 & t <= 420, -250, ifelse(t > 420, -250 * exp(-(t - 420) / 10), 0))
state_recovery(rr, time = t, rest_end = 300, challenge_end = 420, horizon = 120)
#>   rest_mean rest_sd    delta    D_max returned T_rec horizon censored
#> 1  800.6324 19.3764 63.75857 310.7933     TRUE  12.8     120    FALSE

# Without the windows, they come from the dual-logistic fit
state_recovery(as_rri(sim_RRi, time_unit = "min"))
#> Using the dual-logistic fit: rest_end = 359 s (tau), challenge_end = 538 s (tau + delta).
#>   rest_mean  rest_sd    delta    D_max returned     T_rec  horizon censored
#> 1  808.7664 113.9262 374.8771 565.6664     TRUE 0.4220056 660.8022    FALSE
```
