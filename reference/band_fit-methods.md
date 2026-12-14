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
#> Timing   : tau = 5.943 min, delta = 3.111 min, lambda = -3.42 , phi = -1.907 
#> Mean RR  : alpha = 799.01 , beta = -394.24 , c = 0.7405 
#> SDNN     : alpha_s = 47.6 ms, f_s = -0.0336 , c_s = 2 
#> Coupling : c_c = 0.836 , R2 of shares = 0.305 
#> 
#>  band baseline perturbation
#>    lf    0.368        0.737
#>    hf    0.632        0.263
summary(fit)
#> BAND model: stage 1 (mean and SDNN)
#> 
#>            Estimate  Std. Error  z value
#> alpha    7.9901e+02  2.1623e+00 369.5122
#> beta    -3.9424e+02  7.9217e+00 -49.7672
#> c        7.4054e-01  7.5868e-03  97.6095
#> lambda  -3.4197e+00  2.1904e-01 -15.6124
#> phi     -1.9066e+00  1.3020e-01 -14.6439
#> tau      5.9433e+00  2.1955e-02 270.7008
#> delta    3.1108e+00  6.2194e-02  50.0171
#> alpha_s  4.7604e+01  1.1837e+00  40.2155
#> f_s     -3.3629e-02  3.2717e-02  -1.0279
#> c_s      2.0000e+00  1.3918e+00   1.4370
#> 
#> log-likelihood: -10594.92 on 2001 beats
#> 
#> Stage 2 (spectral coupling): c_c = 0.836, R2 = 0.305, 4528 time points
head(predict(fit, newdata = seq(0, 20, by = 2)))
#>   time     mean       sd        lf        hf
#> 1    0 799.0080 47.60379 0.3683924 0.6316076
#> 2    2 799.0079 47.60380 0.3683929 0.6316071
#> 3    4 798.5152 47.60192 0.3688710 0.6311290
#> 4    6 583.6806 46.73537 0.5700501 0.4299499
#> 5    8 439.6225 46.38277 0.7003064 0.2996936
#> 6   10 655.4321 48.75190 0.4723101 0.5276899

# Pick the panels you need and restyle them like any ggplot
plot(fit, which = c("mean", "sd"))
```
