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
#> Timing   : tau = 5.988 min, delta = 2.981 min, lambda = -3.352 , phi = -2.233 
#> Mean RR  : alpha = 815.3 , beta = -404.16 , c = 0.7406 
#> SDNN     : alpha_s = 39.68 ms, f_s = -0.686 , c_s = 0.811 
#> Coupling : c_c = 0.812 , R2 of shares = 0.055 
#> 
#>  band baseline perturbation
#>    lf    0.286        0.383
#>    hf    0.714        0.617
summary(fit)
#> BAND model: stage 1 (mean and SDNN)
#> 
#>            Estimate  Std. Error  z value
#> alpha    8.1530e+02  2.0869e+00  390.669
#> beta    -4.0416e+02  3.3987e+00 -118.917
#> c        7.4058e-01  5.0656e-03  146.199
#> lambda  -3.3518e+00  1.0805e-01  -31.020
#> phi     -2.2329e+00  7.9353e-02  -28.139
#> tau      5.9875e+00  1.0542e-02  567.938
#> delta    2.9812e+00  1.9992e-02  149.118
#> alpha_s  3.9685e+01  1.3554e+00   29.280
#> f_s     -6.8566e-01  2.1520e-02  -31.862
#> c_s      8.1120e-01  4.9544e-02   16.373
#> 
#> log-likelihood: -8468.27 on 1760 beats
#> 
#> Stage 2 (spectral coupling): c_c = 0.812, R2 = 0.055, 4522 time points
head(predict(fit, newdata = seq(0, 20, by = 2)))
#>   time     mean       sd        lf        hf
#> 1    0 815.2959 39.68490 0.2862488 0.7137512
#> 2    2 815.2953 39.68486 0.2862490 0.7137510
#> 3    4 814.7842 39.65048 0.2863722 0.7136278
#> 4    6 609.3814 25.82410 0.3355057 0.6644943
#> 5    8 442.4738 14.78253 0.3746567 0.6253433
#> 6   10 683.2420 32.54118 0.3115569 0.6884431

# Pick the panels you need and restyle them like any ggplot
plot(fit, which = c("mean", "sd"))
```
