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
fit
#> <band_fit> BAND model, two-stage maximum likelihood
#> 
#> Timing   : tau = 5.988 min, delta = 2.981 min, lambda = -3.351 , phi = -2.232 
#> Mean RR  : alpha = 815.31 , beta = -404.19 , c = 0.7406 
#> SDNN     : alpha_s = 39.75 ms, f_s = -0.686 , c_s = 0.809 
#> Coupling : c_c = 0.812 , R2 of shares = 0.055 
#> 
#>  band baseline perturbation
#>    lf    0.286        0.383
#>    hf    0.714        0.617
summary(fit)
#> BAND model: stage 1 (mean and SDNN)
#> 
#>            Estimate  Std. Error  z value
#> alpha    8.1531e+02  2.0901e+00  390.078
#> beta    -4.0419e+02  3.4025e+00 -118.793
#> c        7.4058e-01  5.0694e-03  146.089
#> lambda  -3.3513e+00  1.0814e-01  -30.991
#> phi     -2.2323e+00  7.9334e-02  -28.138
#> tau      5.9875e+00  1.0552e-02  567.439
#> delta    2.9811e+00  1.9998e-02  149.075
#> alpha_s  3.9746e+01  1.3596e+00   29.233
#> f_s     -6.8636e-01  2.1483e-02  -31.950
#> c_s      8.0935e-01  4.9439e-02   16.371
#> 
#> log-likelihood: -8468.27 on 1760 beats
#> 
#> Stage 2 (spectral coupling): c_c = 0.812, R2 = 0.055, 4522 time points
head(predict(fit, newdata = seq(0, 20, by = 2)))
#>   time     mean       sd        lf        hf
#> 1    0 815.3073 39.74558 0.2862491 0.7137509
#> 2    2 815.3067 39.74554 0.2862492 0.7137508
#> 3    4 814.7951 39.71104 0.2863726 0.7136274
#> 4    6 609.3858 25.85004 0.3355074 0.6644926
#> 5    8 442.4778 14.77622 0.3746572 0.6253428
#> 6   10 683.2318 32.53705 0.3115590 0.6884410

# Pick the panels you need and restyle them like any ggplot
plot(fit, which = c("mean", "sd"))
```
