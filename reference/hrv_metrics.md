# All HRV metrics in one call

Binds the time-domain, frequency-domain and nonlinear metrics into one
row, or one row per phase with `by`.

## Usage

``` r
hrv_metrics(
  x,
  domains = c("time", "frequency", "nonlinear"),
  frequency_args = list(),
  nonlinear_args = list(),
  by = NULL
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

- by:

  Optional name of a column of `x` that splits the recording, such as
  the `segment` column added by
  [`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md).
  The metrics are then computed for each value, in order, and missing
  values of the column are left out. A group with too few beats for a
  metric gets `NA`.

## Value

A one-row data frame of class `rri_hrv`, or with `by` one row per group
whose first column is named after `by`. It has a
[plot()](https://matcasti.github.io/CardioCurveR/reference/plot.rri_hrv.md)
method, and
[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
describes it.

## See also

[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
for sliding windows,
[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
to mark phases.

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
hrv_metrics(rr)
#>   n_beats  mean_rr median_rr     sdnn    rmssd    sdsd nn50    pnn50 nn20
#> 1    1760 675.0357  701.9667 126.5205 28.89124 28.8994  137 7.788516  909
#>      pnn20     cvnn  mean_hr    sd_hr   min_hr   max_hr      hti vlf_power
#> 1 51.67709 18.74279 92.82716 21.44631 64.47453 150.8296 22.27848  395.0653
#>    vlf_log  vlf_rel    vlf_peak lf_power   lf_log   lf_rel lf_peak hf_power
#> 1 5.979051 30.19644 0.008333333 251.6168 5.527907 19.23209     0.1 635.2626
#>     hf_log   hf_rel hf_peak total_power    lf_nu    hf_nu     lf_hf      sd1
#> 1 6.454038 48.55569    0.25    1308.317 28.37103 71.62897 0.3960832 20.43497
#>        sd2   sd1_sd2 ellipse_area    sampen dfa_alpha1 dfa_alpha2
#> 1 177.7563 0.1149606     11411.66 0.5566725  0.7875932  0.9087715

# Only the time domain, the fastest
hrv_metrics(rr, domains = "time")
#>   n_beats  mean_rr median_rr     sdnn    rmssd    sdsd nn50    pnn50 nn20
#> 1    1760 675.0357  701.9667 126.5205 28.89124 28.8994  137 7.788516  909
#>      pnn20     cvnn  mean_hr    sd_hr   min_hr   max_hr      hti
#> 1 51.67709 18.74279 92.82716 21.44631 64.47453 150.8296 22.27848

# Lomb-Scargle spectrum and a shorter entropy embedding
hrv_metrics(rr, frequency_args = list(method = "lomb"),
            nonlinear_args = list(m = 1))[, c("lf_hf", "sampen")]
#>       lf_hf   sampen
#> 1 0.4429716 0.756564

# One row per phase: rest, exercise and recovery (time in minutes here)
rr <- as_rri(sim_RRi$RRi_simulated, time = sim_RRi$time, time_unit = "min")
phases <- segment_rri(clean_rri(rr), breaks = c(0, 5, 10, Inf),
                      labels = c("rest", "exercise", "recovery"))
hrv_metrics(phases, domains = "time", by = "segment")[, c("segment", "mean_rr", "rmssd")]
#>    segment  mean_rr    rmssd
#> 1     rest 816.2973 38.02305
#> 2 exercise 532.2911 16.52490
#> 3 recovery 708.9366 30.72147
```
