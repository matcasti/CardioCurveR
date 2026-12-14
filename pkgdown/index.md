<div class="cc-hero">
<img src="logo.png" class="cc-hero-logo" alt="CardioCurveR logo">
<div>
<p class="cc-hero-title">From the raw beat to the published result</p>
<p class="cc-hero-lead">CardioCurveR reads RR intervals from most devices or finds the beats in a
raw ECG, cleans them, computes standard heart rate variability, fits models of
how the heart rate leaves and returns to rest, and compares them between
groups. One package, from R, the terminal or a point-and-click app.</p>
<p class="cc-hero-buttons">
<a class="btn btn-primary btn-lg" href="articles/CardioCurveR.html">Get started</a>
<a class="btn btn-outline-primary btn-lg" href="articles/visual-tour.html">Visual tour</a>
<a class="btn btn-outline-secondary btn-lg" href="articles/function-guide.html">Which function do I need?</a>
<a class="btn btn-outline-secondary btn-lg" href="articles/faq.html">FAQ</a>
</p>
</div>
</div>

<div class="cc-badges">

[![CRAN status](https://www.r-pkg.org/badges/version/CardioCurveR)](https://CRAN.R-project.org/package=CardioCurveR)
[![R-CMD-check](https://github.com/matcasti/CardioCurveR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/matcasti/CardioCurveR/actions/workflows/R-CMD-check.yaml)
[![Codecov test coverage](https://codecov.io/gh/matcasti/CardioCurveR/graph/badge.svg)](https://app.codecov.io/gh/matcasti/CardioCurveR)

</div>

## What it does

<div class="cc-cards">
<a class="cc-card" href="articles/data-preparation.html">
<span class="cc-card-step">Import and clean</span>
<span class="cc-card-text">Text, CSV, Excel, Polar, Garmin <code>.fit</code>, R peaks or heart rate, in any unit. Artifacts found and corrected, filters, detrending, phases.</span>
</a>
<a class="cc-card" href="articles/ecg.html">
<span class="cc-card-step">Start from the ECG</span>
<span class="cc-card-text">R peaks of a raw ECG in EDF, BDF or text with the Pan-Tompkins detector, checked by eye and against a reference.</span>
</a>
<a class="cc-card" href="articles/hrv-analysis.html">
<span class="cc-card-step">Describe</span>
<span class="cc-card-text">Time, frequency (Welch, Lomb-Scargle, autoregressive, wavelet) and nonlinear HRV, whole or in moving windows.</span>
</a>
<a class="cc-card" href="articles/dual-logistic.html">
<span class="cc-card-step">Model</span>
<span class="cc-card-text">Dual-logistic, BAND, SPARK and STATE, plus heart rate recovery, IPFM and the point-process model.</span>
</a>
<a class="cc-card" href="articles/group-comparisons.html">
<span class="cc-card-step">Compare groups</span>
<span class="cc-card-text">Every participant fitted, parameters compared with linear or mixed models, or one nonlinear mixed model for the study.</span>
</a>
<a class="cc-card" href="articles/reports.html">
<span class="cc-card-step">Report</span>
<span class="cc-card-text">Quality checks, tables for papers, a methods paragraph with references and an HTML report per recording.</span>
</a>
<a class="cc-card" href="articles/batch-processing.html">
<span class="cc-card-step">Scale up</span>
<span class="cc-card-text">Whole folders in mixed formats, in parallel, from R or with the <code>cardiocurver</code> command line.</span>
</a>
<a class="cc-card" href="articles/interactive-app.html">
<span class="cc-card-step">Point and click</span>
<span class="cc-card-text"><code>cardio_app()</code> loads, cleans, explores and reports a recording without a line of code.</span>
</a>
</div>

## Gallery

<div class="cc-gallery">
<figure><a href="articles/data-preparation.html"><img src="gallery/clean.svg" alt="Tachogram with corrected artifacts"></a><figcaption>Artifacts found and corrected</figcaption></figure>
<figure><a href="articles/dual-logistic.html"><img src="gallery/dual-logistic.svg" alt="Dual-logistic fit of an exercise test"></a><figcaption>Dual-logistic model of exercise and recovery</figcaption></figure>
<figure><a href="articles/ecg.html"><img src="gallery/ecg.svg" alt="ECG with detected R peaks"></a><figcaption>R peaks detected in a raw ECG</figcaption></figure>
<figure><a href="articles/hrv-analysis.html"><img src="gallery/spectrum.svg" alt="Power spectrum with VLF, LF and HF bands"></a><figcaption>Power spectrum at rest</figcaption></figure>
<figure><a href="articles/group-comparisons.html"><img src="gallery/groups.svg" alt="Mean curves of two groups"></a><figcaption>Mean curve of each group</figcaption></figure>
<figure><a href="articles/group-comparisons.html"><img src="gallery/forest.svg" alt="Forest plot of group differences"></a><figcaption>Group differences in model parameters</figcaption></figure>
</div>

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

Every plot is a [ggplot](https://ggplot2.tidyverse.org), so `+ theme_classic()`,
`+ labs()` and `ggsave()` work as usual; see
[figures for publication](articles/publication-plots.html).

## Models

* **Dual-logistic** ([paper](https://doi.org/10.1038/s41598-025-93654-6)): rest,
  drop and recovery of the RR intervals in seven interpretable parameters, with
  sandwich and block-bootstrap uncertainty.
* **BAND** ([paper](https://doi.org/10.3390/technologies14090528)): the mean and
  variability of the RR intervals during exercise, and how the LF and HF shares
  follow them.
* **SPARK** ([preprint](https://doi.org/10.64898/2026.11.06.764976),
  [web app](https://matcasti.github.io/SPARK-app/)): an integrate-and-fire
  pacemaker driven by a fast *vagal-like* and a slow *sympathetic-like* state.
* **STATE** ([preprint](https://doi.org/10.64898/2026.11.02.763675)): how far a
  recording leaves rest, whether it comes back and how long that takes.
* **Classic models** ([article](articles/classic-models.html)): heart rate
  recovery, autoregressive spectra, the IPFM pacemaker and the inverse Gaussian
  point process.

## Citation

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628. <https://doi.org/10.1038/s41598-025-93654-6>

Run `citation("CardioCurveR")` for the BibTeX entries.
