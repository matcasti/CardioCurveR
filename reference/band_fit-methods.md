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
fit <- fit_band(as_rri(sim_RRi, time_unit = "min"))
fit
#> <band_fit> BAND model, two-stage maximum likelihood
#> 
#> Timing   : tau = 5.982 min, delta = 2.926 min, lambda = -2.795 , phi = -1.846 
#> Mean RR  : alpha = 800.85 , beta = -413.87 , c = 0.765 
#> SDNN     : alpha_s = 126.5 ms, f_s = -0.438 , c_s = 0.985 
#> Coupling : c_c = 1 , R2 of shares = 0.00358 
#> 
#>  band baseline perturbation
#>    lf    0.449        0.411
#>    hf    0.551        0.589
summary(fit)
#> BAND model: stage 1 (mean and SDNN)
#> 
#>            Estimate  Std. Error  z value
#> alpha    800.848057    5.806130 137.9315
#> beta    -413.868215   20.608079 -20.0828
#> c          0.764971    0.018442  41.4809
#> lambda    -2.795264    0.346197  -8.0742
#> phi       -1.846039    0.285061  -6.4759
#> tau        5.981914    0.053459 111.8967
#> delta      2.925775    0.135417  21.6057
#> alpha_s  126.503450    3.720568  34.0011
#> f_s       -0.437605    0.042707 -10.2466
#> c_s        0.985474    0.082185  11.9910
#> 
#> log-likelihood: -12363.73 on 2001 beats
#> 
#> Stage 2 (spectral coupling): c_c = 1.000, R2 = 0.004, 4528 time points
head(predict(fit, newdata = seq(0, 20, by = 2)))
#>   time     mean        sd        lf        hf
#> 1    0 800.8481 126.50345 0.4485552 0.5514448
#> 2    2 800.8429 126.50280 0.4485546 0.5514454
#> 3    4 799.2661 126.29327 0.4484096 0.5515904
#> 4    6 590.1543  98.37798 0.4295624 0.5704376
#> 5    8 438.3630  79.94259 0.4173126 0.5826874
#> 6   10 666.3865 119.29064 0.4441799 0.5558201

# Pick the panels you need and restyle them like any ggplot
plot(fit, which = c("mean", "sd"))
```
