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
#> 1     1 802.2713 -397.8857 0.7439317 -3.097433 -1.826196 6.011417 2.978362
#> 2     2 801.8157 -427.2445 0.7733065 -2.806734 -1.596604 6.039461 2.863071
#> 3     3 804.9330 -398.5175 0.7473889 -3.255870 -1.765993 5.931958 3.087365
#> 4     4 796.1115 -421.9096 0.7842943 -2.700511 -1.691013 6.048710 2.836209
#> 5     5 806.3715 -414.4114 0.7498898 -2.940722 -1.699723 5.966290 3.054740
#> 6     6 799.8474 -382.4640 0.7435873 -3.376571 -2.201178 5.908371 3.213476
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.31 2.26   [796.69, 804.73]
#> 2      beta   -400.1 2.06 [-427.84, -381.03]
#> 3         c     0.76 0.01       [0.74, 0.78]
#> 4    lambda    -3.11 0.27      [-3.8, -2.72]
#> 5       phi     -1.8 0.15     [-2.21, -1.59]
#> 6       tau     5.97 0.03       [5.92, 6.04]
#> 7     delta     3.01 0.06       [2.84, 3.17]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
