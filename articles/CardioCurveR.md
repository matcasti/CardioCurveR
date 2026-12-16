# Get Started

This page takes one real recording of rest, exercise and recovery from
the raw file to results: read, clean, describe and model. Each step is
one or two lines of code and a figure.

![The CardioCurveR workflow: import, prepare, describe and
model.](pipeline.svg)

The CardioCurveR workflow: import, prepare, describe and model.

## Install and load

``` r

install.packages("CardioCurveR")
# development version: remotes::install_github("matcasti/CardioCurveR")
```

``` r

library(CardioCurveR)
library(ggplot2) # optional: every plot is a ggplot you can modify
```

## 1. Read a recording

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads plain RR exports (one interval per line), CSV and TSV tables,
Polar `.hrm`, Excel and gzip files, R-peak times and beat-to-beat heart
rate. It detects the unit (ms, s or bpm) and the decimal mark, and
returns an `rri` object with the time of each beat.

To follow along, download
[`example_data.txt`](https://matcasti.github.io/CardioCurveR/articles/example_data.txt),
a recording of about 23 minutes with one interval per line.

``` r

rr <- read_rri("example_data.txt")
rr
#> <rri> 2001 beats over 1372.16 s
#>   RR  : mean 686.4 ms (SD 160.2), range 102-1500 ms
#>   HR  : mean 95.1 bpm
#>   time  RRi
#>  1.312 1312
#>  2.100  788
#>  2.978  878
#>  3.782  804
#>  4.588  806
#>  5.474  886
#>   ... 1995 more rows
```

Use `read_rri(file.choose())` to pick a file interactively, or
`as_rri(time, RRi)` if the data are already in R.

## 2. Clean it

Raw recordings contain ectopic beats, missed beats and noise, which bias
every HRV index.
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
flags them with three rules (physiological range, change from the last
good beat and a robust local deviation) and replaces them by
interpolation. The plot shows each corrected beat: the original value
(x, or a triangle when it is off the scale) and its correction (dot).

``` r

rr_clean <- clean_rri(rr)
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices
#> from this recording may be unreliable.
plot(rr_clean)
```

![](CardioCurveR_files/figure-html/unnamed-chunk-4-1.svg)

This recording is noisy: more than 10% of the beats were corrected, and
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
warns about it. Indices of beat-to-beat variability are less reliable
here; the model of the overall curve in step 4 is much less sensitive.
See [Data
preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md)
for the rules, their thresholds and other correction methods.

## 3. Describe the variability

[`window_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
cuts a segment (in the time unit of the recording, seconds here).
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
returns the standard time-domain, frequency-domain and nonlinear indices
in one row.

``` r

rest <- window_rri(rr_clean, from = 0, to = 240) # first 4 minutes
hrv <- hrv_metrics(rest)
round(hrv[, c("mean_rr", "sdnn", "rmssd", "lf_nu", "hf_nu", "sd1", "sd2")], 1)
#>   mean_rr sdnn rmssd lf_nu hf_nu  sd1  sd2
#> 1   798.3 45.4  59.6  31.2  68.8 42.2 48.3
```

``` r

plot(psd_rri(rest))
```

![](CardioCurveR_files/figure-html/unnamed-chunk-6-1.svg)

``` r

plot_poincare(rest)
```

![](CardioCurveR_files/figure-html/unnamed-chunk-7-1.svg)

[HRV
analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md)
covers every index, spectra, wavelets and indices in moving windows.

## 4. Model the exercise response

The dual-logistic model ([Castillo-Aguilar et al.,
2025](https://doi.org/10.1038/s41598-025-93654-6)) describes the drop of
the RR intervals at the start of exercise and their recovery afterwards
with seven interpretable parameters:

![The parameters of the dual-logistic model on an RR
curve.](illustrative_curve.svg)

The parameters of the dual-logistic model on an RR curve.

| Parameter    | Meaning                                         |
|--------------|-------------------------------------------------|
| α (`alpha`)  | resting RR interval (ms)                        |
| β (`beta`)   | size of the drop during exercise (ms, negative) |
| λ (`lambda`) | steepness of the drop                           |
| τ (`tau`)    | time of the drop (min)                          |
| c (`c`)      | share of the drop recovered afterwards          |
| φ (`phi`)    | steepness of the recovery                       |
| δ (`delta`)  | delay from the drop to the recovery (min)       |

[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
fits it with a robust (Huber) loss, so the occasional bad beat does not
pull the curve. Times are converted to minutes.

``` r

fit <- estimate_RRi_curve(rr_clean)
summary(fit)
#> Summary of RRi_fit Object
#> Optimization Method: L-BFGS-B 
#> Estimated Parameters:
#>          Estimate Std. Error z value Pr(>|z|)    
#> alpha   798.38025    2.20121  362.70   <2e-16 ***
#> beta   -437.93906   23.55704  -18.59   <2e-16 ***
#> c         0.77010    0.01386   55.57   <2e-16 ***
#> lambda   -3.10460    0.23772  -13.06   <2e-16 ***
#> phi      -1.69047    0.16501  -10.24   <2e-16 ***
#> tau       7.82487    0.03281  238.51   <2e-16 ***
#> delta     2.25898    0.13272   17.02   <2e-16 ***
#> (Sandwich standard errors; they ignore autocorrelation, see boot_RRi_parameters())
#> 
#> Objective Value (Huber loss): 2023122
#> Residual Sum of Squares (RSS): 4653301 
#> Total Sum of Squares (TSS): 27984687 
#> R-squared: 0.8337 
#> Root Mean Squared Error (RMSE): 48.2  ms 
#> Mean Absolute Percentage Error (MAPE): 5.9  % 
#> Number of observations: 2001 
#> Convergence Code: 0
```

``` r

plot(fit)
```

![](CardioCurveR_files/figure-html/unnamed-chunk-9-1.svg)

The top panel shows the data and the fitted curve. The residuals should
look like noise around zero, without a trend over time.

[`dual_logistic_features()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic_features.md)
turns the parameters into quantities that are easier to report, such as
the nadir, the recovered fraction and the durations of the drop and the
recovery:

``` r

feat <- dual_logistic_features(fit)
round(feat[, c("baseline_rr", "nadir_rr", "nadir_time", "recovery_fraction",
               "drop_duration", "recovery_duration")], 2)
#>   baseline_rr nadir_rr nadir_time recovery_fraction drop_duration
#> 1      798.38   415.11       8.83              0.77          1.42
#>   recovery_duration
#> 1               2.6
```

The standard errors in
[`summary()`](https://rdrr.io/r/base/summary.html) ignore the
autocorrelation of RR intervals. For confidence intervals that respect
it, use the moving-block bootstrap in
[`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md),
described in [The dual-logistic
model](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.md).

## 5. Customise the figures

Every [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method
returns a ggplot (or a patchwork of ggplots), so the usual tools apply:

``` r

plot(fit, which = "fit") +
  labs(title = NULL, x = "Time since start (min)") +
  theme_classic()
```

![](CardioCurveR_files/figure-html/unnamed-chunk-11-1.svg)

[`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md),
[`cardio_colors()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md)
and the options `CardioCurveR.theme` and `CardioCurveR.colors` change
the look of every plot at once; see [Figures for
publication](https://matcasti.github.io/CardioCurveR/articles/publication-plots.md).

## Where to go next

| I want to… | Read |
|----|----|
| find the function for a task | [Which function do I need?](https://matcasti.github.io/CardioCurveR/articles/function-guide.md) |
| get a quick answer to a common question | [Frequently asked questions](https://matcasti.github.io/CardioCurveR/articles/faq.md) |
| see every step on one page | [A visual tour](https://matcasti.github.io/CardioCurveR/articles/visual-tour.md) |
| read other formats, fix units, cut phases | [Data preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md) |
| start from a raw ECG (EDF, BDF, text) | [From ECG to RR intervals](https://matcasti.github.io/CardioCurveR/articles/ecg.md) |
| compute HRV indices, spectra and windows | [HRV analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md) |
| report the exercise curve and its uncertainty | [The dual-logistic model](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.md) |
| model variability and the LF/HF shares over time | [BAND](https://matcasti.github.io/CardioCurveR/articles/band.md) |
| separate fast vagal-like and slow sympathetic-like drives | [SPARK](https://matcasti.github.io/CardioCurveR/articles/spark.md) |
| measure how far a recording leaves rest and when it returns | [STATE](https://matcasti.github.io/CardioCurveR/articles/state.md) |
| use heart rate recovery, AR spectra or the point-process model | [Classic models](https://matcasti.github.io/CardioCurveR/articles/classic-models.md) |
| make a parameter table for a paper or compare models | [Classic models](https://matcasti.github.io/CardioCurveR/articles/classic-models.html#tables-for-papers-and-model-comparison) |
| compare groups or sessions, with mixed models | [Comparing groups](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.md) |
| check which recordings are usable | [Reports and reproducibility](https://matcasti.github.io/CardioCurveR/articles/reports.html#quality-checks) |
| plot group mean curves or write the methods paragraph | [Reports and reproducibility](https://matcasti.github.io/CardioCurveR/articles/reports.md) |
| keep an HTML report of each recording | [Reports and reproducibility](https://matcasti.github.io/CardioCurveR/articles/reports.html#an-html-report-per-recording) |
| process a whole folder | [Batch processing](https://matcasti.github.io/CardioCurveR/articles/batch-processing.md) |
| run it from a terminal or a pipeline | [Command line](https://matcasti.github.io/CardioCurveR/articles/command-line.md) |
| explore a recording without code | [Interactive app](https://matcasti.github.io/CardioCurveR/articles/interactive-app.md) |

To cite the package and the models, run `citation("CardioCurveR")`.
