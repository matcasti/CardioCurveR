# Time-domain HRV metrics

Computes the standard time-domain heart rate variability indices of the
Task Force (1996) from a series of normal-to-normal (NN) intervals.

## Usage

``` r
hrv_time(x)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals in ms. Clean
  the series first (see
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)):
  corrected beats are used as they are, missing values are dropped and
  successive differences that span a missing beat are not used.

## Value

A one-row data frame with:

- n_beats:

  Number of NN intervals used.

- mean_rr, median_rr:

  Mean and median NN interval (ms).

- sdnn:

  Standard deviation of NN intervals (ms).

- rmssd:

  Root mean square of successive differences (ms).

- sdsd:

  Standard deviation of successive differences (ms).

- nn50, pnn50, nn20, pnn20:

  Count and percentage of successive differences larger than 50 and 20
  ms.

- cvnn:

  Coefficient of variation, `sdnn / mean_rr` (%).

- mean_hr, sd_hr, min_hr, max_hr:

  Instantaneous heart rate summary (bpm).

- hti:

  HRV triangular index: beats divided by the height of the NN histogram
  with 7.8125 ms (1/128 s) bins.

## References

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
[doi:10.1161/01.CIR.93.5.1043](https://doi.org/10.1161/01.CIR.93.5.1043)

Shaffer, F., & Ginsberg, J. P. (2017). An overview of heart rate
variability metrics and norms. *Frontiers in Public Health*, 5, 258.
[doi:10.3389/fpubh.2017.00258](https://doi.org/10.3389/fpubh.2017.00258)

## See also

[`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md),
[`hrv_nonlinear()`](https://matcasti.github.io/CardioCurveR/reference/hrv_nonlinear.md),
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md),
[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md).

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
hrv_time(rr)
#>   n_beats  mean_rr median_rr     sdnn    rmssd     sdsd nn50 pnn50 nn20 pnn20
#> 1    2001 681.7331       702 118.2892 55.34661 55.36045  739 36.95 1415 70.75
#>       cvnn  mean_hr    sd_hr   min_hr max_hr      hti
#> 1 17.35125 91.46221 20.53861 65.21739  187.5 27.41096

# Any numeric vector of RR intervals works
hrv_time(c(812, 798, 805, 830, 790, 801))
#>   n_beats mean_rr median_rr     sdnn    rmssd    sdsd nn50 pnn50 nn20 pnn20
#> 1       6     806       803 13.84197 22.76401 25.3318    0     0    2    40
#>       cvnn  mean_hr    sd_hr   min_hr   max_hr hti
#> 1 1.717365 74.45977 1.264002 72.28916 75.94937   2

# The usual short-term set
hrv_time(rr)[, c("mean_rr", "sdnn", "rmssd", "pnn50", "mean_hr")]
#>    mean_rr     sdnn    rmssd pnn50  mean_hr
#> 1 681.7331 118.2892 55.34661 36.95 91.46221

# One row per phase with hrv_metrics()
ph <- segment_rri(clean_rri(as_rri(sim_RRi, time_unit = "min")),
                  breaks = c(0, 5, 10, Inf), labels = c("rest", "exercise", "recovery"))
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
hrv_metrics(ph, domains = "time", by = "segment")[, c("segment", "rmssd")]
#>    segment    rmssd
#> 1     rest 61.40000
#> 2 exercise 46.52449
#> 3 recovery 56.21789
```
