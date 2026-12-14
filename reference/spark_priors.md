# SPARK prior specification

Prior hyperparameters of the SPARK model (see
[`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md)).
Log-normal priors are built from central intervals: the bounds given
here contain `ci_coverage` of the prior mass.

## Usage

``` r
spark_priors(
  tau_p_bounds = c(3, 6),
  tau_s_bounds = c(100, 300),
  ci_coverage = 0.95,
  topo_target_ratio = 20,
  topo_prior_weight = 10,
  jitter_bounds_ms = c(0.5, 20),
  lf_lower_hz = 0.04,
  lf_upper_hz = 0.15,
  hf_upper_hz = 0.4,
  crossover_hz = 0.1,
  sns_leakage_at_boundary = 0.05,
  lower_lf_vagal_fraction = 0.25,
  cwt_fs = 4
)

# S3 method for class 'spark_priors'
print(x, ...)
```

## Arguments

- tau_p_bounds:

  Central interval (s) of the time constant of the fast, vagal-like
  drive.

- tau_s_bounds:

  Central interval (s) of the time constant of the slow,
  sympathetic-like drive.

- ci_coverage:

  Prior mass inside the bounds above.

- topo_target_ratio:

  Mode of the ratio `kp / ks` implied by the Beta prior on the
  separation \\U = (k_p - k_s)/(k_p + k_s)\\.

- topo_prior_weight:

  Concentration of that Beta prior.

- jitter_bounds_ms:

  Central interval (ms) of the RR timing jitter.

- lf_lower_hz, lf_upper_hz, hf_upper_hz:

  Spectral band limits (Hz).

- crossover_hz:

  Frequency where the vagal-like and sympathetic-like spectral weights
  cross.

- sns_leakage_at_boundary:

  Sympathetic-like weight at `lf_upper_hz`.

- lower_lf_vagal_fraction:

  Floor of the vagal-like weight at low frequencies: the vagal-like
  weight is floor + (1 - floor) L(f) and the sympathetic-like weight
  (1 - floor)(1 - L(f)), with L the logistic transition at
  `crossover_hz`.

- cwt_fs:

  Resampling rate (Hz) of the wavelet transform.

- x:

  A `spark_priors` object (for
  [`print()`](https://rdrr.io/r/base/print.html)).

- ...:

  Unused.

## Value

A `spark_priors` object: the validated settings plus derived constants
(log-normal means and SDs, Beta shape terms, spectral slope).

## See also

[`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md),
[`spark_control()`](https://matcasti.github.io/CardioCurveR/reference/spark_control.md).

## Examples

``` r
spark_priors()
#> SPARK priors
#>   tau_p (vagal-like)       : 3-6 s (log-normal, 95% central)
#>   tau_s (sympathetic-like) : 100-300 s
#>   RR jitter                : 0.5-20 ms
#>   Separation kp/ks         : mode 20 (Beta weight 10)
#>   Spectral partition       : 0.04-0.15-0.4 Hz, crossover 0.1 Hz
spark_priors(tau_p_bounds = c(2, 8))
#> SPARK priors
#>   tau_p (vagal-like)       : 2-8 s (log-normal, 95% central)
#>   tau_s (sympathetic-like) : 100-300 s
#>   RR jitter                : 0.5-20 ms
#>   Separation kp/ks         : mode 20 (Beta weight 10)
#>   Spectral partition       : 0.04-0.15-0.4 Hz, crossover 0.1 Hz
```
