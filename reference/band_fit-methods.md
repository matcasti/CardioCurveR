# Methods for BAND fits

Methods for BAND fits

## Usage

``` r
# S3 method for class 'band_fit'
print(x, ...)

# S3 method for class 'band_fit'
summary(object, ...)

# S3 method for class 'band_fit'
coef(object, ...)

# S3 method for class 'band_fit'
vcov(object, ...)

# S3 method for class 'band_fit'
predict(object, newdata = NULL, ...)

# S3 method for class 'band_fit'
plot(x, which = c("mean", "sd", "shares"), ...)

# S3 method for class 'band_fit'
logLik(object, ...)
```

## Arguments

- x, object:

  A `band_fit` object.

- ...:

  Unused.

- newdata:

  Optional vector of times (minutes) for
  [`predict()`](https://rdrr.io/r/stats/predict.html).

- which:

  Panels to draw: `"mean"` (RR with the mean and \\\pm\\ SDNN band),
  `"sd"` (SDNN trajectory) and `"shares"` (observed and fitted band
  shares).

## Value

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly;
[`summary()`](https://rdrr.io/r/base/summary.html) a table of estimates
with standard errors and 95% intervals;
[`coef()`](https://rdrr.io/r/stats/coef.html) and
[`vcov()`](https://rdrr.io/r/stats/vcov.html) the parameters and their
covariance; [`predict()`](https://rdrr.io/r/stats/predict.html) a data
frame with the mean RR, the SDNN and the band shares at each time;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) returns a
`ggplot`/`patchwork` object (drawn when printed).

## Examples

``` r
fit <- fit_band(clean_rri(as_rri(sim_RRi, time_unit = "min")))
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
fit
#> <band_fit> BAND model, two-stage maximum likelihood
#> 
#> Timing   : tau = 5.943 min, delta = 3.112 min, lambda = -3.421 , phi = -1.911 
#> Mean RR  : alpha = 798.99 , beta = -394.06 , c = 0.7404 
#> SDNN     : alpha_s = 47.6 ms, f_s = -0.0339 , c_s = 2 
#> Coupling : c_c = 0.836 , R2 of shares = 0.305 
#> 
#>  band baseline perturbation
#>    lf    0.368        0.737
#>    hf    0.632        0.263
summary(fit)
#> BAND model: stage 1 (mean and SDNN)
#> 
#>            Estimate  Std. Error  z value
#> alpha    7.9899e+02  2.1621e+00 369.5418
#> beta    -3.9406e+02  7.8966e+00 -49.9017
#> c        7.4043e-01  7.5815e-03  97.6626
#> lambda  -3.4210e+00  2.1887e-01 -15.6302
#> phi     -1.9108e+00  1.3057e-01 -14.6339
#> tau      5.9430e+00  2.1930e-02 270.9956
#> delta    3.1117e+00  6.2028e-02  50.1663
#> alpha_s  4.7604e+01  1.1884e+00  40.0568
#> f_s     -3.3901e-02  3.3334e-02  -1.0170
#> c_s      2.0000e+00  1.4077e+00   1.4208
#> 
#> log-likelihood: -10594.92 on 2001 beats
#> 
#> Stage 2 (spectral coupling): c_c = 0.836, R2 = 0.305, 4528 time points
head(predict(fit, newdata = seq(0, 20, by = 2)))
#>   time     mean       sd        lf        hf
#> 1    0 798.9862 47.60446 0.3683959 0.6316041
#> 2    2 798.9860 47.60446 0.3683964 0.6316036
#> 3    4 798.4941 47.60257 0.3688734 0.6311266
#> 4    6 583.6618 46.72851 0.5700488 0.4299512
#> 5    8 439.5885 46.37160 0.7003488 0.2996512
#> 6   10 655.5325 48.76289 0.4722048 0.5277952

# Pick the panels you need and restyle them like any ggplot
plot(fit, which = c("mean", "sd"))
```
