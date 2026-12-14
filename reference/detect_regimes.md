# Detect changes of regime in an RR series

Splits a recording into stretches where the RR intervals keep a stable
level (and, by default, a stable variability), and finds the moments
where they change: the start of exercise, a change of workload, a
posture change, the recovery, or a spontaneous shift during a long
recording. No protocol times are needed.

## Usage

``` r
detect_regimes(
  x,
  method = c("pelt", "binseg", "hmm"),
  change_in = c("meanvar", "mean"),
  signal = c("rr", "hr"),
  penalty = "mbic",
  min_length = 30,
  n_regimes = NULL,
  max_changes = NULL,
  adjust_autocorrelation = TRUE,
  time = NULL
)
```

## Arguments

- x:

  An `rri` object, a data frame with time and RR columns, or a numeric
  vector of RR intervals. Clean artifacts first
  ([`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)):
  an uncorrected ectopic beat can look like a short regime.

- method:

  `"pelt"`, `"binseg"` or `"hmm"`, see Details.

- change_in:

  `"meanvar"` (default) looks for changes in level and variability;
  `"mean"` for changes in level only.

- signal:

  Look for changes in the RR intervals (`"rr"`, default) or in the heart
  rate (`"hr"`).

- penalty:

  Cost added for each change: `"mbic"` (default, modified BIC of Zhang &
  Siegmund, 2007), `"bic"`, `"aic"`, or a positive number on the scale
  of \\-2\\ log-likelihood. Larger values find fewer changes. A number
  is used as given, without the autocorrelation factor.

- min_length:

  Shortest segment, in seconds (default 30).

- n_regimes:

  Number of regimes. For `"hmm"`, the number of states (`NULL` compares
  1 to 4 by BIC). For `"pelt"` and `"binseg"`, the number of groups of
  segments (`NULL` keeps each segment apart).

- max_changes:

  Largest number of change points for `"binseg"` (default: no limit
  besides the penalty).

- adjust_autocorrelation:

  Scale the penalty for autocorrelation (see Details).

- time:

  Beat times when `x` is a numeric vector (see
  [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)).

## Value

An object of class `rri_regimes`, a list with:

- data:

  The recording as an `rri` object with three more columns: `segment`
  and `regime` (factors) and `level`, the mean RR interval (ms) of the
  beat's segment.

- segments:

  One row per segment: `segment`, `regime`, `start`, `end` (in the time
  unit of the recording), `duration_s`, `n_beats`, `mean_rr`, `sd_rr`,
  `rmssd` and `mean_hr`.

- regimes:

  One row per regime with its number of segments, total time, share of
  the recording and pooled RR mean and SD.

- changepoints:

  Times of the changes, in the time unit of the recording.

- settings:

  Method, cost, penalty per change, autocorrelation factor and minimum
  length used.

- hmm:

  For `method = "hmm"`: state means and SDs, the AR(1) coefficient, the
  transition matrix, the log-likelihood and the BIC of each number of
  states tried.

Methods: [`print()`](https://rdrr.io/r/base/print.html),
[`summary()`](https://rdrr.io/r/base/summary.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md).
The segments can be passed to
[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
as `breaks`, and the `data` element to
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
with `by = "segment"` or `by = "regime"`.

## Details

Three methods are available:

- `"pelt"` (default):

  Pruned exact linear time search (Killick et al., 2012). It finds the
  segmentation with the lowest penalised Gaussian cost exactly, in about
  linear time.

- `"binseg"`:

  Binary segmentation (Scott & Knott, 1974). Splits the series one
  change at a time; approximate but easy to cap with `max_changes`.

- `"hmm"`:

  A Markov-switching autoregression (Hamilton, 1989): a hidden Markov
  model (Rabiner, 1989) whose states have their own level and
  variability, with a shared AR(1) term for the beat-to-beat memory. It
  is fitted by expectation-maximisation and decoded with the Viterbi
  algorithm. Unlike the two searches, a state can recur: rest, exercise
  and a second rest share the same regime. Without `n_regimes`, 1 to 4
  states are compared by BIC, so a recording without changes keeps a
  single regime.

RR intervals are autocorrelated, which makes a plain likelihood see
change where there is only slow drift. With
`adjust_autocorrelation = TRUE` the penalty is multiplied by \\(1 +
\phi)/(1 - \phi)\\, where \\\phi\\ is the lag-one autocorrelation left
after removing a running median as long as `min_length`. This is the
factor by which autocorrelation inflates the variance of a segment mean.
`min_length` also stops segments shorter than a physiologically
meaningful stretch.

Both searches model each segment as a constant level, so a gradual
change, such as the drop at the start of exercise, shows up as a few
short steps. A longer `min_length`, a larger penalty, or
`method = "hmm"` groups them.

For `"pelt"` and `"binseg"` each segment is its own regime unless
`n_regimes` is given; then segments with similar levels are grouped by
an exact one-dimensional k-means on the segment means, weighted by the
number of beats. Regimes are numbered from the slowest heart rate (`R1`,
longest RR) to the fastest.

## References

Killick, R., Fearnhead, P., & Eckley, I. A. (2012). Optimal detection of
changepoints with a linear computational cost. *Journal of the American
Statistical Association*, 107(500), 1590-1598.
[doi:10.1080/01621459.2012.737745](https://doi.org/10.1080/01621459.2012.737745)

Scott, A. J., & Knott, M. (1974). A cluster analysis method for grouping
means in the analysis of variance. *Biometrics*, 30(3), 507-512.
[doi:10.2307/2529204](https://doi.org/10.2307/2529204)

Zhang, N. R., & Siegmund, D. O. (2007). A modified Bayes information
criterion with applications to the analysis of comparative genomic
hybridization data. *Biometrics*, 63(1), 22-32.
[doi:10.1111/j.1541-0420.2006.00662.x](https://doi.org/10.1111/j.1541-0420.2006.00662.x)

Hamilton, J. D. (1989). A new approach to the economic analysis of
nonstationary time series and the business cycle. *Econometrica*, 57(2),
357-384. [doi:10.2307/1912559](https://doi.org/10.2307/1912559)

Rabiner, L. R. (1989). A tutorial on hidden Markov models and selected
applications in speech recognition. *Proceedings of the IEEE*, 77(2),
257-286. [doi:10.1109/5.18626](https://doi.org/10.1109/5.18626)

## See also

[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
to cut a recording at known times,
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
for a smooth model of rest, exercise and recovery, and
`vignette("regimes", package = "CardioCurveR")` on the website.

## Examples

``` r
rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
reg <- detect_regimes(rr)
reg
#> <rri_regimes> PELT, changes in level and variability of RR intervals
#>   8 segment(s), 8 regime(s); 7 change(s) at 5.04, 5.96, 6.54, 8.10, 8.66, 9.16, 9.95 min
#>   Shortest segment 30 s; penalty 106.9 per change (autocorrelation factor 3.57)
#>  segment regime start   end duration_s n_beats mean_rr sd_rr rmssd mean_hr
#>       S1     R1  0.00  5.04      302.7     367   816.1  38.5  37.9    73.7
#>       S2     R2  5.04  5.96       55.2      75   725.2  50.0  29.0    83.1
#>       S3     R6  5.96  6.54       34.7      65   534.6  44.7  13.2   113.0
#>       S4     R8  6.54  8.10       93.6     213   431.8  14.4   7.6   139.1
#>       S5     R7  8.10  8.66       33.3      70   476.2  18.0   9.5   126.2
#>       S6     R5  8.66  9.16       30.0      55   545.8  30.2  14.4   110.3
#>       S7     R4  9.16  9.95       47.3      73   647.6  34.0  23.2    92.9
#>       S8     R3  9.95 19.98      602.4     842   708.8  34.9  30.7    84.9
plot(reg)


# The segments as a table, and HRV for each one
reg$segments
#>   segment regime    start       end duration_s n_beats  mean_rr    sd_rr
#> 1      S1     R1 0.000000  5.044824  302.68943     367 816.1061 38.53116
#> 2      S2     R2 5.044824  5.964956   55.20793      75 725.2107 50.03852
#> 3      S3     R6 5.964956  6.544116   34.74963      65 534.6077 44.66073
#> 4      S4     R8 6.544116  8.104520   93.62419     213 431.8049 14.42351
#> 5      S5     R7 8.104520  8.660039   33.33120      70 476.1543 18.04449
#> 6      S6     R5 8.660039  9.160368   30.01969      55 545.8182 30.22383
#> 7      S7     R4 9.160368  9.948282   47.27488      73 647.6000 33.98554
#> 8      S8     R3 9.948282 19.976274  602.43400     842 708.8024 34.89490
#>       rmssd   mean_hr
#> 1 37.925458  73.68254
#> 2 29.039849  83.12897
#> 3 13.188596 113.00043
#> 4  7.618697 139.10550
#> 5  9.462068 126.18864
#> 6 14.402154 110.25090
#> 7 23.203795  92.89968
#> 8 30.705721  84.85328
hrv_metrics(reg$data, by = "segment", domains = "time")[, c("segment", "mean_rr", "rmssd")]
#>   segment  mean_rr     rmssd
#> 1      S1 816.1061 37.925458
#> 2      S2 725.2107 29.039849
#> 3      S3 534.6077 13.188596
#> 4      S4 431.8049  7.618697
#> 5      S5 476.1543  9.462068
#> 6      S6 545.8182 14.402154
#> 7      S7 647.6000 23.203795
#> 8      S8 708.8024 30.705721

# Three recurring regimes with a hidden Markov model
hmm <- detect_regimes(rr, method = "hmm", n_regimes = 3)
hmm$regimes
#>   regime n_segments duration_s     share  mean_rr    sd_rr
#> 1     R1          1   329.3457 0.2746078 811.3470 41.06718
#> 2     R2          2   697.5041 0.5815776 699.5769 44.06635
#> 3     R3          1   172.4812 0.1438145 461.7058 42.89159
plot(hmm)


# Fewer, longer segments: a larger penalty or a longer minimum
detect_regimes(rr, min_length = 120)$changepoints
#> [1]  4.478981  6.489283  8.584993 10.635287

# Cut the recording at the changes found
head(segment_rri(rr, breaks = reg))
#> <rri> 6 beats over 0.07 min
#>   RR  : mean 808.9 ms (SD 48.2), range 758-869 ms
#>   HR  : mean 74.4 bpm
#>   Artifacts flagged: 0 (0.0%)
#>        time   RRi RRi_raw artifact segment
#>  0.00000000 848.3   848.3    FALSE      S1
#>  0.01413878 869.1   869.1    FALSE      S1
#>  0.02862318 835.1   835.1    FALSE      S1
#>  0.04254165 785.5   785.5    FALSE      S1
#>  0.05563299 758.0   758.0    FALSE      S1
#>  0.06826688 757.6   757.6    FALSE      S1
```
