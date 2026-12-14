# Plot method for boot_RRi_fit objects

Generates a panel of density plots to visualize the bootstrap
distributions of the RRi model parameters. The method converts the
bootstrap results to long format and creates one density plot per
parameter.

## Usage

``` r
# S3 method for class 'boot_RRi_fit'
plot(x, ...)
```

## Arguments

- x:

  An object of class "boot_RRi_fit".

- ...:

  Additional arguments (unused).

## Value

A ggplot object with panel of density plots to visualize the bootstrap
distributions of the RRi model parameters.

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
#> 1     1 797.6826 -401.6133 0.7599266 -2.894840 -1.918801 6.026880 2.966646
#> 2     2 801.1217 -399.5174 0.7545467 -3.433077 -1.788939 5.942346 3.102785
#> 3     3 796.6780 -402.6058 0.7646222 -3.206854 -1.778449 6.031872 2.959132
#> 4     4 801.1841 -400.0211 0.7613955 -3.071441 -1.695971 5.970003 3.095654
#> 5     5 800.2533 -400.1218 0.7557070 -3.237854 -1.866973 5.943661 3.025454
#> 6     6 800.4520 -400.0812 0.7592257 -3.187453 -1.764217 6.003303 3.022829
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.47 1.88    [796.4, 804.09]
#> 2      beta  -400.09 1.08 [-421.25, -388.29]
#> 3         c     0.76 0.01       [0.74, 0.77]
#> 4    lambda    -3.15 0.19     [-3.48, -2.76]
#> 5       phi    -1.77 0.13     [-1.99, -1.62]
#> 6       tau     5.97 0.03       [5.92, 6.03]
#> 7     delta     3.03 0.04       [2.89, 3.15]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
