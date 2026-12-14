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
#> 1     1 797.6839 -401.5564 0.7598939 -2.896357 -1.919386 6.026697 2.967316
#> 2     2 801.1890 -399.4104 0.7543068 -3.434029 -1.790415 5.941822 3.104183
#> 3     3 796.6869 -402.5417 0.7645463 -3.207970 -1.780710 6.031693 2.959675
#> 4     4 801.1656 -399.9619 0.7614064 -3.072287 -1.695781 5.969958 3.095849
#> 5     5 800.2596 -400.0576 0.7556656 -3.237550 -1.865805 5.943454 3.026176
#> 6     6 800.4259 -400.0230 0.7592715 -3.188986 -1.763420 6.003215 3.023245
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.46 1.97   [796.17, 804.34]
#> 2      beta  -400.08 1.73 [-417.05, -387.28]
#> 3         c     0.76 0.01       [0.74, 0.77]
#> 4    lambda    -3.14 0.19     [-3.47, -2.79]
#> 5       phi    -1.77 0.14     [-1.99, -1.59]
#> 6       tau     5.97 0.03       [5.92, 6.02]
#> 7     delta     3.03 0.04       [2.89, 3.15]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
