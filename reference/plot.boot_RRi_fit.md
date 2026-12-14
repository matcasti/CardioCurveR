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
#> 1     1 801.4032 -391.3013 0.7414771 -3.200540 -1.890470 6.002431 3.016917
#> 2     2 801.8212 -427.2334 0.7733194 -2.806822 -1.595669 6.039233 2.863656
#> 3     3 803.8867 -387.6974 0.7421887 -3.441120 -1.893038 5.914230 3.156058
#> 4     4 794.9687 -401.7443 0.7752870 -2.904088 -1.855800 6.009886 2.956944
#> 5     5 806.3280 -414.1677 0.7498224 -2.944394 -1.700942 5.965978 3.055857
#> 6     6 799.8026 -382.1220 0.7434642 -3.384141 -2.205467 5.907769 3.215547
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE            95% CI
#> 1     alpha   800.34 2.11   [796.7, 803.88]
#> 2      beta  -400.15  1.7 [-426.9, -380.77]
#> 3         c     0.76 0.01      [0.74, 0.77]
#> 4    lambda    -3.12 0.27    [-3.81, -2.78]
#> 5       phi    -1.86 0.17    [-2.21, -1.59]
#> 6       tau     5.97 0.03      [5.91, 6.03]
#> 7     delta     3.02 0.06      [2.85, 3.17]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
