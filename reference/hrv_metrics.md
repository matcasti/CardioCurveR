# All HRV metrics in one call

Binds the time-domain, frequency-domain and nonlinear metrics into one
row.

## Usage

``` r
hrv_metrics(
  x,
  domains = c("time", "frequency", "nonlinear"),
  frequency_args = list(),
  nonlinear_args = list()
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals in ms. Clean
  the series first (see
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)):
  corrected beats are used as they are, missing values are dropped and
  successive differences that span a missing beat are not used.

- domains:

  Any of `"time"`, `"frequency"` and `"nonlinear"`.

- frequency_args, nonlinear_args:

  Lists of arguments passed to
  [`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md)
  and
  [`hrv_nonlinear()`](https://matcasti.github.io/CardioCurveR/reference/hrv_nonlinear.md).

## Value

A one-row data frame.

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
hrv_metrics(rr)
#>   n_beats  mean_rr median_rr     sdnn    rmssd     sdsd nn50 pnn50 nn20 pnn20
#> 1    2001 681.7331       702 118.2892 55.34661 55.36045  739 36.95 1415 70.75
#>       cvnn  mean_hr    sd_hr   min_hr max_hr      hti vlf_power vlf_log vlf_rel
#> 1 17.35125 91.46221 20.53861 65.21739  187.5 27.41096  417.9996 6.03548 21.5632
#>      vlf_peak lf_power   lf_log   lf_rel   lf_peak hf_power   hf_log   hf_rel
#> 1 0.008333333 593.1153 6.385389 30.59683 0.1083333 825.1899 6.715613 42.56878
#>     hf_peak total_power   lf_nu   hf_nu     lf_hf      sd1      sd2   sd1_sd2
#> 1 0.1916667    1938.486 41.8186 58.1814 0.7187622 39.14575 162.6416 0.2406871
#>   ellipse_area   sampen dfa_alpha1 dfa_alpha2
#> 1     20001.67 1.345763  0.8299088  0.7790728
```
