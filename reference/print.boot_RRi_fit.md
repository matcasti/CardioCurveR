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
#> 1     1 800.8650 -399.7129 0.7479845 -3.176807 -2.021967 5.970757 3.063182
#> 2     2 798.9835 -400.5332 0.7560758 -3.004266 -1.786438 5.998068 2.985056
#> 3     3 802.1015 -400.4180 0.7592071 -2.985219 -1.852495 5.978902 3.055968
#> 4     4 797.9577 -401.7148 0.7604004 -2.982721 -1.754702 5.971320 2.988859
#> 5     5 800.0103 -419.4247 0.7746490 -2.754771 -1.519121 6.025471 2.920283
#> 6     6 799.3878 -400.3226 0.7579227 -3.167321 -1.828542 5.989141 2.993598
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.16 1.74   [797.17, 804.06]
#> 2      beta  -400.17 0.84 [-425.73, -386.74]
#> 3         c     0.76 0.01       [0.74, 0.78]
#> 4    lambda    -3.13 0.21     [-3.57, -2.72]
#> 5       phi    -1.79 0.11      [-2.01, -1.5]
#> 6       tau     5.97 0.03       [5.93, 6.03]
#> 7     delta     3.03 0.07       [2.88, 3.13]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
