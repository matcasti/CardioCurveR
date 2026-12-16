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
#> 1     1 815.6246 -405.9867 0.7436654 -3.250000 -2.156513 6.007749 2.970466
#> 2     2 817.0624 -405.4534 0.7289199 -3.191575 -2.274768 5.991221 2.965877
#> 3     3 816.7950 -405.5352 0.7380034 -3.349898 -2.249789 5.999231 2.962001
#> 4     4 816.7095 -405.5662 0.7467845 -3.347333 -2.228070 5.980263 3.011327
#> 5     5 815.4284 -405.0492 0.7377024 -3.209012 -2.264344 5.983828 2.955252
#> 6     6 819.0304 -405.9029 0.7311283 -3.256139 -2.230299 5.973764 3.008349
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   816.75 1.71   [813.83, 820.42]
#> 2      beta  -405.37 0.82 [-411.55, -400.53]
#> 3         c     0.74 0.01       [0.73, 0.75]
#> 4    lambda    -3.19  0.1     [-3.37, -3.03]
#> 5       phi    -2.25 0.07     [-2.38, -2.06]
#> 6       tau     5.98 0.02       [5.96, 6.01]
#> 7     delta     2.99 0.03       [2.94, 3.03]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
