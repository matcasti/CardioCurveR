# CardioCurveR

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![CRAN
status](https://www.r-pkg.org/badges/version/CardioCurveR)](https://CRAN.R-project.org/package=CardioCurveR)
[![R-CMD-check](https://github.com/matcasti/CardioCurveR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/matcasti/CardioCurveR/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/matcasti/CardioCurveR/graph/badge.svg)](https://app.codecov.io/gh/matcasti/CardioCurveR)

**CardioCurveR** takes beat-to-beat RR intervals from the raw file to
publication-ready results: it reads the exports of most devices, cleans
and filters the signal, computes standard HRV indices, and fits models
of how the heart rate leaves and returns to rest.

![From raw files to models: import, prepare, describe and
model.](reference/figures/pipeline.svg)

From raw files to models: import, prepare, describe and model.

| Step | What you get | Main functions |
|----|----|----|
| Import | One object from text, CSV, Polar `.hrm`, Excel, R-peaks or heart rate, in any unit | [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md), [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md) |
| Prepare | Artifact detection and correction, filtering, detrending, resampling, phases | [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md), [`filter_signal()`](https://matcasti.github.io/CardioCurveR/reference/filter_signal.md), [`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md), [`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md) |
| Describe | Time, frequency (Welch, Lomb-Scargle, wavelet) and nonlinear HRV, in windows | [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md), [`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md), [`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md), [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md) |
| Model | Dual-logistic curve, BAND, SPARK and STATE | [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md), [`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md), [`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md), [`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md) |
| Classic models | Heart rate recovery, autoregressive spectra, IPFM, point process | [`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md), [`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md), [`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md), [`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md) |
| Check | Duration, artifacts and gaps of each recording, pass or fail | [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md) |
| Report | Parameters of any model, tables for papers, model comparison, group curves, a methods paragraph and an HTML report per recording | [`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md), [`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md), [`plot_cohort()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md), [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md), [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md) |
| Scale up | Whole folders in mixed formats, in parallel, without stopping on broken files, from R or the terminal | [`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md), [`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md) |

## Installation

``` r

install.packages("CardioCurveR")                    # CRAN release
# install.packages("remotes")
remotes::install_github("matcasti/CardioCurveR")    # development version
```

## A first look

[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)
creates a 20-minute recording of rest, exercise and recovery, with
artifacts. Replace it with `read_rri("your_file.txt")`.

``` r

library(CardioCurveR)

x <- clean_rri(simulate_rri(seed = 1))
x
#> <rri> 1727 beats over 19.99 min
#>   RR  : mean 691.6 ms (SD 123.0), range 403-892 ms
#>   HR  : mean 90.3 bpm
#>   Artifacts flagged: 27 (1.6%)
#>        time      RRi RRi_mean RRi_sd true_artifact  RRi_raw artifact
#>  0.00000000 803.7622      800     40         FALSE 803.7622    FALSE
#>  0.01339604 856.0300      800     40         FALSE 856.0300    FALSE
#>  0.02766320 868.8940      800     40         FALSE 868.8940    FALSE
#>  0.04214477 823.2111      800     40         FALSE 823.2111    FALSE
#>  0.05586495 779.3850      800     40         FALSE 779.3850    FALSE
#>  0.06885470 788.9324      800     40         FALSE 788.9324    FALSE
#>   ... 1721 more rows
```

``` r

plot(x)
```

![](reference/figures/README-readme-clean-1.svg)

Standard HRV indices of the first five minutes, all domains at once:

``` r

rest <- x[x$time < 5, ]
round(hrv_metrics(rest)[, c("mean_rr", "sdnn", "rmssd", "lf_nu", "hf_nu", "sd1", "sd2")], 1)
#>   mean_rr sdnn rmssd lf_nu hf_nu  sd1  sd2
#> 1   797.8 39.2    38  31.8  68.2 26.9 48.5
```

The dual-logistic model of exercise and recovery ([Castillo-Aguilar et
al., 2025](https://doi.org/10.1038/s41598-025-93654-6)):

``` r

fit <- estimate_RRi_curve(x)
round(coef(fit), 2)
#>   alpha    beta       c  lambda     phi     tau   delta 
#>  799.07 -379.77    0.85   -3.00   -2.02    6.00    2.99
plot(fit, which = "fit")
```

![](reference/figures/README-readme-fit-1.svg)

A whole folder, one table:

``` r

results <- rri_batch("data/recordings/", hrv_metrics, workers = 4)
```

or the same from a terminal, after `install_cli("~/.local/bin")`:

``` bash
cardiocurver hrv data/recordings/ --workers 4 --out hrv.csv
```

Every plot is a [`ggplot`](https://ggplot2.tidyverse.org), so
`+ theme_classic()`, `+ labs()` and `ggsave()` work as usual.

## Models

- **Dual-logistic**
  ([paper](https://doi.org/10.1038/s41598-025-93654-6)): rest, drop and
  recovery of the RR intervals in seven interpretable parameters, with
  sandwich and block-bootstrap uncertainty.
- **BAND** ([paper](https://doi.org/10.3390/technologies14090528)): the
  mean and variability of the RR intervals during exercise, and how the
  LF and HF shares follow them (exact two-stage fit, with a
  [Stan](https://mc-stan.org/) model for full Bayesian inference).
- **SPARK** ([preprint](https://doi.org/10.64898/2026.11.06.764976),
  [web app](https://matcasti.github.io/SPARK-app/)): an
  integrate-and-fire pacemaker driven by a fast *vagal-like* and a slow
  *sympathetic-like* state, reconstructed with an exact Kalman filter.
- **STATE** ([preprint](https://doi.org/10.64898/2026.11.02.763675)):
  how far a recording leaves rest during a challenge, whether it comes
  back and how long that takes, with censoring.
- **Classic models**: heart rate recovery (HRR60, T30 and the
  exponential time constant; [Imai et al.,
  1994](https://doi.org/10.1016/0735-1097(94)90150-3); [Cole et al.,
  1999](https://doi.org/10.1056/NEJM199910283411804)), autoregressive
  spectra ([Pagani et al.,
  1986](https://doi.org/10.1161/01.RES.59.2.178)), the IPFM pacemaker
  ([Mateo & Laguna, 2000](https://doi.org/10.1109/10.855925)) and the
  inverse Gaussian point-process model ([Barbieri et al.,
  2005](https://doi.org/10.1152/ajpheart.00482.2003)).

## Learn more

- [Visual
  tour](https://matcasti.github.io/CardioCurveR/articles/visual-tour.html)
- [Data
  preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.html)
  and [HRV
  analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.html)
- [Dual-logistic](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.html),
  [BAND](https://matcasti.github.io/CardioCurveR/articles/band.html),
  [SPARK](https://matcasti.github.io/CardioCurveR/articles/spark.html)
  and
  [STATE](https://matcasti.github.io/CardioCurveR/articles/state.html)
- [Classic models, tables and model
  comparison](https://matcasti.github.io/CardioCurveR/articles/classic-models.html)
- [Reports and
  reproducibility](https://matcasti.github.io/CardioCurveR/articles/reports.html):
  quality checks, group curves, the methods paragraph and HTML reports
- [Which function do I
  need?](https://matcasti.github.io/CardioCurveR/articles/function-guide.html)
- [Batch
  processing](https://matcasti.github.io/CardioCurveR/articles/batch-processing.html),
  the [command
  line](https://matcasti.github.io/CardioCurveR/articles/command-line.html)
  and [figures for
  publication](https://matcasti.github.io/CardioCurveR/articles/publication-plots.html)

## Citation

``` r

citation("CardioCurveR")
```

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
<https://doi.org/10.1038/s41598-025-93654-6>
