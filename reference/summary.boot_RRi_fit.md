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
#> 1     1 816.4653 -405.6522 0.7387762 -3.131617 -2.213717 5.983260 2.983235
#> 2     2 818.7659 -416.0531 0.7398185 -3.009995 -2.086674 5.992233 2.953070
#> 3     3 816.9780 -405.4620 0.7307492 -3.105567 -2.266296 5.971057 2.981010
#> 4     4 816.6148 -405.5874 0.7389025 -3.155386 -2.396265 5.986592 2.943876
#> 5     5 813.5665 -402.7140 0.7459725 -3.264906 -2.048932 5.982785 3.000399
#> 6     6 812.6659 -402.7495 0.7460273 -3.119216 -2.189792 5.997834 2.969613
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   816.98 2.25    [813.18, 819.7]
#> 2      beta   -405.6  1.1 [-416.01, -399.28]
#> 3         c     0.74 0.01       [0.73, 0.75]
#> 4    lambda    -3.18  0.1     [-3.41, -2.95]
#> 5       phi    -2.25 0.09     [-2.42, -2.08]
#> 6       tau     5.98 0.01       [5.96, 6.01]
#> 7     delta     2.98 0.03       [2.93, 3.02]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
