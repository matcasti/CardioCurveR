# Write the methods section for your analysis

Drafts the paragraph of a methods section that describes how the RR data
were processed and modelled, with the settings read from your own
objects, and the reference list with DOIs. Pass what you used: cleaned
recordings, quality checks, spectra and fitted models; name analyses
that leave no object (such as HRV indices) in `analyses`. Read the draft
before you use it: it states what the objects record, not why you chose
it.

## Usage

``` r
methods_text(
  ...,
  analyses = character(),
  software = TRUE,
  format = c("text", "markdown")
)
```

## Arguments

- ...:

  Objects from the package: a recording cleaned by
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md),
  a
  [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md)
  result, a spectrum from
  [`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md)
  or
  [`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md),
  and fits from
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
  [`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md),
  [`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md),
  [`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md),
  [`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md),
  [`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md)
  or
  [`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md),
  changes of regime from
  [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md),
  R peaks from
  [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
  (or RR intervals from
  [`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md)),
  and the group analyses of
  [`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md),
  [`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
  and
  [`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md).
  A list of such objects is accepted too.

- analyses:

  Analyses that leave no object to read, any of `"time"`, `"frequency"`
  and `"nonlinear"` (HRV indices from
  [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
  and its helpers), `"comparison"`
  ([`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md))
  and `"cohort"`
  ([`plot_cohort()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)).

- software:

  Start with the R and CardioCurveR versions (default `TRUE`).

- format:

  `"text"` (default) or `"markdown"` (italics and DOI links).

## Value

An object of class `cardio_methods`: a list with `text` (the paragraph)
and `references` (one entry per reference, in order of first citation).
Printing it shows both;
[`as.character()`](https://rdrr.io/r/base/character.html) returns them
as one string (with `format = "markdown"`, accented letters become HTML
entities so they render in any locale).

## See also

[`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md)
for the parameter table,
[`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
for a full report of one recording.

## Examples

``` r
rr <- clean_rri(simulate_rri(seed = 1))
fit <- estimate_RRi_curve(rr)
methods_text(rr, quality_rri(rr), fit, analyses = c("time", "frequency"))
#> Analyses were performed in R version 4.6.2 (R Core Team, 2026) with the
#> CardioCurveR package version 2.0.0 (Castillo-Aguilar et al., 2025). Artifacts
#> and ectopic beats were detected with an absolute range of plausible intervals
#> (Task Force, 1996), the relative change from the last accepted beat and a
#> Hampel filter on a running median (Hampel, 1974); the 26 flagged beats (1.5%
#> of 1730) were replaced by cubic-spline interpolation. Recordings were
#> accepted for analysis when they lasted at least 300 s (Task Force, 1996), had
#> no more than 5.0% of beats flagged as artifacts and no gap longer than 3 s
#> between beats. RR-interval kinetics across rest, exercise and recovery were
#> described with the dual-logistic model (Castillo-Aguilar et al., 2025),
#> fitted by a robust Huber loss (Huber, 1964) with multi-start bounded
#> optimisation. Time-domain indices (SDNN, RMSSD, pNN50 and the HRV triangular
#> index) followed published standards (Task Force, 1996). Frequency-domain
#> indices were the power in the very-low (VLF), low (LF) and high frequency
#> (HF) bands and the LF/HF ratio (Task Force, 1996).
#> 
#> References
#> R Core Team (2026). R: A language and environment for statistical computing.
#>     R Foundation for Statistical Computing, Vienna, Austria.
#>     https://www.R-project.org/
#> Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
#>     (2025). Enhancing cardiovascular monitoring: a non-linear model for
#>     characterizing RR interval fluctuations in exercise and recovery.
#>     Scientific Reports, 15, 8628. https://doi.org/10.1038/s41598-025-93654-6
#> Task Force of the European Society of Cardiology and the North American
#>     Society of Pacing and Electrophysiology (1996). Heart rate variability:
#>     standards of measurement, physiological interpretation and clinical use.
#>     Circulation, 93(5), 1043-1065. https://doi.org/10.1161/01.CIR.93.5.1043
#> Piskorski, J., & Guzik, P. (2005). Filtering Poincaré plots. Computational
#>     Methods in Science and Technology, 11(1), 39-48.
#>     https://doi.org/10.12921/cmst.2005.11.01.39-48
#> Hampel, F. R. (1974). The influence curve and its role in robust estimation.
#>     Journal of the American Statistical Association, 69(346), 383-393.
#>     https://doi.org/10.1080/01621459.1974.10482962
#> Huber, P. J. (1964). Robust estimation of a location parameter. The Annals of
#>     Mathematical Statistics, 35(1), 73-101.
#>     https://doi.org/10.1214/aoms/1177703732

# for an R Markdown or Quarto document
m <- methods_text(fit, format = "markdown")
cat(as.character(m))
#> Analyses were performed in R version 4.6.2 (R Core Team, 2026) with the CardioCurveR package version 2.0.0 (Castillo-Aguilar et al., 2025). RR-interval kinetics across rest, exercise and recovery were described with the dual-logistic model (Castillo-Aguilar et al., 2025), fitted by a robust Huber loss (Huber, 1964) with multi-start bounded optimisation.
#> 
#> **References**
#> 
#> R Core Team (2026). R: A language and environment for statistical computing. *R Foundation for Statistical Computing*, Vienna, Austria. https://www.R-project.org/
#> 
#> Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & N&#250;&#241;ez-Espinosa, C. (2025). Enhancing cardiovascular monitoring: a non-linear model for characterizing RR interval fluctuations in exercise and recovery. *Scientific Reports*, 15, 8628. [https://doi.org/10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)
#> 
#> Huber, P. J. (1964). Robust estimation of a location parameter. *The Annals of Mathematical Statistics*, 35(1), 73-101. [https://doi.org/10.1214/aoms/1177703732](https://doi.org/10.1214/aoms/1177703732)
```
