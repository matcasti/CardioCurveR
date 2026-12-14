# Parameters of any CardioCurveR fit as a tidy data frame

One format for every model in the package: a row per parameter with its
estimate, standard error and confidence interval. Bootstrap fits use
percentile intervals; the others use Wald intervals (estimate +/- z \*
SE).

## Usage

``` r
tidy_fit(x, conf_level = 0.95, ...)
```

## Arguments

- x:

  A fitted model: `RRi_fit`
  ([`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)),
  `boot_RRi_fit`
  ([`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md)),
  `band_fit`
  ([`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)),
  `spark_fit`
  ([`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md)),
  `hrr_fit`
  ([`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md))
  or `pp_fit`
  ([`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md)).

- conf_level:

  Confidence level of the intervals.

- ...:

  Unused.

## Value

A data frame with `term`, `estimate`, `std_error`, `conf_low` and
`conf_high`.

## See also

[`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md)
for a table ready for a paper,
[`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md).

## Examples

``` r
fit <- estimate_RRi_curve(clean_rri(simulate_rri(seed = 1)))
tidy_fit(fit)
#>     term     estimate   std_error     conf_low    conf_high
#> 1  alpha  799.0597421 2.244649890  794.6603091  803.4591750
#> 2   beta -379.7817318 4.763216265 -389.1174641 -370.4459994
#> 3      c    0.8524229 0.006794671    0.8391056    0.8657402
#> 4 lambda   -2.9956729 0.118825729   -3.2285670   -2.7627788
#> 5    phi   -2.0153414 0.086902890   -2.1856679   -1.8450149
#> 6    tau    5.9982736 0.014497033    5.9698600    6.0266873
#> 7  delta    2.9853630 0.031531470    2.9235624    3.0471635

# 90% intervals
tidy_fit(fit, conf_level = 0.90)
#>     term     estimate   std_error     conf_low    conf_high
#> 1  alpha  799.0597421 2.244649890  795.3676215  802.7518626
#> 2   beta -379.7817318 4.763216265 -387.6165253 -371.9469382
#> 3      c    0.8524229 0.006794671    0.8412467    0.8635992
#> 4 lambda   -2.9956729 0.118825729   -3.1911238   -2.8002220
#> 5    phi   -2.0153414 0.086902890   -2.1582839   -1.8723989
#> 6    tau    5.9982736 0.014497033    5.9744281    6.0221191
#> 7  delta    2.9853630 0.031531470    2.9334983    3.0372276

# The same columns for every model, so results stack
rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
rbind(cbind(model = "dual-logistic", tidy_fit(fit)),
      cbind(model = "hrr", tidy_fit(fit_hrr(rr, end = 7.5))))
#>            model   term     estimate   std_error     conf_low    conf_high
#> 1  dual-logistic  alpha  799.0597421 2.244649890  794.6603091  803.4591750
#> 2  dual-logistic   beta -379.7817318 4.763216265 -389.1174641 -370.4459994
#> 3  dual-logistic      c    0.8524229 0.006794671    0.8391056    0.8657402
#> 4  dual-logistic lambda   -2.9956729 0.118825729   -3.2285670   -2.7627788
#> 5  dual-logistic    phi   -2.0153414 0.086902890   -2.1856679   -1.8450149
#> 6  dual-logistic    tau    5.9982736 0.014497033    5.9698600    6.0266873
#> 7  dual-logistic  delta    2.9853630 0.031531470    2.9235624    3.0471635
#> 8            hrr hr_inf   72.8498467 1.023954332   70.8429331   74.8567603
#> 9            hrr hr_amp   73.7132427 0.992261627   71.7684456   75.6580397
#> 10           hrr    tau  100.4674292 4.254309207   92.1291364  108.8057221
#> 11           hrr hr_end  136.4758211          NA           NA           NA
#> 12           hrr  hrr30    2.6027527          NA           NA           NA
#> 13           hrr  hrr60   17.3386705          NA           NA           NA
#> 14           hrr hrr120   43.5694523          NA           NA           NA
#> 15           hrr    t30  649.5449006          NA           NA           NA
```
