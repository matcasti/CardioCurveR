# Methods for dual-logistic fits

Print, summarize, plot and query `RRi_fit` objects returned by
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md).

## Usage

``` r
# S3 method for class 'RRi_fit'
print(x, ...)

# S3 method for class 'RRi_fit'
summary(object, ...)

# S3 method for class 'summary.RRi_fit'
print(x, ...)

# S3 method for class 'RRi_fit'
plot(x, which = c("fit", "residuals", "histogram"), band = TRUE, ...)

# S3 method for class 'RRi_fit'
coef(object, ...)

# S3 method for class 'RRi_fit'
vcov(object, ...)

# S3 method for class 'RRi_fit'
confint(object, parm, level = 0.95, ...)

# S3 method for class 'RRi_fit'
fitted(object, ...)

# S3 method for class 'RRi_fit'
residuals(object, ...)

# S3 method for class 'RRi_fit'
nobs(object, ...)

# S3 method for class 'RRi_fit'
predict(object, newdata = NULL, se.fit = FALSE, ...)

# S3 method for class 'RRi_fit'
logLik(object, ...)
```

## Arguments

- x, object:

  An object of class `RRi_fit`.

- ...:

  Unused.

- which:

  For [`plot()`](https://rdrr.io/r/graphics/plot.default.html): any of
  `"fit"`, `"residuals"` and `"histogram"`.

- band:

  Draw the 95% confidence band of the curve in the `"fit"` panel (needs
  a covariance matrix).

- parm, level:

  For [`confint()`](https://rdrr.io/r/stats/confint.html): parameters
  and confidence level.

- newdata:

  For [`predict()`](https://rdrr.io/r/stats/predict.html): a numeric
  vector of times or a data frame with a `time` column. Defaults to the
  fitted times.

- se.fit:

  For [`predict()`](https://rdrr.io/r/stats/predict.html): also return
  standard errors (delta method).

## Value

- [`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly.

- [`summary()`](https://rdrr.io/r/base/summary.html) returns a
  `summary.RRi_fit` list with the parameters, a `coefficients` table
  (estimate, standard error, z and p value), RSS, TSS, `R_squared`,
  RMSE, MAPE, `n` and the convergence code.

- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) returns the
  selected panels as a `ggplot`/`patchwork` object (drawn when printed).

- [`coef()`](https://rdrr.io/r/stats/coef.html),
  [`vcov()`](https://rdrr.io/r/stats/vcov.html),
  [`fitted()`](https://rdrr.io/r/stats/fitted.values.html),
  [`residuals()`](https://rdrr.io/r/stats/residuals.html) and
  [`nobs()`](https://rdrr.io/r/stats/nobs.html) return the usual
  quantities.

- [`confint()`](https://rdrr.io/r/stats/confint.html) returns a matrix
  of Wald intervals (see
  [`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md)
  for bootstrap intervals).

- [`predict()`](https://rdrr.io/r/stats/predict.html) returns a numeric
  vector, or with `se.fit = TRUE` a data frame with `time`, `fit` and
  `se`.

## Examples

``` r
fit <- estimate_RRi_curve(sim_RRi$time, sim_RRi$RRi_simulated)
coef(fit)
#>       alpha        beta           c      lambda         phi         tau 
#>  800.307005 -400.357569    0.757533   -3.109080   -1.793352    5.975437 
#>       delta 
#>    3.016898 
confint(fit)
#>               2.5 %       97.5 %
#> alpha   795.4405982  805.1734111
#> beta   -423.2503223 -377.4648158
#> c         0.7383564    0.7767096
#> lambda   -3.5790270   -2.6391339
#> phi      -2.1183802   -1.4683235
#> tau       5.9134769    6.0373966
#> delta     2.8348680    3.1989290
head(predict(fit, newdata = seq(0, 20, by = 0.5), se.fit = TRUE))
#>   time      fit       se
#> 1  0.0 800.3070 2.482908
#> 2  0.5 800.3071 2.482908
#> 3  1.0 800.3071 2.482899
#> 4  1.5 800.3071 2.482837
#> 5  2.0 800.3064 2.482526
#> 6  2.5 800.3015 2.481127
plot(fit, which = "fit")

```
