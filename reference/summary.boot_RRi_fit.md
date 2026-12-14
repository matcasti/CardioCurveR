# Summary method for boot_RRi_fit objects

Computes summary statistics for each estimated parameter across the
bootstrap replicates. For each parameter, the summary includes the mean,
standard deviation, and the 2.5%, 50%, and 97.5% quantiles.

## Usage

``` r
# S3 method for class 'boot_RRi_fit'
summary(object, robust = TRUE, ...)
```

## Arguments

- object:

  An object of class "boot_RRi_fit".

- robust:

  Logical. If TRUE (default) then uses median and MAD as centrality and
  dispersion measures. If FALSE then uses mean and standard deviation
  instead.

- ...:

  Additional arguments (unused).

## Value

A list with summary statistics for each parameter.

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
#> 1     1 801.5977 -399.1736 0.7462787 -3.030090 -1.964044 5.977206 3.080091
#> 2     2 802.5027 -403.8634 0.7527969 -2.869504 -1.790196 5.980452 3.013922
#> 3     3 803.3586 -419.3672 0.7653489 -2.821531 -1.654281 5.982289 2.992260
#> 4     4 795.8938 -396.7140 0.7686887 -2.932495 -1.817184 5.981028 2.975026
#> 5     5 798.1807 -401.5606 0.7628451 -3.105225 -1.702416 6.001866 3.020535
#> 6     6 802.4907 -397.8826 0.7492351 -3.314723 -1.870533 5.965498 3.098553
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.51 2.62   [795.93, 803.44]
#> 2      beta   -400.2 1.92 [-418.79, -386.31]
#> 3         c     0.76 0.01       [0.74, 0.77]
#> 4    lambda    -3.12  0.2      [-3.53, -2.8]
#> 5       phi    -1.78 0.14     [-1.97, -1.58]
#> 6       tau     5.97 0.01       [5.93, 6.01]
#> 7     delta     3.02 0.05       [2.95, 3.17]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
