# Print summary of boot_RRi_fit objects

Prints a human-readable summary of the bootstrap RRi model parameter
estimates, including the mean, standard deviation, and selected
quantiles for each parameter.

## Usage

``` r
# S3 method for class 'summary.boot_RRi_fit'
print(x, ...)
```

## Arguments

- x:

  An object of class "summary.boot_RRi_fit".

- ...:

  Additional arguments.

## Value

A message (of class `NULL`) with bootstrapped parameter estimates,
standard errors (SE) and 95% quantile-based confidence intervals.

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
#> 1     1 820.3056 -415.8962 0.7349077 -3.030433 -2.048734 5.982613 2.971352
#> 2     2 818.2328 -405.0495 0.7371058 -3.297384 -2.260893 5.974745 2.975624
#> 3     3 817.7825 -404.8326 0.7298659 -3.367592 -2.216227 5.975393 3.001775
#> 4     4 815.5992 -406.2835 0.7392264 -3.016070 -2.278977 5.968236 2.995327
#> 5     5 815.9351 -406.7578 0.7389272 -3.009648 -2.265408 5.992448 2.965501
#> 6     6 817.3264 -404.1928 0.7328544 -3.281433 -2.297916 5.972799 2.995752
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   816.79 2.03   [813.52, 820.95]
#> 2      beta  -405.75 1.33 [-414.41, -398.48]
#> 3         c     0.74 0.01       [0.72, 0.75]
#> 4    lambda    -3.13 0.14     [-3.37, -2.94]
#> 5       phi    -2.23 0.09     [-2.42, -2.09]
#> 6       tau     5.98 0.01          [5.96, 6]
#> 7     delta     2.99 0.03       [2.95, 3.04]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
