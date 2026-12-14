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
#> 1     1 800.7450 -399.7410 0.7591692 -2.891997 -1.883261 5.951624 3.104863
#> 2     2 798.6121 -400.7975 0.7659568 -2.955726 -1.828417 5.998760 2.986463
#> 3     3 798.4536 -400.6217 0.7680877 -3.104402 -1.555993 5.993432 2.977408
#> 4     4 800.7601 -399.7012 0.7534675 -3.148574 -1.853609 5.952378 3.084143
#> 5     5 799.7686 -400.4858 0.7585409 -2.832489 -1.707781 5.953706 2.975321
#> 6     6 799.2024 -400.3841 0.7679241 -2.919805 -1.788214 5.981431 3.008177
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.17 2.32   [795.77, 805.67]
#> 2      beta  -399.88 1.08 [-411.06, -386.73]
#> 3         c     0.76 0.01       [0.74, 0.77]
#> 4    lambda    -3.12 0.22     [-3.77, -2.83]
#> 5       phi    -1.83 0.17      [-2.1, -1.57]
#> 6       tau     5.97 0.02       [5.93, 6.02]
#> 7     delta     3.03 0.06       [2.88, 3.15]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
