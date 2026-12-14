# Changes of regime

A recording often holds more than one state: rest, exercise and recovery
in a test, or sleep stages, posture changes and stress episodes in a
long recording. The marks of the protocol are not always at hand, and in
daily-life recordings there are none.
[`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)
finds the moments where the RR intervals change level or variability and
returns the segments in between, ready for HRV per segment, figures and
reports.

| Question | Method | What you get |
|----|----|----|
| Where does the rhythm change? | `"pelt"` (default) | The exact best segmentation for a penalty, in about linear time |
| The same, with a cap on the number of changes | `"binseg"` | A fast approximation, stopped after `max_changes` |
| Which stretches are the same state? | `"hmm"` | A hidden Markov model whose states can recur, such as a first and a second rest |

## A first look

`sim_RRi` is a simulated exercise test, with times in minutes. Clean the
artifacts first: an ectopic beat that stays in the series looks like a
short burst of variability, and the search will report it as a regime.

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
```

``` r

plot(reg)
```

![](regimes_files/figure-html/first-plot-1.svg)

Each segment has its own level (the thick line) and its own variability.
PELT models a segment as a constant level, so the gradual fall of the RR
intervals at the start of exercise appears as a few short steps. That is
a faithful description of a ramp, and the next two sections show how to
get a coarser picture.

## Recurring states with a hidden Markov model

`method = "hmm"` fits a Markov-switching autoregression: each state has
its own level and variability, and a shared AR(1) term carries the
beat-to-beat memory. A state can come back, so the rest before exercise
and the recovery after it can share a regime. Without `n_regimes`, one
to four states are compared by BIC, so a recording without changes keeps
a single regime.

``` r

hmm <- detect_regimes(rr, method = "hmm")
hmm$segments[, c("segment", "regime", "start", "end", "mean_rr", "rmssd")]
#>   segment regime    start       end  mean_rr     rmssd
#> 1      S1     R1 0.000000  5.954029 801.0116 36.618955
#> 2      S2     R3 5.954029  6.472182 545.4211 14.305862
#> 3      S3     R4 6.472182  8.228558 435.8515  7.956362
#> 4      S4     R3 8.228558  9.130441 510.5000 12.218740
#> 5      S5     R2 9.130441 19.976274 703.5753 30.166432
plot(hmm)
```

![](regimes_files/figure-html/hmm-1.svg)

When you know how many states to expect, give them:

``` r

three <- detect_regimes(rr, method = "hmm", n_regimes = 3)
summary(three)
#> Regimes: hidden Markov model, changes in level and variability of RR intervals
#> 
#> Segments
#>  segment regime start    end duration_s n_beats mean_rr sd_rr  rmssd mean_hr
#>       S1     R1 0.000  5.489     329.35     401   811.3 41.07 37.584   74.14
#>       S2     R2 5.489  6.104      36.88      55   670.5 59.06 23.950   90.17
#>       S3     R3 6.104  8.978     172.48     370   461.7 42.89  9.364  131.00
#>       S4     R2 8.978 19.976     660.62     934   701.3 42.45 29.985   85.88
#> 
#> Regimes
#>  regime n_segments duration_s  share mean_rr sd_rr
#>      R1          1      329.3 0.2746   811.3 41.07
#>      R2          2      697.5 0.5816   699.6 44.07
#>      R3          1      172.5 0.1438   461.7 42.89
#> 
#> Transition probabilities from one beat to the next (rows: from, columns: to)
#>     to
#> from     R1     R2    R3
#>   R1 0.9974 0.0026 0.000
#>   R2 0.0000 0.9990 0.001
#>   R3 0.0000 0.0030 0.997
```

The transition matrix tells how likely each state is to follow another
from one beat to the next; the diagonal is the chance of staying.

## How many changes?

Three settings control the detail:

- `min_length`: the shortest segment, in seconds (30 by default). Set it
  to the shortest stretch that matters for your question.
- `penalty`: the cost of each change. `"mbic"` (default) is the
  strictest of the three rules, `"aic"` the most lenient, and a number
  sets the cost directly.
- `adjust_autocorrelation`: RR intervals are autocorrelated, and a
  likelihood that ignores it sees change in slow drift. The penalty is
  multiplied by $`(1 + \phi)/(1 - \phi)`$, where $`\phi`$ is the lag-one
  autocorrelation left after a running median. Keep it on.

``` r

sapply(c(15, 30, 60, 120, 240), function(m)
  length(detect_regimes(rr, min_length = m)$changepoints))
#> [1] 7 7 5 4 2
```

PELT segments can also be grouped into a few regimes after the search,
by their mean RR:

``` r

grouped <- detect_regimes(rr, min_length = 60, n_regimes = 3)
plot(grouped, y = "hr")
```

![](regimes_files/figure-html/grouped-1.svg)

## How well does it work?

On simulated series with known changes the answer can be checked. Here
are thirty series with two steps and autocorrelated noise (AR
coefficient 0.6), the hardest case for a plain likelihood:

``` r

set.seed(1)
one <- function() {
  noise <- 25 * as.numeric(stats::arima.sim(list(ar = 0.6), 900))
  rr <- c(rep(900, 300), rep(700, 300), rep(800, 300)) + noise
  ch <- detect_regimes(rr, method = "pelt")$changepoints
  c(found = length(ch), error_s = if (length(ch) == 2) mean(abs(ch - cumsum(rr)[c(300, 600)] / 1000)) else NA)
}
res <- t(replicate(30, one()))
table(changes_found = res[, "found"])
#> changes_found
#>  2 
#> 30
median(res[, "error_s"], na.rm = TRUE)
#> [1] 0.7530075
```

And on series without any change:

``` r

set.seed(2)
false <- replicate(30, {
  rr <- 800 + 25 * as.numeric(stats::arima.sim(list(ar = 0.6), 900))
  length(detect_regimes(rr)$changepoints)
})
table(false_changes = false)
#> false_changes
#>  0 
#> 30
```

## HRV for each segment or regime

`reg$data` is the recording with three new columns: `segment`, `regime`
and `level`. Any function that takes `by` works on it.

``` r

hrv_metrics(three$data, by = "regime", domains = "time")[, c("regime", "n_beats", "mean_rr", "rmssd", "sdnn")]
#>   regime n_beats  mean_rr     rmssd     sdnn
#> 1     R1     401 811.3470 37.583881 41.06718
#> 2     R2     989 699.5769 29.781909 44.06635
#> 3     R3     370 461.7058  9.364309 42.89159
```

[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
cuts the recording at the changes found:

``` r

pieces <- segment_rri(rr, breaks = reg)
table(pieces$segment)
#> 
#>  S1  S2  S3  S4  S5  S6  S7  S8 
#> 367  75  65 213  70  55  73 842
```

[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
gives the level of every segment with a confidence interval corrected
for autocorrelation, in the same format as the models:

``` r

head(tidy_fit(three))
#>   term regime    start       end estimate std_error conf_low conf_high
#> 1   S1     R1 0.000000  5.489095 811.3470  3.877487 803.7472  818.9467
#> 2   S2     R2 5.489095  6.103752 670.5345 15.057647 641.0221  700.0470
#> 3   S3     R3 6.103752  8.978439 461.7058  4.215983 453.4426  469.9690
#> 4   S4     R2 8.978439 19.976274 701.2871  2.626052 696.1402  706.4341
```

## Methods text, report and command line

[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
writes the paragraph for your paper, with references:

``` r

cat(methods_text(three)$text)
#> Analyses were performed in R version 4.6.2 (R Core Team, 2026) with the CardioCurveR package version 2.0.0 (Castillo-Aguilar et al., 2025). Changes of regime in the RR interval series were detected with a Markov-switching autoregressive model (Hamilton, 1989), a hidden Markov model (Rabiner, 1989) whose states differ in the mean and the variance and share an AR(1) term, fitted by expectation-maximisation and decoded with the Viterbi algorithm; the number of states was set to 3, and segments shorter than 30 s were merged with their closest neighbour. The recording was split into 4 segment(s) and 3 regime(s).
```

[`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
adds a regimes section with the figure and the table:

``` r

cardio_report(rr, file = "test_report.html", regimes = "hmm")
```

From a terminal, for one file or a whole folder:

``` sh
cardiocurver regimes data/ --method hmm --n-regimes 3 --out regimes.csv
cardiocurver plot data/s01.csv --what regimes --out s01_regimes.png
cardiocurver report data/ --regimes pelt --out reports/
```

In the app
([`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md)),
the Regimes tab draws the segments and adds them to the methods text and
the report when you ask.

## References

- Killick R, Fearnhead P, Eckley IA (2012). Optimal detection of
  changepoints with a linear computational cost. *Journal of the
  American Statistical Association*, 107, 1590-1598.
  [doi:10.1080/01621459.2012.737745](https://doi.org/10.1080/01621459.2012.737745)
- Scott AJ, Knott M (1974). A cluster analysis method for grouping means
  in the analysis of variance. *Biometrics*, 30, 507-512.
  [doi:10.2307/2529204](https://doi.org/10.2307/2529204)
- Zhang NR, Siegmund DO (2007). A modified Bayes information criterion
  with applications to the analysis of comparative genomic hybridization
  data. *Biometrics*, 63, 22-32.
  [doi:10.1111/j.1541-0420.2006.00662.x](https://doi.org/10.1111/j.1541-0420.2006.00662.x)
- Hamilton JD (1989). A new approach to the economic analysis of
  nonstationary time series and the business cycle. *Econometrica*, 57,
  357-384. [doi:10.2307/1912559](https://doi.org/10.2307/1912559)
- Rabiner LR (1989). A tutorial on hidden Markov models and selected
  applications in speech recognition. *Proceedings of the IEEE*, 77,
  257-286. [doi:10.1109/5.18626](https://doi.org/10.1109/5.18626)
