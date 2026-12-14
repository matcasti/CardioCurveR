# Fit the inverse Gaussian point-process model of heartbeat dynamics

Barbieri et al. (2005) model each RR interval \\w_k\\ (seconds) as the
first passage time of an integrate-and-fire pacemaker, which gives an
inverse Gaussian distribution whose mean depends linearly on the recent
history of intervals, \$\$w_k \sim \mathrm{IG}(\mu_k, \lambda), \qquad
\mu_k = \theta_0 + \sum\_{j = 1}^{p} \theta_j w\_{k - j}.\$\$ The fit
gives, beat by beat, an instantaneous mean and standard deviation of the
RR interval and of heart rate, and its goodness of fit can be judged
with the time-rescaling theorem (Kolmogorov-Smirnov plot).

## Usage

``` r
fit_pointprocess(
  x,
  order = 8,
  window = NULL,
  step = 5,
  burn_in = order,
  time = NULL
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object or numeric vector of RR intervals (ms), cleaned of artifacts
  (see
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)).

- order:

  Number of past intervals \\p\\ in the mean (Barbieri et al. used 8).

- window:

  Optional width of a sliding window in seconds (for example 90).

- step:

  Step between windows in seconds; defaults to 5 s.

- burn_in:

  Number of initial beats left out of the likelihood; at least `order`.
  To compare models of different order with
  [`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md),
  give them all the same `burn_in` (the largest order), so that they are
  fitted to the same beats.

- time:

  For numeric input, optional beat times (see
  [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)).

## Value

An object of class `pp_fit`, a list with `coefficients` (\\\theta_0,
\ldots, \theta_p\\ and \\\lambda\\), `std_error`, `instant` (per beat:
time, observed `RRi`, predicted mean `mu` and standard deviation `sd` in
ms, heart rate mean `hr_mean` and standard deviation `hr_sd` in bpm),
`ks` (rescaled times `z`, KS statistic and 95% bound), `windows`
(per-window estimates, or `NULL`), `loglik`, `nobs`, `order` and
`time_unit`.

## Details

With `window = NULL` one set of parameters is fitted to the whole
record. With a `window` (seconds), the model is refitted on a sliding
window every `step` seconds, and each new beat is predicted from the
window that ends at it, which tracks changes in autonomic state over
time.

## References

Barbieri, R., Matten, E. C., Alabi, A. A., & Brown, E. N. (2005). A
point-process model of human heartbeat intervals: new definitions of
heart rate and heart rate variability. *American Journal of Physiology.
Heart and Circulatory Physiology*, 288(1), H424-H435.
[doi:10.1152/ajpheart.00482.2003](https://doi.org/10.1152/ajpheart.00482.2003)

## See also

[pp_fit-methods](https://matcasti.github.io/CardioCurveR/reference/pp_fit-methods.md),
[`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md)
for the classic autoregressive spectrum,
[`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md).

## Examples

``` r
rr <- simulate_ipfm(duration = 300, jitter = 15, seed = 1)
pp <- fit_pointprocess(rr, order = 4)
pp
#> Inverse Gaussian point-process model (order 4, whole record)
#>   Beats           : 370
#>   Mean RR         : 800.8 ms (instantaneous SD 26.1 ms)
#>   Mean heart rate : 75.1 bpm (instantaneous SD 2.44 bpm)
#>   KS statistic    : 0.032 (95% bound 0.071) -> good fit
plot(pp)


# sliding 90 s window to follow a change of state
rr2 <- simulate_ipfm(duration = 400, jitter = 15, seed = 2,
                     modulation = function(t) ifelse(t > 200, 0.15, 0))
plot(fit_pointprocess(rr2, order = 4, window = 90, step = 10))
```
