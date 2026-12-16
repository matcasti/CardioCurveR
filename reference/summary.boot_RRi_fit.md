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
#> 1     1 816.4839 -405.6547 0.7387210 -3.129072 -2.215213 5.983122 2.983389
#> 2     2 818.7481 -416.2155 0.7399716 -3.006640 -2.084882 5.992648 2.951919
#> 3     3 816.9795 -405.4750 0.7307572 -3.104667 -2.265906 5.971027 2.981017
#> 4     4 815.5181 -400.9778 0.7383066 -3.243201 -2.473243 5.982297 2.961034
#> 5     5 813.5691 -402.6836 0.7459512 -3.266076 -2.049134 5.982732 3.000637
#> 6     6 812.6625 -402.7493 0.7460293 -3.119139 -2.190076 5.997832 2.969626
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   816.99 2.19   [813.15, 819.72]
#> 2      beta  -405.58 0.92 [-416.83, -398.99]
#> 3         c     0.74 0.01       [0.73, 0.75]
#> 4    lambda    -3.18  0.1     [-3.38, -2.95]
#> 5       phi    -2.25 0.09     [-2.45, -2.08]
#> 6       tau     5.98 0.01       [5.95, 6.01]
#> 7     delta     2.98 0.03       [2.93, 3.02]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
