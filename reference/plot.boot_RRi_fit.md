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
#> 1     1 815.6091 -406.0050 0.7437185 -3.250469 -2.155866 6.007905 2.970120
#> 2     2 817.0654 -405.4664 0.7289219 -3.191179 -2.274526 5.991235 2.965768
#> 3     3 816.8101 -405.5430 0.7379725 -3.350021 -2.249716 5.999178 2.962068
#> 4     4 816.0194 -402.3387 0.7461799 -3.407288 -2.277468 5.976804 3.024805
#> 5     5 815.4240 -405.0527 0.7377220 -3.208406 -2.263354 5.983812 2.955249
#> 6     6 819.0393 -405.9104 0.7311113 -3.255785 -2.230000 5.973735 3.008414
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE           95% CI
#> 1     alpha   816.81 1.82 [813.83, 820.65]
#> 2      beta  -405.51 0.92  [-411.46, -400]
#> 3         c     0.74 0.01     [0.73, 0.75]
#> 4    lambda    -3.18  0.1    [-3.4, -3.05]
#> 5       phi    -2.25 0.08   [-2.38, -2.11]
#> 6       tau     5.98 0.02     [5.96, 6.01]
#> 7     delta     2.99 0.03     [2.94, 3.03]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
