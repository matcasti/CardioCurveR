# Bootstrap RRi Model Parameter Estimates

This function performs a bootstrap procedure on a fitted RRi model (as
produced by
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md))
to assess the uncertainty of the parameter estimates. It resamples the
original data (using either a specified number of samples or a
proportion of the available data) and re-estimates the dual-logistic
model parameters for each bootstrap sample. The approach leverages the
speed and efficiency of the data.table package.

## Usage

``` r
boot_RRi_parameters(
  fit = NULL,
  n_samples = nrow(fit$data),
  prop_of_samples = NULL,
  nboot = 100,
  type = c("pairs", "block"),
  block_length = NULL
)
```

## Arguments

- fit:

  An object of class `"RRi_fit"` produced by
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md).
  This fitted object must contain a `data` component with the original
  time and RRi values as well as the fitted values.

- n_samples:

  A numeric value specifying the number of data points to sample for
  each bootstrap replicate. The default is `nrow(fit$data)` (all data
  points). Must not exceed the total number of rows in the data.

- prop_of_samples:

  A numeric value (between 0 and 1) specifying the proportion of data to
  use in each bootstrap sample. If specified, it overrides `n_samples`
  by computing the number as `floor(nrow(fit$data) * prop_of_samples)`.

- nboot:

  A numeric value indicating the number of bootstrap replicates to
  perform. The default is `100`.

- type:

  `"pairs"` (default) resamples (time, RRi) pairs with replacement.
  `"block"` keeps every time point and adds moving blocks of the fitted
  residuals to the fitted curve, which respects the autocorrelation of
  beat-to-beat data and usually gives more honest intervals.

- block_length:

  Block length (in observations) for `type = "block"`. Defaults to
  \\\lceil n^{1/3} \rceil\\.

## Value

An object of class `"boot_RRi_fit"`, which is a data.table with one row
per bootstrap replicate. Each row contains the estimated parameters from
that bootstrap sample.

## Details

The bootstrap procedure returns a data.table with a row for each
bootstrap replicate, containing the estimated parameters. This enables
users to construct confidence intervals and assess the variability of
the fitted model parameters.

The function first checks that the input `fit` object is not NULL and
that `n_samples` and `nboot` are numeric and valid. If `prop_of_samples`
is provided, it is used to compute the number of samples per replicate.
The data from the `fit` object is converted to a data.table for
efficient subsetting.

Bootstrap indices are drawn with replacement from all observations, and
each replicate is refitted with
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
using the same loss and bounds as `fit`, started at the original
estimates. The output has one row per bootstrap replicate.

## See also

[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
for the fit,
[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
and
[`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md)
for the intervals.

## Examples

``` r
# \donttest{
library(CardioCurveR)
library(data.table)
#> 
#> Attaching package: ‘data.table’
#> The following object is masked from ‘package:base’:
#> 
#>     %notin%

# Simulate an example RRi signal:
set.seed(123)
t <- seq(0, 20, by = 0.01)
true_params <- c(alpha = 800, beta = -350, c = 0.80,
                 lambda = -3, phi = -2, tau = 6, delta = 3)
RRi_true <- dual_logistic(t, true_params)
RRi_sim <- RRi_true + rnorm(n = length(t), sd = 30)

# Estimate the model parameters:
fit <- estimate_RRi_curve(time = t, RRi = RRi_sim)

# Bootstrap the parameter estimates using 50% of the data per replicate and 100 replicates
boot_fit <- boot_RRi_parameters(fit = fit, prop_of_samples = 0.5, nboot = 100)

# View the bootstrap estimates
print(boot_fit)
#> Bootstrap RRi Parameter Estimates
#> Number of bootstrap replicates: 100 
#> Preview of estimated parameters (first 6 replicates):
#>   nboot    alpha      beta         c    lambda       phi      tau    delta
#> 1     1 802.3856 -346.9874 0.7937413 -3.215223 -1.940567 5.960559 3.046285
#> 2     2 801.3821 -341.8617 0.7988289 -3.334978 -2.004980 5.932888 3.092271
#> 3     3 799.4660 -349.9077 0.8064792 -3.269383 -1.980472 5.990195 3.001564
#> 4     4 798.5024 -366.4827 0.8208764 -2.741723 -1.830716 6.030763 2.918352
#> 5     5 801.5719 -351.7930 0.7952417 -3.160637 -1.959533 5.972234 3.025512
#> 6     6 805.0759 -361.4335 0.8005309 -3.026489 -1.808087 5.989234 2.974874
# }
```
