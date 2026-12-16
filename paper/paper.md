---
title: 'CardioCurveR: An R package for the analysis and modelling of RR interval dynamics, from the raw file to the group comparison'
tags:
  - R
  - heart rate variability
  - RR intervals
  - exercise physiology
  - autonomic nervous system
  - nonlinear models
authors:
  - name: Matías Castillo-Aguilar
    orcid: 0000-0001-7291-247X
    corresponding: true
    affiliation: 1
affiliations:
  - name: Universidad de Magallanes, Punta Arenas, Chile
    index: 1
date: 16 December 2026
bibliography: paper.bib
---

# Summary

The time between two heartbeats, the RR interval, changes from one beat to the next. It shortens when we stand up, exercise or feel stressed, and lengthens again when we rest. How fast and how far it changes, and how it varies around its mean, tells researchers how the autonomic nervous system controls the heart. These intervals are now recorded with chest straps, watches and electrocardiograms in laboratories, clinics and the field.

`CardioCurveR` is an R [@rcore2024] package that takes these recordings from the raw file to the results of a study (Figure 1). It reads the exports of common devices or detects the beats in a raw electrocardiogram, finds and corrects artifacts, computes the standard heart rate variability (HRV) indices, and fits models of how the RR intervals leave rest and return to it. Each recording becomes a set of interpretable parameters that can be compared between groups of participants, reported in tables, figures and a methods paragraph, and reproduced from a script, a command line or an interactive app.

![The analysis steps of `CardioCurveR`. Every step works on one recording or on a whole folder of recordings.](figures/pipeline.png){width="100%"}

# Statement of need

Most HRV methods assume a stationary signal: a recording at rest whose mean and variance do not change [@taskforce1996]. Many studies, however, record precisely what is not stationary: an exercise test, a tilt, a mental stress task, and the recovery that follows. In these protocols the questions are about the change itself: how deep the drop of the RR intervals is, when it happens, how fast and how completely they come back. Answering them usually means splitting the work between the software of the device, a standalone program for HRV indices and scripts written for each study, with manual steps in between that are hard to report and to repeat.

`CardioCurveR` was written for researchers and students in exercise physiology, cardiology and psychophysiology who need the whole chain in one place. It implements the dual-logistic model of the drop and recovery of RR intervals during exercise [@castillo2025dual], which describes a rest-exercise-recovery recording (Figure 2) with seven parameters: the baseline; the size, timing and rate of the drop; and the fraction, delay and rate of the recovery, and three later models from the same research line: BAND, for the changes in the mean, variability and spectral composition of RR intervals [@castillo2026band]; SPARK, an integrate-and-fire pacemaker driven by fast vagal-like and slow sympathetic-like states [@castillo2026spark]; and STATE, for how far a recording departs from rest and whether and when it returns [@castillo2026state]. Classic models sit next to them so that they can be compared on the same data: heart rate recovery indices and time constants [@imai1994; @cole1999], the integral pulse frequency modulation pacemaker [@mateo2000] and the inverse Gaussian point-process model of heartbeats [@barbieri2005]. Models are ranked by information criteria [@burnham2004].

The package covers the steps before and after the models as well. It detects R peaks in raw electrocardiograms with the Pan-Tompkins algorithm [@pan1985], computes time-domain, frequency-domain (Welch, Lomb-Scargle and wavelet) and nonlinear indices, finds changes of regime without protocol times [@killick2012], and compares groups with linear, linear mixed or nonlinear mixed models [@lindstrom1990; @pinheiro2000]. For colleagues who do not program, the same analysis runs in a 'shiny' app; for large studies, it runs in batch from R or from a terminal.

``` r
library(CardioCurveR)
x   <- clean_rri(read_rri("participant_01.txt"))  # import, detect and correct artifacts
fit <- estimate_RRi_curve(x)                       # dual-logistic model
methods_text(fit)                                  # methods paragraph with references
cohort <- fit_cohort("recordings/", design = participants)
compare_groups(cohort, ~ group + age)              # every parameter, by group
```

![A simulated rest-exercise-recovery recording (grey) and its dual-logistic fit (blue).](figures/dual-logistic-fit.png){width="90%"}

# State of the field

Several open tools compute HRV. `RHRV` [@rodriguez2011; @martinez2017] is the main R package: it reads beat files, interpolates the heart rate series and computes time, frequency and nonlinear indices, with episodes to mark parts of a recording. `NeuroKit2` [@makowski2021] covers many physiological signals in Python, HRV among them; `HeartPy` [@vangent2019] focuses on peak detection in noisy photoplethysmography; `systole` [@legrand2022] offers interactive artifact correction in Python; and the PhysioNet Cardiovascular Signal Toolbox [@vest2018] provides benchmarked HRV analysis in MATLAB. Kubios HRV [@tarvainen2014] is the standalone program most used in applied research.

These tools describe a recording, or windows of it, with summary indices. None of them fits parametric models of the response to a challenge and its recovery, propagates the uncertainty of those parameters, or carries them to a group comparison. We considered contributing the models to `RHRV`, the closest project. Its data structure is built around interpolated heart rate series and episodes for stationary analysis, while the models in `CardioCurveR` work on the unevenly spaced beats, need covariance matrices and resampling, and return parameters that must flow into mixed models and tables. Adding them would have meant a second architecture inside an existing package. `CardioCurveR` instead offers standard HRV indices for completeness and builds its contribution, the dynamic models and the path from them to a study's results, on its own design.

# Software design

**One recording, one object.** Every import ends in the same object, a `data.table` of beat times and RR intervals, with optional columns such as artifact flags and phases. Units (milliseconds, seconds, beats per minute, beat times) are detected at import. Preparation functions take and return this object and analysis functions accept it, so steps can be chained, applied to a whole folder with `rri_batch()`, or run from the command line, with the same results.

**One interface for many models.** The models come from different traditions (least squares, state-space filtering, point processes, change-point detection). Each keeps its own estimator, but all share `print()`, `summary()`, `plot()`, `logLik()` and `tidy_fit()`, which returns parameters, standard errors and intervals in one format. This choice costs some model-specific detail in the common output, kept in the fitted object, but it lets `fit_table()`, `compare_fits()` and `compare_groups()` work across models, and `fit_cohort()` accepts any model, including one written by the user.

**Honest uncertainty.** Consecutive RR intervals are autocorrelated, so standard errors from nonlinear least squares are too small. The dual-logistic fit uses a robust (Huber) loss with several starting points, because its two logistic phases overlap and the loss has local minima. It reports sandwich standard errors, says that they ignore autocorrelation, and offers a moving-block bootstrap that keeps it. Fits are checked for missing rest or recovery and for parameters at their bounds, and the warnings are kept with the fit.

**Speed where it matters.** Long recordings and whole studies are handled with `data.table`. The SPARK Kalman filter and the change-point search are written in C++ through `Rcpp` [@eddelbuettel2011].

**Reproducible reporting.** `methods_text()` drafts the methods paragraph from the analysis objects, with references and DOIs; `cardio_report()` writes a self-contained HTML report with a checksum of the data, quality checks, plots, tables and package versions. Every figure is a `ggplot2` object [@wickham2016] that users can restyle.

**Teaching and testing with known truth.** `simulate_rri()` generates recordings with SPARK, and `simulate_protocol()`, `add_artifacts()` and `simulate_study()` create recordings, artifacts and whole studies whose true values are known. These serve as exercises for students and as test cases: the test suite (293 tests in 36 files) recovers known parameters and checks the conventions of the package, such as examples and return values in every help page.

# Research impact statement

`CardioCurveR` is the reference implementation of the dual-logistic model [@castillo2025dual], published in *Scientific Reports*, and of the BAND model [@castillo2026band], published in *Technologies*; the SPARK and STATE models are described in preprints [@castillo2026spark; @castillo2026state] and implemented only in this package. The package has been on CRAN since version 1.0.0, released in April 2025; version 2.0.0 was accepted in December 2026. It has continuous integration on Linux, macOS and Windows and test coverage reported by Codecov. Its website has 23 articles, from data preparation to group comparisons, a command-line guide and a teaching module with exercises and solutions. Researchers at the Universidad de Magallanes have used it to estimate the dual-logistic parameters of each participant in studies that relate cardiac autonomic dynamics to other physiological measures, and its simulators and exercises are written for teaching HRV analysis.

# AI usage disclosure

Generative AI (Claude, Anthropic) was used to assist with the writing of this paper, in drafting the text and improving its wording. The author reviewed and edited the text, checked every statement, figure and reference against the software and its documentation, and takes full responsibility for the content.

# Acknowledgements

This work was supported by the Agencia Nacional de Investigación y Desarrollo (ANID, Chile) through FONDECYT Regular grant 1250474.

# References
