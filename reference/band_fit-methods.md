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
#> Timing   : tau = 5.982 min, delta = 2.926 min, lambda = -2.796 , phi = -1.843 
#> Mean RR  : alpha = 800.85 , beta = -413.95 , c = 0.7651 
#> SDNN     : alpha_s = 126.5 ms, f_s = -0.437 , c_s = 0.986 
#> Coupling : c_c = 1 , R2 of shares = 0.00358 
#> 
#>  band baseline perturbation
#>    lf    0.449        0.411
#>    hf    0.551        0.589
summary(fit)
#> BAND model: stage 1 (mean and SDNN)
#> 
#>            Estimate  Std. Error  z value
#> alpha    800.846311    5.805066 137.9565
#> beta    -413.947631   20.632840 -20.0626
#> c          0.765088    0.018444  41.4824
#> lambda    -2.795937    0.346386  -8.0717
#> phi       -1.842793    0.284217  -6.4838
#> tau        5.981954    0.053454 111.9084
#> delta      2.925863    0.135613  21.5751
#> alpha_s  126.472342    3.720274  33.9954
#> f_s       -0.437434    0.042755 -10.2313
#> c_s        0.986281    0.082293  11.9850
#> 
#> log-likelihood: -12363.73 on 2001 beats
#> 
#> Stage 2 (spectral coupling): c_c = 1.000, R2 = 0.004, 4528 time points
head(predict(fit, newdata = seq(0, 20, by = 2)))
#>   time     mean        sd        lf        hf
#> 1    0 800.8463 126.47234 0.4485596 0.5514404
#> 2    2 800.8412 126.47169 0.4485590 0.5514410
#> 3    4 799.2670 126.26271 0.4484141 0.5515859
#> 4    6 590.1362  98.36866 0.4295549 0.5704451
#> 5    8 438.4115  79.96748 0.4173078 0.5826922
#> 6   10 666.2772 119.28207 0.4441666 0.5558334

# Pick the panels you need and restyle them like any ggplot
plot(fit, which = c("mean", "sd"))
```
