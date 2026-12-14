
# CardioCurveR <a href="https://matcasti.github.io/CardioCurveR/"><img src="logo.png" align="right" height="139" alt="CardioCurveR website" /></a>

<!-- README.md is generated from README.Rmd. Please edit that file -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![CRAN
status](https://www.r-pkg.org/badges/version/CardioCurveR)](https://CRAN.R-project.org/package=CardioCurveR)
[![R-CMD-check](https://github.com/matcasti/CardioCurveR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/matcasti/CardioCurveR/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/matcasti/CardioCurveR/graph/badge.svg)](https://app.codecov.io/gh/matcasti/CardioCurveR)

**CardioCurveR** takes beat-to-beat RR intervals from the raw file to
publication-ready results: it reads the exports of most devices or
detects the beats in a raw ECG, cleans and filters the signal, computes
standard HRV indices, fits models of how the heart rate leaves and
returns to rest, and compares them between groups. Colleagues who do not
code can do the same in an interactive app.

<figure>
<img src="man/figures/pipeline.svg"
alt="From raw files to models: import, prepare, describe and model." />
<figcaption aria-hidden="true">From raw files to models: import,
prepare, describe and model.</figcaption>
</figure>

| Step            | What you get                                                                                                                     | Main functions                                                                        |
|-----------------|----------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------|
| Import          | One object from text, CSV, Polar, Garmin `.fit`, Excel, R-peaks or heart rate, in any unit                                       | `read_rri()`, `as_rri()`                                                              |
| ECG             | R peaks of a raw ECG (Pan-Tompkins) from EDF, BDF or text, checked by eye and against a reference                                | `read_ecg()`, `detect_rpeaks()`, `plot_ecg()`, `ecg_to_rri()`                         |
| Prepare         | Artifact detection and correction, filtering, detrending, resampling, phases                                                     | `clean_rri()`, `filter_signal()`, `detrend_rri()`, `segment_rri()`                    |
| Describe        | Time, frequency (Welch, Lomb-Scargle, wavelet) and nonlinear HRV, in windows                                                     | `hrv_metrics()`, `psd_rri()`, `cwt_rri()`, `hrv_windowed()`                           |
| Find regimes    | Where the rhythm changes, without protocol times, and which stretches share a state (PELT, hidden Markov model)                  | `detect_regimes()`                                                                    |
| Model           | Dual-logistic curve, BAND, SPARK and STATE                                                                                       | `estimate_RRi_curve()`, `fit_band()`, `fit_spark()`, `state_recovery()`               |
| Classic models  | Heart rate recovery, autoregressive spectra, IPFM, point process                                                                 | `fit_hrr()`, `psd_ar()`, `simulate_ipfm()`, `fit_pointprocess()`                      |
| Check           | Duration, artifacts and gaps of each recording, pass or fail                                                                     | `quality_rri()`                                                                       |
| Report          | Parameters of any model, tables for papers, model comparison, group curves, a methods paragraph and an HTML report per recording | `fit_table()`, `compare_fits()`, `plot_cohort()`, `methods_text()`, `cardio_report()` |
| Compare groups  | Every participant fitted, parameters compared with linear or mixed models, or one nonlinear mixed model for the whole study      | `fit_cohort()`, `compare_groups()`, `fit_mixed_curve()`                               |
| Point and click | Load, clean, explore and download results and reports without code                                                               | `cardio_app()`                                                                        |
| Scale up        | Whole folders in mixed formats, in parallel, without stopping on broken files, from R or the terminal                            | `rri_batch()`, `cardio_cli()`                                                         |
| Teach           | Classic experiments with known phases, planted artifacts to find, whole studies with a known effect, and exercises               | `simulate_protocol()`, `add_artifacts()`, `simulate_study()`                          |

## Installation

``` r
install.packages("CardioCurveR")                    # CRAN release
# install.packages("remotes")
remotes::install_github("matcasti/CardioCurveR")    # development version
```

## A first look

`simulate_rri()` creates a 20-minute recording of rest, exercise and
recovery, with artifacts. Replace it with `read_rri("your_file.txt")`.

``` r
library(CardioCurveR)

x <- clean_rri(simulate_rri(seed = 1))
x
#> <rri> 1730 beats over 19.98 min
#>   RR  : mean 690.1 ms (SD 121.7), range 409-893 ms
#>   HR  : mean 90.5 bpm
#>   Artifacts flagged: 26 (1.5%)
#>        time      RRi RRi_mean RRi_sd true_artifact       x_p          x_s
#>  0.00000000 825.6383      800     40         FALSE 0.4328445  0.019640831
#>  0.01376064 813.0405      800     40         FALSE 0.4411992  0.004321906
#>  0.02731131 767.2658      800     40         FALSE 0.3736520 -0.002057555
#>  0.04009908 759.6140      800     40         FALSE 0.3277480 -0.002532190
#>  0.05275931 788.9517      800     40         FALSE 0.3557160  0.003013275
#>  0.06590851 822.9774      800     40         FALSE 0.4381278  0.011615752
#>   RRi_raw artifact
#>  825.6383    FALSE
#>  813.0405    FALSE
#>  767.2658    FALSE
#>  759.6140    FALSE
#>  788.9517    FALSE
#>  822.9774    FALSE
#>   ... 1724 more rows
```

``` r
plot(x)
```

<img src="man/figures/README-readme-clean-1.svg" width="100%" />

Standard HRV indices of the first five minutes, all domains at once:

``` r
rest <- x[x$time < 5, ]
round(hrv_metrics(rest)[, c("mean_rr", "sdnn", "rmssd", "lf_nu", "hf_nu", "sd1", "sd2")], 1)
#>   mean_rr sdnn rmssd lf_nu hf_nu  sd1  sd2
#> 1   789.4 33.9  33.1  26.9  73.1 23.4 41.8
```

The dual-logistic model of exercise and recovery ([Castillo-Aguilar et
al., 2025](https://doi.org/10.1038/s41598-025-93654-6)):

``` r
fit <- estimate_RRi_curve(x)
round(coef(fit), 2)
#>   alpha    beta       c  lambda     phi     tau   delta 
#>  789.55 -364.00    0.88   -2.94   -2.26    5.95    3.05
plot(fit, which = "fit")
```

<img src="man/figures/README-readme-fit-1.svg" width="100%" />

Groups of participants, compared on every parameter:

``` r
cohort <- fit_cohort("data/recordings/", design = participants)
compare_groups(cohort, ~ group + age)
```

A whole folder, one table:

``` r
results <- rri_batch("data/recordings/", hrv_metrics, workers = 4)
```

or the same from a terminal, after `install_cli("~/.local/bin")`:

``` bash
cardiocurver hrv data/recordings/ --workers 4 --out hrv.csv
```

Every plot is a [`ggplot`](https://ggplot2.tidyverse.org), so
`+ theme_classic()`, `+ labs()` and `ggsave()` work as usual. To explore
a recording without code, run `cardio_app()`.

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
- [Comparing
  groups](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.html),
  [from ECG to RR
  intervals](https://matcasti.github.io/CardioCurveR/articles/ecg.html)
  and the [interactive
  app](https://matcasti.github.io/CardioCurveR/articles/interactive-app.html)
- [Reports and
  reproducibility](https://matcasti.github.io/CardioCurveR/articles/reports.html):
  quality checks, group curves, the methods paragraph and HTML reports
- [Which function do I
  need?](https://matcasti.github.io/CardioCurveR/articles/function-guide.html)
- [Frequently asked
  questions](https://matcasti.github.io/CardioCurveR/articles/faq.html)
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
