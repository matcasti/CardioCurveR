# CardioCurveR: Nonlinear Modeling and Preprocessing of R-R Interval Dynamics

CardioCurveR takes beat-to-beat RR intervals from the raw file to the
final results.

## Details

- **Import**:
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  reads text, CSV, Polar `.hrm`, Excel, R-peak and heart-rate exports in
  any unit, Garmin `.fit` files and ECGs in EDF or BDF;
  [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  converts data already in R.

- **ECG**:
  [`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md)
  reads a raw ECG,
  [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
  finds its R peaks (Pan-Tompkins),
  [`plot_ecg()`](https://matcasti.github.io/CardioCurveR/reference/plot_ecg.md)
  shows them and
  [`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md)
  turns them into RR intervals.

- **Check**:
  [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md)
  tests duration, artifacts and gaps.

- **Prepare**:
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
  detects and corrects artifacts;
  [`filter_signal()`](https://matcasti.github.io/CardioCurveR/reference/filter_signal.md),
  [`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md),
  [`resample_rri()`](https://matcasti.github.io/CardioCurveR/reference/resample_rri.md),
  [`window_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
  and
  [`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
  filter, detrend, resample and split recordings.

- **Describe**:
  [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
  gives time, frequency and nonlinear HRV indices;
  [`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md),
  [`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md)
  and
  [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
  follow them over frequency and time.

- **Model**: the dual-logistic model of exercise and recovery
  ([`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
  Castillo-Aguilar et al., 2025), BAND
  ([`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)),
  SPARK
  ([`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md))
  and STATE
  ([`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md));
  and classic models: heart rate recovery
  ([`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md)),
  autoregressive spectra
  ([`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md)),
  the IPFM pacemaker
  ([`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md))
  and the point-process model
  ([`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md)).

- **Compare groups**:
  [`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
  fits every recording,
  [`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
  tests group, session and covariate effects on each parameter with
  linear or mixed models, and
  [`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
  fits one nonlinear mixed model for the whole study.

- **Report**:
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md),
  [`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md)
  and
  [`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md)
  give parameter tables for papers and model comparison;
  [`plot_cohort()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
  draws group mean curves;
  [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
  drafts the methods paragraph with references;
  [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
  writes an HTML report of a recording.

[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
runs any of these over a folder or a list of recordings,
[`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md)
does the same from a terminal,
[`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md)
opens the main steps in a point-and-click app, and every plot is a
`ggplot` styled with
[`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md).

The dual-logistic model is \$\$ RRi(t) = \alpha + \frac{\beta}{1 +
e^{\lambda (t-\tau)}} + \frac{-c \cdot \beta}{1 + e^{\phi
(t-\tau-\delta)}} \$\$ where \\\alpha\\ is the baseline RR interval,
\\\beta\\ the amplitude of the drop, \\\lambda\\ and \\\tau\\ its rate
and timing, and \\c\\, \\\phi\\ and \\\delta\\ the proportion, rate and
delay of the recovery.

## References

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
[doi:10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)

Castillo-Aguilar, M., Medina-Ortiz, D., Méndez Muñoz, R., Mabe-Castro,
D., Beelders, N., Uribe-Ojeda, A., Navarrete, M. A., & Núñez-Espinosa,
C. (2026). BAND: a probabilistic framework for modeling non-stationary
heart rate variability in rest-stress-rest dynamics. *Technologies*,
14(9), 528.
[doi:10.3390/technologies14090528](https://doi.org/10.3390/technologies14090528)

Castillo-Aguilar, M., Beelders, N., & Núñez-Espinosa, C. (2026). SPARK:
physiology-informed inference of latent cardiac autonomic dynamics from
RR intervals. *bioRxiv* (preprint).
[doi:10.64898/2026.11.06.764976](https://doi.org/10.64898/2026.11.06.764976)

Castillo-Aguilar, M., Mabe-Castro, D., & Núñez-Espinosa, C. (2026). A
systems theory of cardiac-autonomic trajectories and equilibria.
*bioRxiv* (preprint).
[doi:10.64898/2026.11.02.763675](https://doi.org/10.64898/2026.11.02.763675)
