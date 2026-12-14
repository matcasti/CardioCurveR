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
#> 1     1 799.0255 -399.3675 0.7580061 -3.036420 -1.612003 5.969042 3.020460
#> 2     2 800.6114 -415.7082 0.7669711 -3.168653 -1.551205 6.017661 2.898863
#> 3     3 797.3713 -401.5446 0.7678444 -3.174281 -1.691015 5.947661 3.034622
#> 4     4 801.6664 -400.2573 0.7538198 -2.959831 -1.930204 5.998253 3.039970
#> 5     5 803.1346 -399.1106 0.7547500 -3.192386 -1.828309 5.987135 3.010096
#> 6     6 803.3402 -419.7505 0.7692976 -2.794164 -1.599313 6.014558 2.908751
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE            95% CI
#> 1     alpha    800.7 3.15   [796.05, 805.6]
#> 2      beta  -400.01 1.63 [-432.9, -386.21]
#> 3         c     0.76 0.01      [0.74, 0.77]
#> 4    lambda    -3.12 0.24    [-3.47, -2.73]
#> 5       phi    -1.79  0.2    [-2.27, -1.55]
#> 6       tau     5.97 0.03      [5.91, 6.03]
#> 7     delta     3.01 0.09      [2.81, 3.13]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
