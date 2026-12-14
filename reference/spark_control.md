# SPARK filter and optimizer settings

SPARK filter and optimizer settings

## Usage

``` r
spark_control(
  jump_threshold = 0.25,
  jump_power = 10,
  lik_gate_max = 100,
  lR_start = 0.001,
  kp_gap_floor = 0.05,
  maxit = 1000,
  diag_gate_max = 1.5,
  pacf_lag_max = 40
)

# S3 method for class 'spark_control'
print(x, ...)
```

## Arguments

- jump_threshold:

  Relative RR jump at which the artifact gate starts to inflate the
  jitter variance.

- jump_power:

  Steepness of the gate: the multiplier is \\1 +
  (J/\text{jump\\threshold})^{\text{jump\\power}}\\.

- lik_gate_max:

  Beats with a multiplier at or above this value are left out of
  \\\sigma^2\\ and of the likelihood.

- lR_start:

  Start value of \\\lambda_R\\ (default start).

- kp_gap_floor:

  Floor of `kp - ks` in the default start.

- maxit:

  BFGS iteration cap.

- diag_gate_max:

  Beats with a multiplier at or above this value are left out of the
  diagnostics.

- pacf_lag_max:

  Largest PACF lag in the diagnostics.

- x:

  A `spark_control` object (for
  [`print()`](https://rdrr.io/r/base/print.html)).

- ...:

  Unused.

## Value

A `spark_control` object.

## See also

[`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md),
[`spark_priors()`](https://matcasti.github.io/CardioCurveR/reference/spark_priors.md).

## Examples

``` r
spark_control(jump_threshold = 0.2)
#> SPARK control
#>   jump_threshold : 0.2
#>   jump_power     : 10
#>   lik_gate_max   : 100
#>   lR_start       : 0.001
#>   kp_gap_floor   : 0.05
#>   maxit          : 1000
#>   diag_gate_max  : 1.5
#>   pacf_lag_max   : 40

# Fewer iterations for a quick look, passed to fit_spark()
ctl <- spark_control(maxit = 200)
fit <- fit_spark(simulate_spark(120, seed = 1), control = ctl)
fit
#> <spark_fit> 139 beats, 118.5 s
#>   tau_p (vagal-like)       : 4.42 s
#>   tau_s (sympathetic-like) : 161.8 s
#>   nu0                      : 1.172 Hz (70.3 bpm)
#>   V_p/V_s                  : 1.089
#>   RR jitter                : 4.96 ms
#>   log-likelihood (profiled): 553.66; start 'default'
```
