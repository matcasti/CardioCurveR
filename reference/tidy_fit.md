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
#> 1  alpha  789.5485428 1.889454831  785.8452794  793.251806
#> 2   beta -364.0032748 3.848178349 -371.5455657 -356.460984
#> 3      c    0.8752946 0.006321233    0.8629052    0.887684
#> 4 lambda   -2.9432492 0.115768169   -3.1701506   -2.716348
#> 5    phi   -2.2629645 0.091584866   -2.4424675   -2.083461
#> 6    tau    5.9458840 0.014526287    5.9174130    5.974355
#> 7  delta    3.0522862 0.025248547    3.0027999    3.101772

# 90% intervals
tidy_fit(fit, conf_level = 0.90)
#>     term     estimate   std_error     conf_low    conf_high
#> 1  alpha  789.5485428 1.889454831  786.4406661  792.6564194
#> 2   beta -364.0032748 3.848178349 -370.3329649 -357.6735846
#> 3      c    0.8752946 0.006321233    0.8648971    0.8856921
#> 4 lambda   -2.9432492 0.115768169   -3.1336709   -2.7528275
#> 5    phi   -2.2629645 0.091584866   -2.4136082   -2.1123208
#> 6    tau    5.9458840 0.014526287    5.9219903    5.9697776
#> 7  delta    3.0522862 0.025248547    3.0107560    3.0938164

# The same columns for every model, so results stack
rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
rbind(cbind(model = "dual-logistic", tidy_fit(fit)),
      cbind(model = "hrr", tidy_fit(fit_hrr(rr, end = 7.5))))
#>            model   term     estimate   std_error     conf_low   conf_high
#> 1  dual-logistic  alpha  789.5485428 1.889454831  785.8452794  793.251806
#> 2  dual-logistic   beta -364.0032748 3.848178349 -371.5455657 -356.460984
#> 3  dual-logistic      c    0.8752946 0.006321233    0.8629052    0.887684
#> 4  dual-logistic lambda   -2.9432492 0.115768169   -3.1701506   -2.716348
#> 5  dual-logistic    phi   -2.2629645 0.091584866   -2.4424675   -2.083461
#> 6  dual-logistic    tau    5.9458840 0.014526287    5.9174130    5.974355
#> 7  dual-logistic  delta    3.0522862 0.025248547    3.0027999    3.101772
#> 8            hrr hr_inf   72.7723781 0.983609717   70.8445384   74.700218
#> 9            hrr hr_amp   74.6727454 0.970456041   72.7706865   76.574804
#> 10           hrr    tau   98.5770911 4.022410388   90.6933116  106.460871
#> 11           hrr hr_end  134.8144930          NA           NA          NA
#> 12           hrr  hrr30    5.7219811          NA           NA          NA
#> 13           hrr  hrr60   16.7014212          NA           NA          NA
#> 14           hrr hrr120   44.6152432          NA           NA          NA
#> 15           hrr    t30  814.7415972          NA           NA          NA
```
