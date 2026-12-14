# Methods for heart rate recovery fits

Methods for heart rate recovery fits

## Usage

``` r
# S3 method for class 'hrr_fit'
summary(object, ...)

# S3 method for class 'hrr_fit'
coef(object, ...)

# S3 method for class 'hrr_fit'
predict(object, newdata = NULL, ...)

# S3 method for class 'hrr_fit'
plot(x, which = c("fit", "t30"), ...)

# S3 method for class 'hrr_fit'
logLik(object, ...)

# S3 method for class 'hrr_fit'
nobs(object, ...)
```

## Arguments

- object, x:

  An `hrr_fit` object from
  [`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md).

- ...:

  Unused.

- newdata:

  Times since the end of exercise (s) at which to predict heart rate; by
  default those of the fit.

- which:

  Panels to draw: `"fit"` (heart rate and exponential fit) and `"t30"`
  (log heart rate over the T30 window).

## Value

[`summary()`](https://rdrr.io/r/base/summary.html) and
[`coef()`](https://rdrr.io/r/stats/coef.html) return the parameters;
[`predict()`](https://rdrr.io/r/stats/predict.html) a numeric vector
(bpm); [`plot()`](https://rdrr.io/r/graphics/plot.default.html) a
`ggplot`/patchwork object.

## Examples

``` r
rec <- fit_hrr(clean_rri(simulate_rri(seed = 1), max_artifacts = 1), end = 7.5)
coef(rec)
#>    hr_inf    hr_amp       tau 
#>  72.84985  73.71324 100.46743 
predict(rec, newdata = c(0, 60, 120))
#> [1] 146.56309 113.41762  95.17615
plot(rec, which = "fit")
```
