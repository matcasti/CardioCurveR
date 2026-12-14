![CardioCurveR logo](logo.png)

From the raw beat to the published result

CardioCurveR reads RR intervals from most devices or finds the beats in
a raw ECG, cleans them, computes standard heart rate variability, fits
models of how the heart rate leaves and returns to rest, and compares
them between groups. One package, from R, the terminal or a
point-and-click app.

[Get
started](https://matcasti.github.io/CardioCurveR/articles/CardioCurveR.md)
[Visual
tour](https://matcasti.github.io/CardioCurveR/articles/visual-tour.md)
[Which function do I
need?](https://matcasti.github.io/CardioCurveR/articles/function-guide.md)
[FAQ](https://matcasti.github.io/CardioCurveR/articles/faq.md)

[![CRAN
status](https://www.r-pkg.org/badges/version/CardioCurveR)](https://CRAN.R-project.org/package=CardioCurveR)
[![R-CMD-check](https://github.com/matcasti/CardioCurveR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/matcasti/CardioCurveR/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/matcasti/CardioCurveR/graph/badge.svg)](https://app.codecov.io/gh/matcasti/CardioCurveR)

## What it does

[Import and clean Text, CSV, Excel, Polar, Garmin `.fit`, R peaks or
heart rate, in any unit. Artifacts found and corrected, filters,
detrending,
phases.](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md)
[Start from the ECG R peaks of a raw ECG in EDF, BDF or text with the
Pan-Tompkins detector, checked by eye and against a
reference.](https://matcasti.github.io/CardioCurveR/articles/ecg.md)
[Describe Time, frequency (Welch, Lomb-Scargle, autoregressive, wavelet)
and nonlinear HRV, whole or in moving
windows.](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md)
[Model Dual-logistic, BAND, SPARK and STATE, plus heart rate recovery,
IPFM and the point-process
model.](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.md)
[Compare groups Every participant fitted, parameters compared with
linear or mixed models, or one nonlinear mixed model for the
study.](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.md)
[Report Quality checks, tables for papers, a methods paragraph with
references and an HTML report per
recording.](https://matcasti.github.io/CardioCurveR/articles/reports.md)
[Scale up Whole folders in mixed formats, in parallel, from R or with
the `cardiocurver` command
line.](https://matcasti.github.io/CardioCurveR/articles/batch-processing.md)
[Point and click `cardio_app()` loads, cleans, explores and reports a
recording without a line of
code.](https://matcasti.github.io/CardioCurveR/articles/interactive-app.md)

## Gallery

[![Tachogram with corrected
artifacts](gallery/clean.svg)](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md)

Artifacts found and corrected

[![Dual-logistic fit of an exercise
test](gallery/dual-logistic.svg)](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.md)

Dual-logistic model of exercise and recovery

[![ECG with detected R
peaks](gallery/ecg.svg)](https://matcasti.github.io/CardioCurveR/articles/ecg.md)

R peaks detected in a raw ECG

[![Power spectrum with VLF, LF and HF
bands](gallery/spectrum.svg)](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md)

Power spectrum at rest

[![Mean curves of two
groups](gallery/groups.svg)](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.md)

Mean curve of each group

[![RR intervals split into three
regimes](gallery/regimes.svg)](https://matcasti.github.io/CardioCurveR/articles/regimes.md)

Changes of regime found by a hidden Markov model

## Installation

``` r

install.packages("CardioCurveR")                    # CRAN release
# install.packages("remotes")
remotes::install_github("matcasti/CardioCurveR")    # development version
```

## A first look

``` r

library(CardioCurveR)

x <- clean_rri(read_rri("participant_01.txt"))   # or simulate_rri(seed = 1)
plot(x)
hrv_metrics(x[x$time < 5, ])                       # HRV of the first five minutes
fit <- estimate_RRi_curve(x)                       # exercise and recovery
plot(fit)

cohort <- fit_cohort("data/recordings/", design = participants)
compare_groups(cohort, ~ group + age)              # groups, adjusted for age
methods_text(cohort)                               # the paragraph for the paper

cardio_app()                                       # or explore it all in a browser
```

From a terminal, after `install_cli("~/.local/bin")`:

``` bash
cardiocurver hrv data/recordings/ --workers 4 --out hrv.csv
cardiocurver ecg holter.edf --out beats.csv
```

Every plot is a [ggplot](https://ggplot2.tidyverse.org), so
`+ theme_classic()`, `+ labs()` and `ggsave()` work as usual; see
[figures for
publication](https://matcasti.github.io/CardioCurveR/articles/publication-plots.md).

## Models

- **Dual-logistic**
  ([paper](https://doi.org/10.1038/s41598-025-93654-6)): rest, drop and
  recovery of the RR intervals in seven interpretable parameters, with
  sandwich and block-bootstrap uncertainty.
- **BAND** ([paper](https://doi.org/10.3390/technologies14090528)): the
  mean and variability of the RR intervals during exercise, and how the
  LF and HF shares follow them.
- **SPARK** ([preprint](https://doi.org/10.64898/2026.11.06.764976),
  [web app](https://matcasti.github.io/SPARK-app/)): an
  integrate-and-fire pacemaker driven by a fast *vagal-like* and a slow
  *sympathetic-like* state.
- **STATE** ([preprint](https://doi.org/10.64898/2026.11.02.763675)):
  how far a recording leaves rest, whether it comes back and how long
  that takes.
- **Classic models**
  ([article](https://matcasti.github.io/CardioCurveR/articles/classic-models.md)):
  heart rate recovery, autoregressive spectra, the IPFM pacemaker and
  the inverse Gaussian point process.

## Citation

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
<https://doi.org/10.1038/s41598-025-93654-6>

Run `citation("CardioCurveR")` for the BibTeX entries.
