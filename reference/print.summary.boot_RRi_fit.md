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
#> 1     1 798.5046 -400.5066 0.7633526 -3.276369 -1.884674 5.956667 2.983690
#> 2     2 799.5740 -400.5321 0.7670173 -3.360918 -1.617151 5.953176 3.166590
#> 3     3 803.2470 -422.0062 0.7758373 -2.941863 -1.462811 5.998275 2.859557
#> 4     4 798.3622 -401.3668 0.7591533 -2.881097 -1.905399 5.961406 2.999962
#> 5     5 801.7819 -415.6796 0.7586801 -2.991664 -1.672052 6.020908 2.897454
#> 6     6 802.2245 -398.8395 0.7494351 -3.043045 -1.768127 5.934904 3.072627
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE          95% CI
#> 1     alpha   800.57 2.25 [796.11, 804.5]
#> 2      beta  -399.96 0.87 [-429, -378.71]
#> 3         c     0.76 0.01    [0.74, 0.77]
#> 4    lambda    -3.14 0.22  [-3.55, -2.87]
#> 5       phi    -1.85 0.13  [-2.21, -1.56]
#> 6       tau     5.97 0.03    [5.93, 6.04]
#> 7     delta     3.01 0.06    [2.82, 3.18]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
