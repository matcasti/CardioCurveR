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
#>     term     estimate   std_error     conf_low   conf_high
#> 1  alpha  799.0597388 2.244568960  794.6604645  803.459013
#> 2   beta -379.7398183 4.759606216 -389.0684751 -370.411162
#> 3      c    0.8524063 0.006794865    0.8390886    0.865724
#> 4 lambda   -2.9967660 0.118867403   -3.2297419   -2.763790
#> 5    phi   -2.0158504 0.086914973   -2.1862006   -1.845500
#> 6    tau    5.9981892 0.014492076    5.9697853    6.026593
#> 7  delta    2.9856359 0.031517029    2.9238637    3.047408
```
