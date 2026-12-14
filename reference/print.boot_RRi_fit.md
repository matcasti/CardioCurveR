# Print method for boot_RRi_fit objects

Displays a concise summary of the bootstrap RRi model parameter
estimates. The printed output shows the number of bootstrap replicates
and a preview of the parameter estimates from the first few replicates.

## Usage

``` r
# S3 method for class 'boot_RRi_fit'
print(x, ...)
```

## Arguments

- x:

  An object of class "boot_RRi_fit".

- ...:

  Additional arguments passed to `print`.

## Value

A message (of class `NULL`) with the number of bootstrap replicates and
a preview of the first 6 bootstrap samples. Additionally, returns the
input object invisibly.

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
#> 1     1 799.0188 -399.4262 0.7580691 -3.035469 -1.612102 5.969264 3.019902
#> 2     2 799.4821 -401.3215 0.7603428 -3.346843 -1.670234 5.998235 2.990054
#> 3     3 797.3774 -401.5994 0.7678702 -3.172751 -1.690640 5.947839 3.034224
#> 4     4 801.6525 -400.3170 0.7538969 -2.958804 -1.929566 5.998448 3.039482
#> 5     5 803.1702 -399.1626 0.7546998 -3.191450 -1.827286 5.987113 3.009962
#> 6     6 803.5668 -418.9714 0.7682649 -2.799849 -1.607217 6.012041 2.916061
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.74 3.17   [796.07, 805.67]
#> 2      beta  -400.21 1.62 [-433.51, -384.74]
#> 3         c     0.76 0.01       [0.74, 0.77]
#> 4    lambda     -3.1 0.26     [-3.46, -2.73]
#> 5       phi    -1.79  0.2     [-2.27, -1.55]
#> 6       tau     5.97 0.03       [5.92, 6.03]
#> 7     delta     3.01 0.07       [2.83, 3.13]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
