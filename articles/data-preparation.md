# Reading and preparing data

Good HRV starts with good beats. This page covers the four steps that
come before any analysis:

1.  **Read** the file, whatever its layout or unit.
2.  **Clean** ectopic, missed and spurious beats.
3.  **Detrend or resample** when a method needs it.
4.  **Cut** the recording into the segments you want to compare.

## The `rri` object

Every function accepts a plain numeric vector, a data frame or an `rri`
object. An `rri` is a data frame with `time` and `RRi` (always in
milliseconds) that remembers the unit of `time` (seconds or minutes) and
prints a short summary.

``` r

x <- c(812, 798, 805, 790, 1580, 801, 795)  # a missed beat at position 5
rr <- as_rri(x)
rr
#> <rri> 7 beats over 5.57 s
#>   RR  : mean 911.6 ms (SD 294.8), range 790-1580 ms
#>   HR  : mean 69.7 bpm
#>   time  RRi
#>  0.812  812
#>  1.610  798
#>  2.415  805
#>  3.205  790
#>  4.785 1580
#>  5.586  801
#>   ... 1 more rows
```

Units are detected from the values: a median below 10 is read as
seconds, between 25 and 250 as heart rate in bpm, and anything else as
milliseconds. Set `unit` when you know it:

``` r

as_rri(c(0.812, 0.798, 0.805), unit = "s")$RRi
#> [1] 812 798 805
as_rri(c(74, 75, 76), unit = "bpm")$RRi
#> [1] 810.8108 800.0000 789.4737
```

## Reading files

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads one file and works out its layout. Here are five files as
different devices and programs write them, all read with the same call.

``` r

dir <- file.path(tempdir(), "formats")
dir.create(dir, showWarnings = FALSE)
beats <- round(simulate_rri(duration = 3, artifacts = 0, seed = 1)$RRi)

# 1. one value per line, no header (most chest-strap apps)
writeLines(as.character(beats), file.path(dir, "plain.txt"))

# 2. semicolon table with timestamps (data logger)
stamp <- format(as.POSIXct("2026-03-04 09:00:00", tz = "UTC") + cumsum(beats) / 1000,
                "%Y-%m-%d %H:%M:%OS3")
writeLines(c("timestamp;RR-interval [ms]", paste(stamp, beats, sep = ";")),
           file.path(dir, "logger.csv"))

# 3. seconds with decimal commas (spreadsheet in a Spanish locale)
writeLines(c("IBI (s)", sub(".", ",", format(beats / 1000), fixed = TRUE)),
           file.path(dir, "excel_export.csv"))

# 4. R-peak times from an ECG peak detector
writeLines(c("peak_time_s", format(cumsum(beats) / 1000, nsmall = 3)),
           file.path(dir, "peaks.txt"))

# 5. Polar .hrm
writeLines(c("[Params]", "Version=106", "", "[HRData]", as.character(beats)),
           file.path(dir, "session.hrm"))

files <- list.files(dir, full.names = TRUE)
sapply(setNames(files, basename(files)), function(f) round(mean(read_rri(f)$RRi), 1))
#> excel_export.csv       logger.csv        peaks.txt        plain.txt 
#>            796.6            796.6            796.7            796.6 
#>      session.hrm 
#>            796.6
```

The five files give the same series (the peak file has one interval
fewer, because the first peak has no interval before it). Things
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
handles for you:

| In the file | What happens |
|----|----|
| a header with a unit (`[ms]`, `(s)`, `bpm`) | used as the unit |
| several columns | the RR column is found by name (`RR`, `RRi`, `IBI`, `NN`, …) or set with `column` |
| a time or timestamp column | used as beat times; the first stamp is kept in `attr(x, "start_time")` |
| an increasing series of times | read as R-peak times and turned into intervals (`type = "peaks"`) |
| decimal commas, `;` separators | detected |
| `.gz`, `.xlsx` (with `readxl`) | read directly |

Nothing is removed while reading, so every correction you make later is
explicit and reproducible.

## Cleaning artifacts

Missed beats, ectopic beats and detection errors bias every HRV index,
especially RMSSD and HF power.
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
runs two steps you can also call separately:

- [`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md)
  flags beats with one or more rules: `"range"` (physiological limits),
  `"percent"` (change from the last accepted beat), `"quotient"`,
  `"mad"` ([Hampel](https://doi.org/10.1080/01621459.1974.10482962)
  filter) and `"loess"`;
- [`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md)
  replaces them (`"spline"`, `"linear"`, `"median"`) or drops them
  (`"remove"`).

``` r

rr <- simulate_rri(seed = 7, artifacts = 0.02)
flags <- detect_artifacts(rr)
head(attr(flags, "by_method"))   # which rule flagged each beat
#>      range percent   mad
#> [1,] FALSE   FALSE FALSE
#> [2,] FALSE   FALSE FALSE
#> [3,] FALSE   FALSE FALSE
#> [4,] FALSE   FALSE FALSE
#> [5,] FALSE   FALSE FALSE
#> [6,] FALSE   FALSE FALSE
colSums(attr(flags, "by_method"))
#>   range percent     mad 
#>       3      51      50
```

``` r

rr_clean <- clean_rri(rr)
plot(rr_clean)
```

![](data-preparation_files/figure-html/unnamed-chunk-6-1.svg)

The cleaned object keeps the original values in `RRi_raw`, a logical
`artifact` column, and a record of what was done:

``` r

attr(rr_clean, "cleaning")[c("share_flagged", "detect", "correct")]
#> $share_flagged
#> [1] 0.02954809
#> 
#> $detect
#> [1] "range"   "percent" "mad"    
#> 
#> $correct
#> [1] "spline"
```

[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
warns when more than 5% of beats are flagged (`max_artifacts`), because
HRV indices from such recordings are unreliable.

### Choosing the rules

Use stricter or looser limits for your population. An athlete at rest
can have RR intervals above 1500 ms, and a child during exercise below
300 ms:

``` r

athlete <- clean_rri(rr, range = c(300, 2200), percent = 0.25)
mean(athlete$artifact)
#> [1] 0.02954809
```

For recordings with large, fast changes (sprints, tilt tests) prefer
`detect = c("range", "mad")`, which follows the local level instead of
the previous beat.

## Detrending and resampling

Frequency-domain HRV assumes a stationary series.
[`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md)
removes slow trends with the smoothness-priors method ([Tarvainen et
al., 2002](https://doi.org/10.1109/10.979357)); `lambda` sets how slow a
trend must be to be removed.

``` r

seg <- window_rri(rr_clean, from = 8, to = 14)     # recovery, with a trend
dt <- detrend_rri(seg, lambda = 500)

library(ggplot2)
ggplot(dt, aes(time)) +
  geom_line(data = seg, aes(y = RRi), colour = "grey60") +
  geom_line(aes(y = trend), colour = cardio_colors()[["fit"]], linewidth = 1) +
  labs(x = "Time (min)", y = "RR interval (ms)",
       title = "Smoothness-priors trend removed before spectral analysis") +
  theme_cardio()
```

![](data-preparation_files/figure-html/unnamed-chunk-9-1.svg)

[`resample_rri()`](https://matcasti.github.io/CardioCurveR/reference/resample_rri.md)
interpolates the tachogram at a constant rate (4 Hz by default), which
is what Welch and wavelet methods need.
[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md)
and
[`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md)
call it for you.

``` r

head(resample_rri(seg, fs = 4))
#>       time      RRi
#> 1 480.4142 472.9354
#> 2 480.6642 476.2976
#> 3 480.9142 478.2198
#> 4 481.1642 477.8850
#> 5 481.4142 475.3162
#> 6 481.6642 462.7032
```

## Cutting segments

[`window_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
keeps one time window;
[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
labels the whole recording, which is handy for comparing phases. Times
are in the unit of the recording (minutes here).

``` r

phases <- segment_rri(rr_clean, breaks = c(0, 5, 10, 20),
                      labels = c("rest", "exercise", "recovery"))
table(phases$segment)
#> 
#>     rest exercise recovery 
#>      384      540      802

do.call(rbind, lapply(split(phases, phases$segment), function(s)
  hrv_time(as_rri(s, time_unit = "min"))[, c("mean_rr", "sdnn", "rmssd")]))
#>           mean_rr      sdnn    rmssd
#> rest     774.6037  36.05146 33.80120
#> exercise 548.5174 108.25319 17.44614
#> recovery 741.5304  36.66958 33.44157
```

``` r

ggplot(phases, aes(time, RRi, colour = segment)) +
  geom_line() +
  scale_colour_manual(values = c(rest = "#0072B2", exercise = "#D55E00", recovery = "#009E73")) +
  labs(title = "Phases from segment_rri()", x = "Time (min)", y = "RR interval (ms)",
       colour = NULL) +
  theme_cardio()
```

![](data-preparation_files/figure-html/unnamed-chunk-12-1.svg)

## Checklist

- Read with
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  and check the printed range and mean HR.
- Plot the raw series with
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) before
  anything else.
- Clean with
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md);
  look at the share flagged and at the plot.
- Detrend only for frequency-domain or nonlinear indices of
  non-stationary segments.
- Report the rules, limits and share of corrected beats in your methods.

## References

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
<https://doi.org/10.1161/01.CIR.93.5.1043>

Hampel, F. R. (1974). The influence curve and its role in robust
estimation. *Journal of the American Statistical Association*, 69(346),
383-393. <https://doi.org/10.1080/01621459.1974.10482962>

Piskorski, J., & Guzik, P. (2005). Filtering Poincaré plots.
*Computational Methods in Science and Technology*, 11(1), 39-48.
<https://doi.org/10.12921/cmst.2005.11.01.39-48>

Tarvainen, M. P., Ranta-aho, P. O., & Karjalainen, P. A. (2002). An
advanced detrending method with application to HRV analysis. *IEEE
Transactions on Biomedical Engineering*, 49(2), 172-175.
<https://doi.org/10.1109/10.979357>
