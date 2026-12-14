# Methods for point-process fits

Methods for point-process fits

## Usage

``` r
# S3 method for class 'pp_fit'
coef(object, ...)

# S3 method for class 'pp_fit'
summary(object, ...)

# S3 method for class 'pp_fit'
logLik(object, ...)

# S3 method for class 'pp_fit'
nobs(object, ...)

# S3 method for class 'pp_fit'
plot(x, which = c("rr", "hr", "ks"), ...)
```

## Arguments

- object, x:

  A `pp_fit` object from
  [`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md).

- ...:

  Unused.

- which:

  Panels to draw: `"rr"` (observed RR with the instantaneous mean +/- 1
  SD), `"hr"` (instantaneous heart rate mean and SD) and `"ks"`
  (Kolmogorov-Smirnov plot of the rescaled times with 95% bounds).

## Value

[`coef()`](https://rdrr.io/r/stats/coef.html) a named vector;
[`summary()`](https://rdrr.io/r/base/summary.html) a data frame of
estimates and standard errors;
[`logLik()`](https://rdrr.io/r/stats/logLik.html) a `logLik` object;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) a
`ggplot`/patchwork object.

## Examples

``` r
pp <- fit_pointprocess(simulate_ipfm(duration = 300, jitter = 15, seed = 1), order = 4)
summary(pp)
#>     term    estimate   std_error     conf_low    conf_high
#> 1 theta0   0.4888329  0.05650367   0.37808569   0.59958008
#> 2 theta1   0.6720968  0.05155191   0.57105509   0.77313856
#> 3 theta2  -0.2832878  0.06116866  -0.40317834  -0.16339719
#> 4 theta3  -0.1655005  0.06100999  -0.28508009  -0.04592092
#> 5 theta4   0.1662273  0.05119626   0.06588264   0.26657196
#> 6 lambda 756.6168113 55.62757430 647.58676566 865.64685691
AIC(pp)
#> [1] -1638.227
plot(pp, which = "ks")
```
