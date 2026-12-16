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
#> 1     1 820.7096 -413.1213 0.7318390 -3.078176 -2.097135 5.975677 2.991099
#> 2     2 818.2533 -405.0548 0.7370431 -3.297544 -2.260561 5.974695 2.975694
#> 3     3 817.7851 -404.8422 0.7298682 -3.368499 -2.215781 5.975399 3.001781
#> 4     4 815.6052 -406.2948 0.7392160 -3.015802 -2.279156 5.968244 2.995281
#> 5     5 815.9600 -407.1322 0.7391273 -3.002797 -2.259451 5.993062 2.963544
#> 6     6 817.3748 -404.2799 0.7327996 -3.281169 -2.296984 5.972735 2.995702
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   816.34 1.68    [813.5, 821.11]
#> 2      beta  -405.73 1.31 [-414.07, -398.29]
#> 3         c     0.74 0.01       [0.73, 0.75]
#> 4    lambda    -3.13 0.12     [-3.37, -2.95]
#> 5       phi    -2.23 0.08     [-2.42, -2.09]
#> 6       tau     5.98 0.01          [5.96, 6]
#> 7     delta     2.99 0.03       [2.95, 3.04]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
