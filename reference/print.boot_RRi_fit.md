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
#> 1     1 800.8568 -399.6600 0.7479634 -3.177786 -2.022338 5.970677 3.063479
#> 2     2 798.9923 -400.4705 0.7560301 -3.004397 -1.786490 5.997856 2.985858
#> 3     3 803.3927 -430.8976 0.7749862 -2.683259 -1.601019 6.035495 2.862342
#> 4     4 797.9630 -401.6524 0.7603431 -2.983682 -1.755593 5.971192 2.989384
#> 5     5 800.0120 -419.3911 0.7746286 -2.756457 -1.518685 6.025384 2.920474
#> 6     6 799.3662 -400.2684 0.7579442 -3.167803 -1.828750 5.989156 2.993771
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.31 1.66   [796.98, 804.06]
#> 2      beta  -400.07 0.82 [-428.69, -387.01]
#> 3         c     0.76 0.01       [0.74, 0.78]
#> 4    lambda    -3.12 0.23     [-3.57, -2.73]
#> 5       phi    -1.79 0.13      [-2.01, -1.5]
#> 6       tau     5.97 0.02       [5.93, 6.04]
#> 7     delta     3.03 0.07       [2.87, 3.13]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
