# Summary method for boot_RRi_fit objects

Computes summary statistics for each estimated parameter across the
bootstrap replicates. For each parameter, the summary includes the mean,
standard deviation, and the 2.5%, 50%, and 97.5% quantiles.

## Usage

``` r
# S3 method for class 'boot_RRi_fit'
summary(object, robust = TRUE, ...)
```

## Arguments

- object:

  An object of class "boot_RRi_fit".

- robust:

  Logical. If TRUE (default) then uses median and MAD as centrality and
  dispersion measures. If FALSE then uses mean and standard deviation
  instead.

- ...:

  Additional arguments (unused).

## Value

A list with summary statistics for each parameter.

## Examples

``` r
# \donttest{
fit <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
boot <- boot_RRi_parameters(fit, nboot = 50)
boot
#> Bootstrap RRi Parameter Estimates
#> Number of bootstrap replicates: 50 
#> Preview of estimated parameters (first 6 replicates):
#>   nboot    alpha      beta         c    lambda       phi      tau    delta
#> 1     1 801.6407 -399.0848 0.7460998 -3.031205 -1.966201 5.976813 3.081057
#> 2     2 802.7076 -421.0421 0.7635028 -2.700489 -1.642470 6.014179 2.897454
#> 3     3 803.3495 -420.6048 0.7661187 -2.810285 -1.645225 5.984925 2.983178
#> 4     4 796.2553 -402.7145 0.7715768 -2.869698 -1.760055 5.991796 2.936378
#> 5     5 798.1793 -401.5079 0.7628341 -3.112407 -1.701870 6.001741 3.020939
#> 6     6 802.5262 -397.7989 0.7490757 -3.315686 -1.872441 5.965260 3.099249
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE            95% CI
#> 1     alpha   800.57 2.66  [796.34, 803.31]
#> 2      beta  -400.32 1.98 [-423.3, -388.57]
#> 3         c     0.76 0.01      [0.74, 0.77]
#> 4    lambda    -3.11 0.22    [-3.53, -2.72]
#> 5       phi    -1.77 0.14    [-1.97, -1.56]
#> 6       tau     5.97 0.02      [5.93, 6.02]
#> 7     delta     3.02 0.06      [2.86, 3.16]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
