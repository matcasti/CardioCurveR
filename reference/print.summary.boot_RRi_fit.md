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
#> 1     1 800.7020 -399.8268 0.7593446 -2.890015 -1.881061 5.951972 3.103967
#> 2     2 798.6045 -400.8594 0.7660235 -2.955238 -1.827336 5.998924 2.985955
#> 3     3 798.4623 -400.6799 0.7681024 -3.105273 -1.555800 5.993488 2.977116
#> 4     4 800.7312 -399.7801 0.7536161 -3.150146 -1.850478 5.952706 3.083297
#> 5     5 799.7630 -400.5251 0.7586022 -2.830914 -1.706598 5.953734 2.975276
#> 6     6 799.2010 -400.4455 0.7679698 -2.921542 -1.788113 5.981577 3.007644
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.24 2.51   [795.73, 805.67]
#> 2      beta  -400.01 0.97 [-403.46, -387.01]
#> 3         c     0.76 0.01       [0.74, 0.77]
#> 4    lambda    -3.12  0.2     [-3.67, -2.83]
#> 5       phi    -1.82 0.14      [-2.1, -1.57]
#> 6       tau     5.97 0.02       [5.93, 6.02]
#> 7     delta     3.03 0.06       [2.88, 3.14]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
