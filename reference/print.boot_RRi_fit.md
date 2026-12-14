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
#> 1     1 817.0552 -400.6719 0.7362162 -3.329389 -2.432017 5.985558 2.994614
#> 2     2 821.6424 -426.3080 0.7374412 -2.786745 -2.025235 5.996201 2.904607
#> 3     3 815.4148 -406.0467 0.7377113 -3.136017 -2.140942 5.981619 2.976300
#> 4     4 817.5549 -405.2145 0.7326072 -3.124084 -2.434278 5.977735 2.964215
#> 5     5 813.5234 -404.1837 0.7464979 -3.253231 -2.140653 5.988895 2.956154
#> 6     6 817.0945 -405.4038 0.7390769 -3.188065 -2.184677 5.985139 3.011958
summary(boot)
#> Summary of Bootstrap RRi Parameter Estimates
#> 
#>   Parameter Estimate   SE             95% CI
#> 1     alpha    816.7 1.97   [813.61, 821.03]
#> 2      beta  -405.61 0.85 [-415.61, -397.97]
#> 3         c     0.74 0.01       [0.73, 0.75]
#> 4    lambda    -3.17 0.11     [-3.45, -2.88]
#> 5       phi    -2.23 0.08     [-2.44, -2.04]
#> 6       tau     5.98 0.01          [5.95, 6]
#> 7     delta     2.98 0.02       [2.94, 3.02]
#> 
#> Note: Estimates and SE correspond to median and median absolute deviation
#> 95% confidence intervals are quantile-based
plot(boot)

# }
```
