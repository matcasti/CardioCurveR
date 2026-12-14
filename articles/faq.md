# Frequently asked questions

Click a question to open its answer. Each one ends with where to read
more. If your question is not here, [open an
issue](https://github.com/matcasti/CardioCurveR/issues).

## Getting data in

My file does not read, or the wrong column is used

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
guesses the RR column from its name and values. When the guess is wrong,
name the columns and the unit yourself:

``` r

read_rri("participant_01.csv", column = "RR (ms)", time_column = "Time")
read_rri("export.txt", unit = "s")                  # values in seconds
read_rri("watch.csv", column = "HR", unit = "bpm")  # beat-to-beat heart rate
read_rri("peaks.txt", type = "peaks")               # R-peak times, not intervals
```

Any other argument goes to
[`data.table::fread()`](https://rdrr.io/pkg/data.table/man/fread.html),
for example `skip = 3` or `sep = ";"`. Excel files need the `readxl`
package. If nothing works, read the file your own way and pass the data
frame to
[`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md).

More: [Data
preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md).

Are my values in milliseconds, seconds or beats per minute?

[`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
and
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
decide from the median value: under 10 means seconds, between 25 and 250
means bpm, and anything else milliseconds. In a file, a header that
names the unit, such as `RR (ms)` or `HR [bpm]`, wins over the guess. A
message tells you when it converted bpm. Everything is stored in
milliseconds. Set `unit = "ms"`, `"s"` or `"bpm"` to skip the guess,
which is wise for unusual recordings such as a newborn or an athlete at
very low heart rate.

``` r

as_rri(c(0.80, 0.81, 0.79))            # seconds, converted
#> <rri> 3 beats over 1.60 s
#>   RR  : mean 800.0 ms (SD 10.0), range 790-810 ms
#>   HR  : mean 75.0 bpm
#>  time RRi
#>  0.80 800
#>  1.61 810
#>  2.40 790
as_rri(c(75, 74, 76), unit = "bpm")    # heart rate, converted
#> <rri> 3 beats over 1.60 s
#>   RR  : mean 800.1 ms (SD 10.7), range 789-811 ms
#>   HR  : mean 75.0 bpm
#>      time      RRi
#>  0.800000 800.0000
#>  1.610811 810.8108
#>  2.400284 789.4737
```

My time column is in minutes, or I have no time column

Without a time column the times are the cumulative sum of the intervals,
starting at the first beat. With one, the unit is read from the column
name (`time_min`, `Time (s)`, `t_ms`) or, if the name says nothing, from
how long the times last compared with the sum of the intervals. Times in
minutes stay in minutes and times in milliseconds become seconds, and a
message says so. Set `time_unit` yourself to skip the guess.

``` r

rr <- as_rri(sim_RRi)                    # times in minutes are recognised
#> Beat times look like minutes; set `time_unit` to override.
attr(rr, "time_unit")
#> [1] "min"
rr <- as_rri(sim_RRi, time_unit = "min")   # no message
```

The same check runs on long tables given to
[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
or
[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md),
so a study table with times in minutes is read correctly. `sim_RRi`
keeps its times in minutes and `sim_cohort` in seconds, so the two show
both cases.

My decimal separator is a comma

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads `0,812` as 0.812 and semicolon tables as used in many European
exports. A file of two integer columns separated by commas, such as
`1,800`, is read as two columns. If your file is unusual, set
`dec = ","` and `sep = ";"`, which go to
[`fread()`](https://rdrr.io/pkg/data.table/man/fread.html).

I have a raw ECG, not RR intervals

Read it with
[`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md)
(EDF, EDF+, BDF or text) and turn it into RR intervals with
[`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md).
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
does both when given an EDF or BDF file, so folders can mix RR files and
ECG files.

``` r

f <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
ecg_to_rri(read_ecg(f))
#> <rri> 32 beats over 27.88 s
#>   RR  : mean 898.4 ms (SD 40.2), range 824-992 ms
#>   HR  : mean 66.9 bpm
#>   time RRi
#>  1.372 872
#>  2.280 908
#>  3.216 936
#>  4.104 888
#>  4.960 856
#>  5.856 896
#>   ... 26 more rows
```

More: [From ECG to RR
intervals](https://matcasti.github.io/CardioCurveR/articles/ecg.md).

My device is not in the list

Any table with RR intervals works: read it with
[`read.csv()`](https://rdrr.io/r/utils/read.table.html),
[`readxl::read_excel()`](https://readxl.tidyverse.org/reference/read_excel.html)
or anything else, then call `as_rri(df, column = ...)`. Garmin `.fit`,
Polar, Elite HRV, Kubios, HRV Logger and EDF/BDF files are read directly
by
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md).

## Cleaning

How many artifacts are too many?

[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
warns when more than 5% of beats are flagged (`max_artifacts = 0.05`), a
common limit for short-term HRV.
[`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md)
checks this together with the length of the recording and the longest
gap, and says whether each check passes.

``` r

rr <- simulate_rri(artifacts = 0.03, seed = 1)
quality_rri(clean_rri(rr))
#> <rri_quality> passed all checks
#>   ok   duration       1199 s (at least 300 s)
#>   ok   artifacts      4.5% (at most 5.0%)
#>   ok   longest gap    1.62 s (at most 3.0 s)
#>        beats          1713 (0 missing), mean HR 90.4 bpm
```

For exercise tests a higher share is common; raise the limit knowingly
with `clean_rri(x, max_artifacts = 0.1)` and report it
([`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
does).

Should I interpolate artifacts or remove them?

Interpolation (`correct = "spline"`, the default) keeps the timing of
the series, which spectral methods need. Removal (`correct = "remove"`)
avoids invented values and suits time-domain indices of short, clean
recordings. Whatever you choose, keep it the same for every recording in
a study.

More: [Data
preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md).

The detector flags real beats during exercise

During hard exercise the RR intervals change fast, and a 20%
beat-to-beat rule can be too strict. Loosen it, or use only the range
and MAD rules:

``` r

clean_rri(x, percent = 0.3)
clean_rri(x, detect = c("range", "mad"))
```

Check the result with `plot(clean)`: corrected beats are marked.

## Heart rate variability

How do I get HRV for rest, exercise and recovery separately?

Mark the phases with
[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
and pass `by = "segment"` to
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md).
Use `-Inf` and `Inf` as the outer breaks so no beat is left out.

``` r

rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"), max_artifacts = 1)
ph <- segment_rri(rr, breaks = c(-Inf, 5, 10, Inf),
                  labels = c("rest", "exercise", "recovery"))
hrv_metrics(ph, domains = "time", by = "segment")[, c("segment", "mean_rr", "sdnn", "rmssd")]
#>    segment  mean_rr      sdnn    rmssd
#> 1     rest 816.2973  38.58961 38.02305
#> 2 exercise 532.2911 111.85001 16.52490
#> 3 recovery 708.9366  34.93019 30.72147
```

`window_rri(x, from, to)` keeps a single stretch.

I do not know when each phase started. Can the package find it?

Yes.
[`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)
finds where the RR intervals change level or variability and returns the
segments, ready for `hrv_metrics(by = "segment")` or `by = "regime"`.
`method = "hmm"` groups stretches that share a state, such as the rest
before exercise and the recovery after it. Clean the artifacts first: an
ectopic beat looks like a short regime.

``` r

reg <- detect_regimes(rr, method = "hmm", n_regimes = 3)
hrv_metrics(reg$data, domains = "time", by = "regime")[, c("regime", "mean_rr", "rmssd")]
#>   regime  mean_rr     rmssd
#> 1     R1 811.3470 37.583881
#> 2     R2 699.5769 29.781909
#> 3     R3 461.7058  9.364309
```

See [Changes of
regime](https://matcasti.github.io/CardioCurveR/articles/regimes.md) for
the methods and how to choose `min_length` and the penalty.

How do I follow HRV over time?

[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
computes the metrics in sliding windows. `window` and `step` are in
seconds, whatever the time unit of the recording.

``` r

w <- hrv_windowed(rr, window = 60, step = 30)
head(w[, c("mid", "rmssd")])
#>   mid    rmssd
#> 1 0.5 36.41946
#> 2 1.0 38.11637
#> 3 1.5 37.27178
#> 4 2.0 35.95973
#> 5 2.5 38.84303
#> 6 3.0 39.92246
plot(w, metrics = c("mean_hr", "rmssd"))
```

![](faq_files/figure-html/unnamed-chunk-10-1.png)

Which spectrum should I use?

Welch (the default) on the series resampled at 4 Hz is the most widely
used. Lomb-Scargle (`method = "lomb"`) works on the uneven beat times
directly and copes better with gaps. The autoregressive spectrum
([`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md))
gives smooth spectra from short recordings. The wavelet transform
([`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md))
shows how the spectrum changes over time. Report the method, the bands
and the recording length;
[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
writes it for you.

Why are my frequency-domain values NA or strange?

A band needs several cycles to be estimated: use at least 2 minutes for
HF and 5 minutes for LF power. Very short windows give `NA` or unstable
values. During exercise, breathing can be faster than 0.4 Hz; widen the
HF band with `bands = hrv_bands(hf = c(0.15, 0.6))`.

## Models

Which model should I use?

- **Rest, exercise and recovery of the RR intervals:** the dual-logistic
  model,
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md).
- **Variability and spectral shares during exercise:** BAND,
  [`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md).
- **Fast and slow autonomic drives:** SPARK,
  [`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md).
- **How far the recording leaves rest and whether it comes back:**
  STATE,
  [`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md).
- **Heart rate recovery after exercise:**
  [`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md).
- **Beat-by-beat statistics:** the point-process model,
  [`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md).

More: [Which function do I
need?](https://matcasti.github.io/CardioCurveR/articles/function-guide.md).

The dual-logistic fit looks wrong or parameters sit at their limits

The model expects rest, a drop and a recovery, with time in minutes.
Check that the recording covers all three, that times are in minutes
(`as_rri(..., time_unit = "min")` or a recording read with times), and
that artifacts are cleaned. If it still struggles, give it starting
values close to your data and more random starts:

``` r

estimate_RRi_curve(x, start_params = c(alpha = 900, beta = -450, c = 0.8,
                                       lambda = -3, phi = -2, tau = 4, delta = 4),
                   n_starts = 30)
```

The default Huber loss already limits the pull of outliers.

The fit warns, and [`print()`](https://rdrr.io/r/base/print.html) lists
the problem under “Check:”, when fewer than 5% of the beats fall before
the drop or after the recovery starts, or when a parameter ends at one
of its limits. The same notes are kept in `fit$diagnostics`:

``` r

r <- as_rri(sim_RRi, time_unit = "min")
fit <- suppressWarnings(estimate_RRi_curve(r[r$time > 6.5, ]))  # no rest
fit$diagnostics
#> [1] "only 0% of the beats come before the drop (tau): the recording may lack a rest period."                 
#> [2] "c, lambda, delta ended at a bound (2, -0.1, 6.5); widen `lower_lim`/`upper_lim` or check the recording."
```

R ignored an argument I gave, or says “unused argument”

Arguments in CardioCurveR use `snake_case`, so it is `conf_level`, not
`conf.level`, and `time_unit`, not `timeunit`. Where a function would
otherwise drop a misspelled argument without a word, it warns and
suggests the closest name:

``` r

fit <- estimate_RRi_curve(as_rri(sim_RRi, time_unit = "min"))
tab <- tidy_fit(fit, conf.level = 0.9)
#> Warning: `tidy_fit()` ignored unknown argument(s): `conf.level` (did you mean
#> `conf_level`?).
```

Every command-line command also lists its options with
`cardiocurver help <command>`.

How do I report the uncertainty of the parameters?

[`confint()`](https://rdrr.io/r/stats/confint.html) gives intervals from
the fitted curve,
[`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md)
a bootstrap (`type = "block"` keeps the autocorrelation of the
residuals), and
[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
a data frame with estimates and intervals for every model.
[`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md)
puts several fits side by side for a paper.

## Groups and large studies

How do I compare groups or sessions?

Fit every recording with
[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md),
then compare the parameters with
[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md).
Repeated measures get a random intercept:

``` r

cohort <- fit_cohort("recordings/", design = participants)
compare_groups(cohort, ~ group + age)
compare_groups(cohort, ~ session, random = ~ 1 | participant)
```

[`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
fits one nonlinear mixed model to the whole study, which helps when
single recordings are noisy.

More: [Comparing
groups](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.md).

I have hundreds of files

[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
reads, cleans and analyses a whole folder, with `workers = 4` for
parallel work on Linux and macOS. A file that fails does not stop the
others; its error is kept in the result. From a terminal,
`cardiocurver hrv data/ --workers 4 --out hrv.csv` does the same.

More: [Batch
processing](https://matcasti.github.io/CardioCurveR/articles/batch-processing.md),
[Command
line](https://matcasti.github.io/CardioCurveR/articles/command-line.md).

## Figures and reports

How do I change the look of a plot?

Every plot is a ggplot, or a patchwork of ggplots, so the usual tools
work. Use `+` on a single plot and `&` on a patchwork:

``` r

plot(rr) + ggplot2::labs(title = "Participant 01") + ggplot2::theme_classic(base_size = 10)
```

![](faq_files/figure-html/unnamed-chunk-15-1.png)

[`cardio_colors()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md)
gives the palette and
[`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md)
the theme, to match your own plots. More: [Figures for
publication](https://matcasti.github.io/CardioCurveR/articles/publication-plots.md).

How do I write the methods section?

[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
writes a paragraph from the objects you used (cleaning, quality checks,
HRV, models, group comparisons), with references and DOIs. Use
`format = "markdown"` in R Markdown or Quarto.

The HTML report does not build

[`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
needs `rmarkdown` and pandoc, which come with RStudio. In a plain R
session, check
[`rmarkdown::pandoc_available()`](https://pkgs.rstudio.com/rmarkdown/reference/pandoc_available.html).
From a terminal, `cardiocurver report file.csv --out report.html` uses
the same engine.

## Working without code

I do not use R. Can I still use the package?

Yes, in two ways.
[`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md)
opens a point-and-click app in the browser: load a file, clean it, see
HRV and the model, and download the results and a report. The
`cardiocurver` command runs the main analyses from a terminal.

More: [Interactive
app](https://matcasti.github.io/CardioCurveR/articles/interactive-app.md),
[Command
line](https://matcasti.github.io/CardioCurveR/articles/command-line.md).

Where is the help for a function, an object or a command?

- [`?hrv_metrics`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
  for a function, and
  [`?RRi_fit`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
  [`?rri`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  or
  [`?band_fit`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)
  for the objects they return, with their methods.
- `cardiocurver help` and `cardiocurver help hrv` for the command line.
- [Which function do I
  need?](https://matcasti.github.io/CardioCurveR/articles/function-guide.md)
  maps tasks to functions.

Can I use the package to teach?

Yes.
[`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md)
makes recordings of classic experiments (rest, active standing, paced
breathing, exercise, an incremental test, mental stress) whose phases
are known,
[`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md)
plants errors for students to find and
[`artifact_agreement()`](https://matcasti.github.io/CardioCurveR/reference/artifact_agreement.md)
scores them, and
[`simulate_study()`](https://matcasti.github.io/CardioCurveR/reference/simulate_study.md)
makes a whole trial with a known group effect. The article [Teaching
with simulated
data](https://matcasti.github.io/CardioCurveR/articles/teaching.md) has
exercises with solutions.

Does every result come with a plot and a methods sentence?

Yes, that is a rule of the package: whatever a function returns can be
printed, plotted, turned into a table
([`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md),
or it already is one) and described by
[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md).
Automatic tests check it for every class. The [style
guide](https://matcasti.github.io/CardioCurveR/articles/style-guide.md)
lists the rules and the few exceptions.

How do I cite CardioCurveR?

Run `citation("CardioCurveR")`. Please also cite the paper of each model
you use;
[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
lists them.
