# Changelog

## CardioCurveR 2.0.0

CRAN release: 2026-12-14

### New features

- Teaching with simulated data:
  [`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md)
  makes recordings of classic experiments in phases (rest, active
  standing, paced breathing, exercise, an incremental test, mental
  stress;
  [`rri_protocols()`](https://matcasti.github.io/CardioCurveR/reference/rri_protocols.md),
  or a protocol of your own), with the truth attached.
  [`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md)
  plants ectopic, missed and extra beats, marked in `true_artifact`, and
  [`artifact_agreement()`](https://matcasti.github.io/CardioCurveR/reference/artifact_agreement.md)
  scores a detection against them.
  [`simulate_study()`](https://matcasti.github.io/CardioCurveR/reference/simulate_study.md)
  makes a whole trial with between-participant variation and group
  effects you set, ready for
  [`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
  and
  [`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md).
  Plots of recordings shade their phases,
  [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
  describes simulated data, the command line gains `simulate --protocol`
  and `--artifacts`, the app lists the teaching protocols, and the
  article “Teaching with simulated data” has exercises with solutions.

- Every result can be seen and reported: HRV tables
  ([`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md),
  [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md))
  and quality checks gain
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods;
  wavelet spectra, cohort fits and summaries, SPARK diagnostics, STATE
  simulations and simulated studies gain
  [`print()`](https://rdrr.io/r/base/print.html),
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
  or
  [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
  support where they lacked it;
  [`state_landscape()`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md)
  gains a plot. A new style guide for contributors, and tests that check
  it, hold every function to these rules: help pages with values,
  examples and related functions; every export tested and on the
  website; misspelled arguments caught by every method.

- New look: the website uses a steel-blue theme that reads well in light
  and dark mode, and the default plot colours
  ([`cardio_colors()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md))
  follow it: the fitted curve is steel blue (`"#2E5C85"`) and its band a
  lighter tint.

- Changes of regime:
  [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)
  finds where the RR intervals change level or variability, without
  protocol times, with PELT (exact, about linear time), binary
  segmentation, or a Markov-switching AR(1) hidden Markov model whose
  states can recur (rest and recovery share a regime). The penalty is
  corrected for the autocorrelation of RR intervals, so slow drift is
  not taken for change (no false changes in 30 simulated series without
  one), and segments have a minimum length in seconds. It comes with
  [`print()`](https://rdrr.io/r/base/print.html),
  [`summary()`](https://rdrr.io/r/base/summary.html),
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) and
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
  methods, HRV per segment or regime (`hrv_metrics(by = "regime")`),
  `segment_rri(breaks = )`, a methods paragraph, a section in
  `cardio_report(regimes = )`, the command `cardiocurver regimes` (and
  `plot --what regimes`, `report --regimes`), a Regimes tab in the app
  and the article “Changes of regime”.

- Clearer results:
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
  checks each fit and warns when the recording lacks a rest or a
  recovery, or when a parameter ends at its bound (also in
  [`print()`](https://rdrr.io/r/base/print.html),
  [`summary()`](https://rdrr.io/r/base/summary.html) and
  `fit$diagnostics`).
  [`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md)
  takes its windows from a dual-logistic fit when `rest_end` and
  `challenge_end` are not given, and accepts a fitted model.
  [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  and
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  recognise beat times in minutes or milliseconds from the column name
  or their span. Misspelled arguments to
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html),
  [`summary()`](https://rdrr.io/r/base/summary.html),
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
  and
  [`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md)
  give a warning that names the closest argument.

- Realistic simulated data:
  [`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)
  now generates the beats with the SPARK model (`engine = "spark"`, the
  default): an integrate-and-fire pacemaker driven by a vagal-like drive
  (resting vagal brake, its withdrawal during exercise, respiratory
  sinus arrhythmia with a drifting breathing rate) and a
  sympathetic-like drive (the later rise in rate and a slower LF
  rhythm). The drives at each beat are returned as `x_p` and `x_s`, and
  `spark = list(...)` sets the vagal tone and time constants.
  `engine = "gaussian"` keeps the earlier generator. `sim_RRi` was
  regenerated this way (time still in minutes), and the new dataset
  `sim_cohort` holds a small SPARK study (10 participants, two groups,
  before and after training) used by the group examples and articles.

- Easier to use:
  [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
  gains `by`, so
  [`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
  plus `hrv_metrics(by = "segment")` gives one row per phase;
  [`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
  says how many beats fall outside `breaks`;
  [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
  rejects misspelled arguments and says when the window is too short;
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
  takes a bare vector of RR intervals; each command of the command line
  has its own help (`cardiocurver help hrv`); object classes have help
  pages
  ([`?RRi_fit`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
  [`?band_fit`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md),
  [`?hrv`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md));
  and the help pages have more worked examples. New article “Frequently
  asked questions”, linked from the navigation bar.

- [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  no longer reads integer comma-separated tables (such as `Time,RR (ms)`
  then `1,800`) as decimal commas.

- Groups:
  [`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
  fits the dual-logistic model, heart rate recovery, BAND or any model
  of your own to every recording of a study and joins the parameters to
  the design;
  [`plot_parameters()`](https://matcasti.github.io/CardioCurveR/reference/plot_parameters.md)
  shows them by group;
  [`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
  tests group, session and covariate effects on each parameter with
  linear models or, for repeated measures, linear mixed models (`nlme`),
  with Holm-adjusted p-values and a forest plot;
  [`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
  fits one nonlinear mixed dual-logistic model for the whole study. New
  article “Comparing groups”.

- ECG:
  [`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md)
  reads EDF, EDF+, BDF and text ECGs;
  [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
  finds R peaks with the Pan-Tompkins algorithm (adaptive thresholds,
  T-wave rejection, search back, peaks refined on the ECG);
  [`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md),
  [`plot_ecg()`](https://matcasti.github.io/CardioCurveR/reference/plot_ecg.md),
  [`rpeak_agreement()`](https://matcasti.github.io/CardioCurveR/reference/rpeak_agreement.md)
  and
  [`simulate_ecg()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ecg.md)
  complete it.
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  and the batch tools also read Garmin `.fit` files, EDF/BDF ECGs and
  Polar Sensor Logger exports. The command line gains `ecg` and
  `plot --what ecg`. New article “From ECG to RR intervals”.

- App:
  [`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md)
  opens a ‘shiny’ app to load, clean, explore and report a recording
  without code, with downloads of the cleaned series, HRV and parameter
  tables, the methods text and the HTML report. New article “Interactive
  app”.
  [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
  gains `clean_args`.

- [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
  describes R-peak detection, cohort fits, group comparisons and mixed
  models.

- The website has a new home page with a gallery.

- Quality, groups and reports:
  [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md)
  checks duration, artifacts and gaps against limits you set;
  [`plot_cohort()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
  and
  [`cohort_summary()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
  average recordings or fitted curves per group with confidence
  intervals;
  [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
  drafts the methods paragraph from your objects, with references and
  DOIs;
  [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
  writes a self-contained HTML report of a recording (data checksum,
  quality, plots, HRV tables, optional model, methods and versions). The
  command line gains `quality` and `report`. New articles “Reports and
  reproducibility” and “Which function do I need?”.

- Classic models of RR intervals: heart rate recovery
  ([`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md):
  HRR30, HRR60, HRR120, Imai’s T30 and a mono-exponential time constant,
  with the end of exercise found automatically), autoregressive spectra
  ([`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md),
  with spectral poles), the IPFM pacemaker
  ([`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md))
  and the inverse Gaussian point-process model of Barbieri et al. (2005)
  ([`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md),
  whole record or sliding windows, with a Kolmogorov-Smirnov
  goodness-of-fit plot). New article “Classic models”.

- [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
  returns the parameters of every model in one format,
  [`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md)
  builds tables for papers (“estimate \[95% CI\]”, wide, long or
  Markdown) and
  [`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md)
  ranks models by AIC with Akaike weights.
  [`logLik()`](https://rdrr.io/r/stats/logLik.html) methods for
  dual-logistic, BAND, heart rate recovery and point-process fits.

- Command line:
  [`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md)
  and the `cardiocurver` launcher
  ([`install_cli()`](https://matcasti.github.io/CardioCurveR/reference/install_cli.md))
  run `info`, `hrv`, `fit`, `clean`, `plot` and `simulate` on files or
  folders from a terminal or a pipeline, with exit statuses for scripts.
  New article “Command line”.

- Import:
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  reads plain RR exports, delimited tables, Polar `.hrm`, gzip and Excel
  files, R-peak times and beat-to-beat heart rate, detects the unit and
  the decimal mark, and returns an `rri` object.
  [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  converts vectors and data frames.

- Preparation:
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md),
  [`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md)
  and
  [`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md)
  (range, percent, quotient, MAD and LOESS rules; spline, linear, median
  or removal),
  [`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md),
  [`resample_rri()`](https://matcasti.github.io/CardioCurveR/reference/resample_rri.md),
  [`window_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
  and
  [`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md).

- HRV:
  [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
  with
  [`hrv_time()`](https://matcasti.github.io/CardioCurveR/reference/hrv_time.md),
  [`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md)
  and
  [`hrv_nonlinear()`](https://matcasti.github.io/CardioCurveR/reference/hrv_nonlinear.md),
  [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md),
  [`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md),
  Welch and Lomb-Scargle spectra
  ([`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md))
  and the Morlet wavelet transform
  ([`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md)).

- Dual-logistic model: Huber or L2 loss with analytic Jacobian,
  multistart, sandwich standard errors,
  [`predict()`](https://rdrr.io/r/stats/predict.html) with standard
  errors,
  [`dual_logistic_features()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic_features.md)
  and a moving-block bootstrap in
  [`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md).
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
  also accepts `rri` objects.

- BAND
  ([`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md),
  [`band_stan_data()`](https://matcasti.github.io/CardioCurveR/reference/band_stan_data.md)
  and a Stan model in `inst/stan`), SPARK
  ([`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md),
  [`spark_states()`](https://matcasti.github.io/CardioCurveR/reference/spark_states.md),
  [`spark_diagnostics()`](https://matcasti.github.io/CardioCurveR/reference/spark_diagnostics.md),
  [`simulate_spark()`](https://matcasti.github.io/CardioCurveR/reference/simulate_spark.md))
  and STATE
  ([`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md),
  [`state_params()`](https://matcasti.github.io/CardioCurveR/reference/state_params.md),
  [`state_landscape()`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md),
  [`state_exact()`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md),
  [`simulate_state()`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md)).

- [`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
  processes folders, file lists or lists of recordings in mixed formats,
  optionally in parallel, and keeps going when a file fails.

- [`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)
  generates recordings of rest, exercise and recovery with known
  parameters, LF and HF oscillations and artifacts.

- [`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md),
  [`cardio_colors()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md)
  and the options `CardioCurveR.theme` and `CardioCurveR.colors` set the
  look of every plot.

- Nine new articles on the package website, from a visual tour to
  figures for publication.

- [`plot.rri_psd()`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_psd.md)
  gains `max_freq`; by default the spectrum is shown up to just above
  the HF band, with readable ticks on a log scale.

- Multi-panel plots use balanced layouts (residuals beside their
  histogram, the SPARK state space beside its time panels) and bold
  panel tags.

- Every cited paper has its reference with a DOI in the help pages,
  articles, `citation("CardioCurveR")` and the website menu, including
  BAND, SPARK and STATE.

- Website figures keep the height set for each chunk (pkgdown’s default
  aspect ratio was flattening multi-panel plots), and every plot has a
  white background so it stays readable in dark mode.

- [`plot.rri()`](https://matcasti.github.io/CardioCurveR/reference/plot.rri.md)
  keeps the axis on the corrected signal and marks originals that fall
  outside it as triangles.
  [`plot.rri_cwt()`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_cwt.md)
  shows only the HRV bands, labels them and marks the cone of influence
  without grid lines.

- The “Get Started” article is rewritten for the 2.0.0 workflow, using a
  real recording.

### Changes

- Every [`plot()`](https://rdrr.io/r/graphics/plot.default.html) method
  returns a `ggplot` or `patchwork` object that is drawn when printed,
  so figures can be modified with `+` and `&` before drawing. Inside
  loops, use `print(plot(x))`. gridExtra is no longer needed.
- [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
  stops with a clear message when there are fewer than seven
  observations.

## CardioCurveR 1.0.0

CRAN release: 2025-04-07

- Initial CRAN submission.
