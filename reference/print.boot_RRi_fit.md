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
#> 1     1 816.9797 -400.5721 0.7363316 -3.330205 -2.433612 5.985715 2.994499
#> 2     2 820.6814 -419.4878 0.7349655 -2.876764 -2.111386 5.987094 2.936904
#> 3     3 815.4184 -406.0530 0.7377069 -3.135916 -2.141296 5.981593 2.976244
#> 4     4 817.5564 -405.2255 0.7326082 -3.124419 -2.434600 5.977756 2.964151
#> 5     5 813.5225 -404.1697 0.7464880 -3.252948 -2.140905 5.988861 2.956248
#> 6     6 817.1254 -405.3981 0.7389927 -3.189867 -2.185535 5.985036 3.012199
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   816.88 2.22   [813.61, 820.72]
#> 2      beta   -405.6 0.95 [-415.52, -397.93]
#> 3         c     0.74 0.01       [0.73, 0.75]
#> 4    lambda    -3.17 0.11     [-3.43, -2.89]
#> 5       phi    -2.23 0.09     [-2.44, -2.11]
#> 6       tau     5.98 0.01       [5.95, 6.01]
#> 7     delta     2.98 0.02       [2.94, 3.02]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
