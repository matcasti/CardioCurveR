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
#>     term     estimate   std_error    conf_low    conf_high
#> 1  alpha  789.5350171 1.889239692  785.832175  793.2378589
#> 2   beta -363.9328774 3.843776369 -371.466541 -356.3992141
#> 3      c    0.8752995 0.006321771    0.862909    0.8876899
#> 4 lambda   -2.9452006 0.115849359   -3.172261   -2.7181401
#> 5    phi   -2.2640076 0.091623029   -2.443585   -2.0844297
#> 6    tau    5.9458277 0.014519421    5.917370    5.9742852
#> 7  delta    3.0525052 0.025229223    3.003057    3.1019535

# 90% intervals
tidy_fit(fit, conf_level = 0.90)
#>     term     estimate   std_error     conf_low    conf_high
#> 1  alpha  789.5350171 1.889239692  786.4274944  792.6425399
#> 2   beta -363.9328774 3.843776369 -370.2553269 -357.6104279
#> 3      c    0.8752995 0.006321771    0.8649011    0.8856979
#> 4 lambda   -2.9452006 0.115849359   -3.1357559   -2.7546454
#> 5    phi   -2.2640076 0.091623029   -2.4147141   -2.1133011
#> 6    tau    5.9458277 0.014519421    5.9219454    5.9697100
#> 7  delta    3.0525052 0.025229223    3.0110068    3.0940036

# The same columns for every model, so results stack
rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
rbind(cbind(model = "dual-logistic", tidy_fit(fit)),
      cbind(model = "hrr", tidy_fit(fit_hrr(rr, end = 7.5))))
#>            model   term     estimate   std_error    conf_low    conf_high
#> 1  dual-logistic  alpha  789.5350171 1.889239692  785.832175  793.2378589
#> 2  dual-logistic   beta -363.9328774 3.843776369 -371.466541 -356.3992141
#> 3  dual-logistic      c    0.8752995 0.006321771    0.862909    0.8876899
#> 4  dual-logistic lambda   -2.9452006 0.115849359   -3.172261   -2.7181401
#> 5  dual-logistic    phi   -2.2640076 0.091623029   -2.443585   -2.0844297
#> 6  dual-logistic    tau    5.9458277 0.014519421    5.917370    5.9742852
#> 7  dual-logistic  delta    3.0525052 0.025229223    3.003057    3.1019535
#> 8            hrr hr_inf   72.7723781 0.983609717   70.844538   74.7002177
#> 9            hrr hr_amp   74.6727454 0.970456041   72.770687   76.5748043
#> 10           hrr    tau   98.5770911 4.022410388   90.693312  106.4608706
#> 11           hrr hr_end  134.8144930          NA          NA           NA
#> 12           hrr  hrr30    5.7219811          NA          NA           NA
#> 13           hrr  hrr60   16.7014212          NA          NA           NA
#> 14           hrr hrr120   44.6152432          NA          NA           NA
#> 15           hrr    t30  814.7415972          NA          NA           NA
```
