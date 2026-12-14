# Compare models fitted to the same recording

Ranks fits by information criteria, with Akaike weights (the relative
support for each model within the set) and the root mean square error of
the fitted RR or heart rate when available. Use it, for instance, to
choose the order of
[`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md)
or to compare a dual-logistic fit with Huber and least-squares loss.

## Usage

``` r
compare_fits(...)
```

## Arguments

- ...:

  Fitted models with a
  [`stats::logLik()`](https://rdrr.io/r/stats/logLik.html) method (all
  CardioCurveR fits but `spark_fit` and `boot_RRi_fit`, and any other R
  model), or a single named list of them. Names label the rows.

## Value

A data frame sorted by AIC with `model`, `nobs`, `df`, `logLik`, `AIC`,
`BIC`, `delta_AIC`, `weight` and `rmse`.

## Details

Information criteria are only comparable between models fitted to the
same observations; a warning is given when the number of observations
differs. For `RRi_fit` and `hrr_fit` the log-likelihood assumes Gaussian
residuals; for a Huber-loss fit it is an approximation.

## References

Burnham, K. P., & Anderson, D. R. (2004). Multimodel inference:
understanding AIC and BIC in model selection. *Sociological Methods &
Research*, 33(2), 261-304.
[doi:10.1177/0049124104268644](https://doi.org/10.1177/0049124104268644)

## See also

[`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md).

## Examples

``` r
rr <- simulate_ipfm(duration = 300, seed = 1)
compare_fits(order_2 = fit_pointprocess(rr, order = 2, burn_in = 8),
             order_4 = fit_pointprocess(rr, order = 4, burn_in = 8),
             order_8 = fit_pointprocess(rr, order = 8, burn_in = 8))
#>     model nobs df    logLik       AIC       BIC delta_AIC       weight     rmse
#> 1 order_8  366 10 1102.9924 -2185.985 -2146.958    0.0000 1.000000e+00 11.91777
#> 2 order_4  366  6  885.0973 -1758.195 -1734.779  427.7903 1.277989e-93 21.53072
#> 3 order_2  366  4  876.6550 -1745.310 -1729.700  440.6747 2.035642e-96 22.04279

# Huber versus least squares for the dual-logistic curve
x <- clean_rri(simulate_rri(seed = 1))
compare_fits(huber = estimate_RRi_curve(x), l2 = estimate_RRi_curve(x, loss = "l2"))
#>   model nobs df    logLik      AIC      BIC  delta_AIC    weight     rmse
#> 1    l2 1727  8 -8629.745 17275.49 17319.12 0.00000000 0.5068271 35.80252
#> 2 huber 1727  8 -8629.772 17275.54 17319.18 0.05462023 0.4931729 35.80309
```
