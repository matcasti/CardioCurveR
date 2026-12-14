# Reports and reproducibility

The last steps of a study are the ones that end up in the paper:
deciding which recordings are usable, showing how groups behave,
describing the methods and keeping a record of what was done to each
file. CardioCurveR has one function for each.

| Step | Function | Command line |
|----|----|----|
| Decide which recordings are usable | [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md) | `cardiocurver quality` |
| Show each group’s mean curve | [`plot_cohort()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md), [`cohort_summary()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md) |  |
| Compare parameters between groups | [`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md), [`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md) ([article](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.md)) |  |
| Draft the methods paragraph with references | [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md) |  |
| Keep a full report of each recording | [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md) | `cardiocurver report` |

## Quality checks

[`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md)
checks the three things that most often make a recording unusable: it is
too short, it has too many artifacts, or it has gaps where beats were
lost. The limits are yours; the defaults follow the 5-minute short-term
standard of the Task Force (1996), at most 5% artifacts and no gap
longer than 3 s.

``` r

rr <- simulate_rri(seed = 1, artifacts = 0.03)
quality_rri(rr)
#> <rri_quality> passed all checks
#>   ok   duration       1199 s (at least 300 s)
#>   ok   artifacts      4.4% (at most 5.0%)
#>   ok   longest gap    1.62 s (at most 3.0 s)
#>        beats          1710 (0 missing), mean HR 90.1 bpm
quality_rri(rr[1:150, ])   # the first two minutes only
#> <rri_quality> check the failed items
#>   FAIL duration       120 s (at least 300 s)
#>   ok   artifacts      3.3% (at most 5.0%)
#>   ok   longest gap    1.61 s (at most 3.0 s)
#>        beats          150 (0 missing), mean HR 75.4 bpm
```

On a whole study, run it through
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
and keep the rows where `ok` is `TRUE`:

``` r

recs <- list(P01 = simulate_rri(seed = 1), P02 = simulate_rri(seed = 2)[1:200, ],
             P03 = simulate_rri(seed = 3, artifacts = 0.08))
screen <- rri_batch(recs, fun = quality_rri, clean = FALSE, progress = FALSE)
screen[, c("id", "duration_s", "artifact_pct", "longest_gap_s", "ok")]
#>    id duration_s artifact_pct longest_gap_s    ok
#> 1 P01  1199.4635     1.563405      1.747084  TRUE
#> 2 P02   160.4458     2.500000      1.533091 FALSE
#> 3 P03  1199.3242    10.614192      1.715853 FALSE
```

## Group curves

[`plot_cohort()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
puts every recording on a common time grid, averages them per group and
draws each participant as a thin line under the group mean and its 95%
confidence interval. Here, eight simulated participants: the trained
group recovers faster after exercise.

``` r

set.seed(1)
grp <- rep(c("Control", "Training"), each = 4)
cohort <- lapply(grp, function(g) {
  p <- c(alpha = rnorm(1, 820, 30), beta = rnorm(1, -330, 25), c = 0.85, lambda = -3,
         phi = if (g == "Training") -3 else -1.2, tau = 6, delta = 3)
  simulate_rri(duration = 15, params = p, artifacts = 0)
})
names(cohort) <- paste0("P", 1:8)

plot_cohort(cohort, group = grp)
```

![](reports_files/figure-html/unnamed-chunk-4-1.svg)

It accepts fitted models too, which gives smooth group curves, and heart
rate instead of RR intervals:

``` r

fits <- lapply(cohort, function(r) estimate_RRi_curve(clean_rri(r)))
plot_cohort(fits, group = grp, y = "hr")
```

![](reports_files/figure-html/unnamed-chunk-5-1.svg)

[`cohort_summary()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
returns the same numbers as tables, one row per participant and time
(`curves`) and one per group and time (`summary`), for your own figures
or statistics:

``` r

s <- cohort_summary(cohort, group = grp, step = 1)
head(s$summary)
#>     group time n     mean       sd    lower    upper
#> 1 Control    0 4 816.9591 10.08558 800.9107 833.0075
#> 2 Control    1 4 813.6343 15.24155 789.3816 837.8870
#> 3 Control    2 4 814.5032 12.10270 795.2451 833.7613
#> 4 Control    3 4 814.4357 11.21460 796.5908 832.2806
#> 5 Control    4 4 816.8739 13.00572 796.1789 837.5689
#> 6 Control    5 4 796.6010 10.40844 780.0389 813.1632
```

A long data frame with one row per beat and an id column works as well:
`plot_cohort(beats, id = "participant", group = "arm")`.

## The methods paragraph

[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
drafts the paragraph that describes what you did, reading the settings
from your own objects: the cleaning rules and how many beats they
changed, the quality limits, the spectral method and the models with
their fitting choices. Analyses that leave no object behind, such as the
HRV indices, are named in `analyses`. Each reference comes with its DOI.

``` r

clean <- clean_rri(rr)
fit <- estimate_RRi_curve(clean)
methods_text(clean, quality_rri(clean), psd_rri(clean), fit,
             analyses = c("time", "frequency", "nonlinear"))
#> Analyses were performed in R version 4.6.2 (R Core Team, 2026) with the
#> CardioCurveR package version 2.0.0 (Castillo-Aguilar et al., 2025). Artifacts
#> and ectopic beats were detected with an absolute range of plausible intervals
#> (Task Force, 1996), the relative change from the last accepted beat and a
#> Hampel filter on a running median (Hampel, 1974); the 75 flagged beats (4.4%
#> of 1710) were replaced by cubic-spline interpolation. Recordings were
#> accepted for analysis when they lasted at least 300 s (Task Force, 1996), had
#> no more than 5.0% of beats flagged as artifacts and no gap longer than 3 s
#> between beats. Power spectral density was estimated with Welch's method on
#> the evenly resampled tachogram (Welch, 1967) and integrated over the standard
#> frequency bands (Task Force, 1996). RR-interval kinetics across rest,
#> exercise and recovery were described with the dual-logistic model
#> (Castillo-Aguilar et al., 2025), fitted by a robust Huber loss (Huber, 1964)
#> with multi-start bounded optimisation. Time-domain indices (SDNN, RMSSD,
#> pNN50 and the HRV triangular index) followed published standards (Task Force,
#> 1996). Frequency-domain indices were the power in the very-low (VLF), low
#> (LF) and high frequency (HF) bands and the LF/HF ratio (Task Force, 1996).
#> Nonlinear indices were the Poincaré plot descriptors SD1 and SD2 (Brennan et
#> al., 2001), sample entropy (Richman & Moorman, 2000) and the short- and
#> long-term detrended fluctuation exponents (Peng et al., 1995).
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
#> Welch, P. (1967). The use of fast Fourier transform for the estimation of
#>     power spectra. IEEE Transactions on Audio and Electroacoustics, 15(2),
#>     70-73. https://doi.org/10.1109/TAU.1967.1161901
#> Huber, P. J. (1964). Robust estimation of a location parameter. The Annals of
#>     Mathematical Statistics, 35(1), 73-101.
#>     https://doi.org/10.1214/aoms/1177703732
#> Brennan, M., Palaniswami, M., & Kamen, P. (2001). Do existing measures of
#>     Poincaré plot geometry reflect nonlinear features of heart rate
#>     variability?. IEEE Transactions on Biomedical Engineering, 48(11),
#>     1342-1347. https://doi.org/10.1109/10.959330
#> Richman, J. S., & Moorman, J. R. (2000). Physiological time-series analysis
#>     using approximate entropy and sample entropy. American Journal of
#>     Physiology-Heart and Circulatory Physiology, 278(6), H2039-H2049.
#>     https://doi.org/10.1152/ajpheart.2000.278.6.H2039
#> Peng, C. K., Havlin, S., Stanley, H. E., & Goldberger, A. L. (1995).
#>     Quantification of scaling exponents and crossover phenomena in
#>     nonstationary heartbeat time series. Chaos, 5(1), 82-87.
#>     https://doi.org/10.1063/1.166141
```

For an R Markdown or Quarto manuscript, ask for Markdown and print it in
a chunk with `results = "asis"`:

``` r

cat(as.character(methods_text(fit, format = "markdown")))
```

It is a draft: it states what the objects record, not why you chose it,
so read it before it goes into a manuscript.

## An HTML report per recording

[`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
writes one self-contained HTML file per recording, which opens in any
browser and can be shared or archived with the data. It contains:

- **Data:** the source file, its MD5 checksum (to show the report
  belongs to that exact file), the number of beats and the cleaning
  used.
- **Quality:** the checks of
  [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md)
  with pass or fail.
- **Tachogram:** the series with corrected beats marked.
- **Heart rate variability:** time, frequency and nonlinear indices with
  their units, the power spectrum and the Poincaré plot.
- **Model** (optional): the dual-logistic or heart rate recovery fit,
  its diagnostic plots and the parameter table.
- **Methods:** the paragraph and references from
  [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md).
- **Reproducibility:** the R and package versions and the call that
  writes the report again.

``` r

cardio_report("data/P01.csv", file = "reports/P01.html",
              model = "dual-logistic", title = "Participant 01")
```

From a terminal, one report per file of a folder:

``` bash
cardiocurver report data/ --model dual-logistic --out reports/
```

A section that cannot be computed, for instance the spectrum of a very
short recording, says why instead of stopping the report. Reports need
pandoc, which comes with RStudio.

## References

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
[doi:10.1161/01.CIR.93.5.1043](https://doi.org/10.1161/01.CIR.93.5.1043)
