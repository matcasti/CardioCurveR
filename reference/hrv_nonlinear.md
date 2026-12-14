# Nonlinear HRV metrics

Computes the Poincaré plot descriptors, sample entropy and detrended
fluctuation analysis (DFA) scaling exponents of an NN series.

## Usage

``` r
hrv_nonlinear(x, m = 2L, r = 0.2, dfa_short = c(4, 16), dfa_long = c(16, 64))
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals in ms. Clean
  the series first (see
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)):
  corrected beats are used as they are, missing values are dropped and
  successive differences that span a missing beat are not used.

- m:

  Embedding dimension for sample entropy (default 2).

- r:

  Tolerance for sample entropy as a fraction of the SD of the series
  (default 0.2).

- dfa_short, dfa_long:

  Box-size ranges (beats) for the short-term (\\\alpha_1\\) and
  long-term (\\\alpha_2\\) DFA exponents.

## Value

A one-row data frame with `sd1`, `sd2` (ms), `sd1_sd2`, `ellipse_area`
(\\\pi \cdot SD1 \cdot SD2\\, ms^2), `sampen`, `dfa_alpha1` and
`dfa_alpha2`. Values that the series is too short for are `NA`.

## Details

- **Poincaré:** \\SD1^2 = Var(\Delta RR)/2\\ and \\SD2^2 = 2\\SDNN^2 -
  SD1^2\\ (Brennan et al., 2001).

- **Sample entropy:** \\-\log(A/B)\\, where \\B\\ and \\A\\ count pairs
  of templates of length `m` and `m + 1` within tolerance (Chebyshev
  distance), excluding self-matches (Richman & Moorman, 2000). Computed
  exactly in \\O(N^2)\\ time, vectorized over lags.

- **DFA:** the integrated series is split into non-overlapping boxes
  (from both ends), detrended linearly in each box, and \\\alpha\\ is
  the slope of \\\log F(n)\\ on \\\log n\\ (Peng et al., 1995).

## References

Brennan, M., Palaniswami, M., & Kamen, P. (2001). Do existing measures
of Poincaré plot geometry reflect nonlinear features of heart rate
variability? *IEEE Transactions on Biomedical Engineering*, 48(11),
1342-1347. [doi:10.1109/10.959330](https://doi.org/10.1109/10.959330)

Richman, J. S., & Moorman, J. R. (2000). Physiological time-series
analysis using approximate entropy and sample entropy. *American Journal
of Physiology-Heart and Circulatory Physiology*, 278(6), H2039-H2049.
[doi:10.1152/ajpheart.2000.278.6.H2039](https://doi.org/10.1152/ajpheart.2000.278.6.H2039)

Peng, C. K., Havlin, S., Stanley, H. E., & Goldberger, A. L. (1995).
Quantification of scaling exponents and crossover phenomena in
nonstationary heartbeat time series. *Chaos*, 5(1), 82-87.
[doi:10.1063/1.166141](https://doi.org/10.1063/1.166141)

## See also

[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md),
[`plot_poincare()`](https://matcasti.github.io/CardioCurveR/reference/plot_poincare.md).

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
hrv_nonlinear(rr)
#>        sd1      sd2   sd1_sd2 ellipse_area    sampen dfa_alpha1 dfa_alpha2
#> 1 20.43497 177.7563 0.1149606     11411.66 0.5566725  0.7875932  0.9087715

# Sample entropy with m = 1 and a tolerance of 0.15 SD
hrv_nonlinear(rr, m = 1, r = 0.15)[, "sampen"]
#> [1] 0.9584638

# DFA over other scales
hrv_nonlinear(rr, dfa_short = c(4, 11), dfa_long = c(12, 48))[, c("dfa_alpha1", "dfa_alpha2")]
#>   dfa_alpha1 dfa_alpha2
#> 1  0.8620457  0.7514966

# The Poincare plot behind SD1 and SD2
plot_poincare(rr)
```
