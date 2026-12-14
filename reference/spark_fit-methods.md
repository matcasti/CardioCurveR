# Methods for SPARK fits

Methods for SPARK fits

## Usage

``` r
# S3 method for class 'spark_fit'
print(x, ...)

# S3 method for class 'spark_fit'
coef(object, ...)

# S3 method for class 'spark_fit'
summary(object, ...)

# S3 method for class 'spark_fit'
plot(x, which = c("fit", "drives", "phase"), ...)
```

## Arguments

- x, object:

  A `spark_fit` object from
  [`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md).

- ...:

  Unused.

- which:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): any of
  `"fit"` (observed and filtered RR with 95% band), `"drives"`
  (reconstructed drives with 95% bands) and `"phase"` (trajectory over
  the stationary energy landscape).

## Value

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly;
[`summary()`](https://rdrr.io/r/base/summary.html) returns a
`summary.spark_fit` data frame with estimates, delta-method standard
errors (from the numerical Hessian of the MAP objective), 95% intervals
and how each parameter was obtained;
[`coef()`](https://rdrr.io/r/stats/coef.html) returns the named
parameters; [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
returns a `ggplot`/`patchwork` object (drawn when printed).

## Examples

``` r
# \donttest{
sp <- simulate_spark(600, seed = 1)
fit <- fit_spark(sp)
fit
#> <spark_fit> 726 beats, 598.8 s
#>   tau_p (vagal-like)       : 3.76 s
#>   tau_s (sympathetic-like) : 170.8 s
#>   nu0                      : 1.218 Hz (73.1 bpm)
#>   V_p/V_s                  : 1.782
#>   RR jitter                : 2.79 ms
#>   log-likelihood (profiled): 2896.96; start 'default'
summary(fit)
#> SPARK fit (reconstructed vagal-like and sympathetic-like drives)
#> 
#>     parameter  estimate       se    lower     upper             status
#>           nu0   1.21763       NA       NA        NA     profiled (GLS)
#>          sig2   0.00115       NA       NA        NA     profiled (GLS)
#>       kappa_s   0.00586  0.00160  0.00272   0.00900                MAP
#>       kappa_p   0.26584  0.03216  0.20280   0.32888                MAP
#>         tau_s 170.75115 46.73039 79.15959 262.34271            derived
#>         tau_p   3.76163  0.45510  2.86963   4.65362            derived
#>       sigma_s   0.00367       NA       NA        NA           profiled
#>       sigma_p   0.03297       NA       NA        NA derived (spectral)
#>      lambda_P   1.78224       NA       NA        NA    fixed (wavelet)
#>      lambda_R   0.01219  0.00977 -0.00696   0.03134                MAP
#>  jitter_rr_ms   2.78525       NA       NA        NA            derived
#> 
#> Profiled log-likelihood: 2896.96
#> Profiled and fixed parameters are solved exactly and carry no standard error.
plot(fit, which = c("fit", "drives"))

# }
```
