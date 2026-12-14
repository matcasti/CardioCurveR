# Print summary of boot_RRi_fit objects

Prints a human-readable summary of the bootstrap RRi model parameter
estimates, including the mean, standard deviation, and selected
quantiles for each parameter.

## Usage

``` r
# S3 method for class 'summary.boot_RRi_fit'
print(x, ...)
```

## Arguments

- x:

  An object of class "summary.boot_RRi_fit".

- ...:

  Additional arguments.

## Value

A message (of class `NULL`) with bootstrapped parameter estimates,
standard errors (SE) and 95% quantile-based confidence intervals.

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
#> 1     1 798.5282 -400.5347 0.7633112 -3.276007 -1.884671 5.956594 2.983768
#> 2     2 799.5781 -400.5880 0.7670449 -3.359793 -1.616649 5.953255 3.166248
#> 3     3 802.0136 -399.5515 0.7652503 -3.172643 -1.613440 5.963035 3.008708
#> 4     4 798.3862 -401.4101 0.7591234 -2.880372 -1.905159 5.961359 2.999873
#> 5     5 800.6352 -399.8614 0.7510326 -3.190983 -1.804867 5.993765 2.995254
#> 6     6 802.2139 -398.9058 0.7495328 -3.043196 -1.766750 5.935065 3.072258
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha   800.51 2.18   [796.67, 804.52]
#> 2      beta  -399.97 0.88 [-428.66, -379.14]
#> 3         c     0.76 0.01       [0.74, 0.77]
#> 4    lambda    -3.15 0.19     [-3.59, -2.87]
#> 5       phi    -1.84 0.15     [-2.21, -1.58]
#> 6       tau     5.97 0.03       [5.91, 6.04]
#> 7     delta     3.02 0.06       [2.83, 3.18]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
