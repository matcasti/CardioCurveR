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
```
