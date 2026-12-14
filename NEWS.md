# CardioCurveR 2.0.0

## New features

* Teaching with simulated data: `simulate_protocol()` makes recordings of
  classic experiments in phases (rest, active standing, paced breathing,
  exercise, an incremental test, mental stress; `rri_protocols()`, or a
  protocol of your own), with the truth attached. `add_artifacts()` plants
  ectopic, missed and extra beats, marked in `true_artifact`, and
  `artifact_agreement()` scores a detection against them. `simulate_study()`
  makes a whole trial with between-participant variation and group effects
  you set, ready for `fit_cohort()` and `compare_groups()`. Plots of
  recordings shade their phases, `methods_text()` describes simulated data,
  the command line gains `simulate --protocol` and `--artifacts`, the app
  lists the teaching protocols, and the article "Teaching with simulated
  data" has exercises with solutions.
* Every result can be seen and reported: HRV tables (`hrv_metrics()`,
  `hrv_windowed()`) and quality checks gain `plot()` methods; wavelet spectra,
  cohort fits and summaries, SPARK diagnostics, STATE simulations and
  simulated studies gain `print()`, `tidy_fit()` or `methods_text()` support
  where they lacked it; `state_landscape()` gains a plot. A new style guide for
  contributors, and tests that check it, hold every function to these rules:
  help pages with values, examples and related functions; every export tested
  and on the website; misspelled arguments caught by every method.

* New look: the website uses a steel-blue theme that reads well in light and
  dark mode, and the default plot colours (`cardio_colors()`) follow it: the
  fitted curve is steel blue (`"#2E5C85"`) and its band a lighter tint.

* Changes of regime: `detect_regimes()` finds where the RR intervals change
  level or variability, without protocol times, with PELT (exact, about
  linear time), binary segmentation, or a Markov-switching AR(1) hidden
  Markov model whose states can recur (rest and recovery share a regime).
  The penalty is corrected for the autocorrelation of RR intervals, so slow
  drift is not taken for change (no false changes in 30 simulated series
  without one), and segments have a minimum length in seconds. It comes with
  `print()`, `summary()`, `plot()` and `tidy_fit()` methods, HRV per segment
  or regime (`hrv_metrics(by = "regime")`), `segment_rri(breaks = )`, a
  methods paragraph, a section in `cardio_report(regimes = )`, the command
  `cardiocurver regimes` (and `plot --what regimes`, `report --regimes`), a
  Regimes tab in the app and the article "Changes of regime".
* Clearer results: `estimate_RRi_curve()` checks each fit and warns when the
  recording lacks a rest or a recovery, or when a parameter ends at its
  bound (also in `print()`, `summary()` and `fit$diagnostics`).
  `state_recovery()` takes its windows from a dual-logistic fit when
  `rest_end` and `challenge_end` are not given, and accepts a fitted model.
  `as_rri()` and `read_rri()` recognise beat times in minutes or
  milliseconds from the column name or their span. Misspelled arguments to
  `plot()`, `summary()`, `tidy_fit()` and `state_recovery()` give a warning
  that names the closest argument.
* Realistic simulated data: `simulate_rri()` now generates the beats with the
  SPARK model (`engine = "spark"`, the default): an integrate-and-fire
  pacemaker driven by a vagal-like drive (resting vagal brake, its withdrawal
  during exercise, respiratory sinus arrhythmia with a drifting breathing
  rate) and a sympathetic-like drive (the later rise in rate and a slower
  LF rhythm). The drives at each beat are returned as `x_p` and `x_s`, and
  `spark = list(...)` sets the vagal tone and time constants.
  `engine = "gaussian"` keeps the earlier generator. `sim_RRi` was
  regenerated this way (time still in minutes), and the new dataset
  `sim_cohort` holds a small SPARK study (10 participants, two groups, before
  and after training) used by the group examples and articles.
* Easier to use: `hrv_metrics()` gains `by`, so `segment_rri()` plus
  `hrv_metrics(by = "segment")` gives one row per phase; `segment_rri()`
  says how many beats fall outside `breaks`; `hrv_windowed()` rejects
  misspelled arguments and says when the window is too short;
  `estimate_RRi_curve()` takes a bare vector of RR intervals; each command
  of the command line has its own help (`cardiocurver help hrv`); object
  classes have help pages (`?RRi_fit`, `?band_fit`, `?hrv`); and the
  help pages have more worked examples. New article "Frequently asked
  questions", linked from the navigation bar.
* `read_rri()` no longer reads integer comma-separated tables (such as
  `Time,RR (ms)` then `1,800`) as decimal commas.
* Groups: `fit_cohort()` fits the dual-logistic model, heart rate recovery,
  BAND or any model of your own to every recording of a study and joins the
  parameters to the design; `plot_parameters()` shows them by group;
  `compare_groups()` tests group, session and covariate effects on each
  parameter with linear models or, for repeated measures, linear mixed
  models (`nlme`), with Holm-adjusted p-values and a forest plot;
  `fit_mixed_curve()` fits one nonlinear mixed dual-logistic model for the
  whole study. New article "Comparing groups".
* ECG: `read_ecg()` reads EDF, EDF+, BDF and text ECGs; `detect_rpeaks()`
  finds R peaks with the Pan-Tompkins algorithm (adaptive thresholds, T-wave
  rejection, search back, peaks refined on the ECG); `ecg_to_rri()`,
  `plot_ecg()`, `rpeak_agreement()` and `simulate_ecg()` complete it.
  `read_rri()` and the batch tools also read Garmin `.fit` files, EDF/BDF
  ECGs and Polar Sensor Logger exports. The command line gains `ecg` and
  `plot --what ecg`. New article "From ECG to RR intervals".
* App: `cardio_app()` opens a 'shiny' app to load, clean, explore and
  report a recording without code, with downloads of the cleaned series,
  HRV and parameter tables, the methods text and the HTML report. New
  article "Interactive app". `cardio_report()` gains `clean_args`.
* `methods_text()` describes R-peak detection, cohort fits, group
  comparisons and mixed models.
* The website has a new home page with a gallery.
* Quality, groups and reports: `quality_rri()` checks duration, artifacts
  and gaps against limits you set; `plot_cohort()` and `cohort_summary()`
  average recordings or fitted curves per group with confidence intervals;
  `methods_text()` drafts the methods paragraph from your objects, with
  references and DOIs; `cardio_report()` writes a self-contained HTML report
  of a recording (data checksum, quality, plots, HRV tables, optional model,
  methods and versions). The command line gains `quality` and `report`. New
  articles "Reports and reproducibility" and "Which function do I need?".
* Classic models of RR intervals: heart rate recovery (`fit_hrr()`: HRR30,
  HRR60, HRR120, Imai's T30 and a mono-exponential time constant, with the
  end of exercise found automatically), autoregressive spectra (`psd_ar()`,
  with spectral poles), the IPFM pacemaker (`simulate_ipfm()`) and the
  inverse Gaussian point-process model of Barbieri et al. (2005)
  (`fit_pointprocess()`, whole record or sliding windows, with a
  Kolmogorov-Smirnov goodness-of-fit plot). New article "Classic models".
* `tidy_fit()` returns the parameters of every model in one format,
  `fit_table()` builds tables for papers ("estimate [95% CI]", wide, long or
  Markdown) and `compare_fits()` ranks models by AIC with Akaike weights.
  `logLik()` methods for dual-logistic, BAND, heart rate recovery and
  point-process fits.
* Command line: `cardio_cli()` and the `cardiocurver` launcher
  (`install_cli()`) run `info`, `hrv`, `fit`, `clean`, `plot` and
  `simulate` on files or folders from a terminal or a pipeline, with exit
  statuses for scripts. New article "Command line".
* Import: `read_rri()` reads plain RR exports, delimited tables, Polar `.hrm`,
  gzip and Excel files, R-peak times and beat-to-beat heart rate, detects the
  unit and the decimal mark, and returns an `rri` object. `as_rri()` converts
  vectors and data frames.
* Preparation: `clean_rri()`, `detect_artifacts()` and `correct_artifacts()`
  (range, percent, quotient, MAD and LOESS rules; spline, linear, median or
  removal), `detrend_rri()`, `resample_rri()`, `window_rri()` and
  `segment_rri()`.
* HRV: `hrv_metrics()` with `hrv_time()`, `hrv_frequency()` and
  `hrv_nonlinear()`, `hrv_windowed()`, `hrv_bands()`, Welch and Lomb-Scargle
  spectra (`psd_rri()`) and the Morlet wavelet transform (`cwt_rri()`).
* Dual-logistic model: Huber or L2 loss with analytic Jacobian, multistart,
  sandwich standard errors, `predict()` with standard errors,
  `dual_logistic_features()` and a moving-block bootstrap in
  `boot_RRi_parameters()`. `estimate_RRi_curve()` also accepts `rri` objects.
* BAND (`fit_band()`, `band_stan_data()` and a Stan model in `inst/stan`),
  SPARK (`fit_spark()`, `spark_states()`, `spark_diagnostics()`,
  `simulate_spark()`) and STATE (`state_recovery()`, `state_params()`,
  `state_landscape()`, `state_exact()`, `simulate_state()`).
* `rri_batch()` processes folders, file lists or lists of recordings in mixed
  formats, optionally in parallel, and keeps going when a file fails.
* `simulate_rri()` generates recordings of rest, exercise and recovery with
  known parameters, LF and HF oscillations and artifacts.
* `theme_cardio()`, `cardio_colors()` and the options `CardioCurveR.theme` and
  `CardioCurveR.colors` set the look of every plot.
* Nine new articles on the package website, from a visual tour to figures for
  publication.
* `plot.rri_psd()` gains `max_freq`; by default the spectrum is shown up to
  just above the HF band, with readable ticks on a log scale.
* Multi-panel plots use balanced layouts (residuals beside their histogram,
  the SPARK state space beside its time panels) and bold panel tags.
* Every cited paper has its reference with a DOI in the help pages, articles,
  `citation("CardioCurveR")` and the website menu, including BAND, SPARK and
  STATE.
* Website figures keep the height set for each chunk (pkgdown's default aspect
  ratio was flattening multi-panel plots), and every plot has a white
  background so it stays readable in dark mode.
* `plot.rri()` keeps the axis on the corrected signal and marks originals that
  fall outside it as triangles. `plot.rri_cwt()` shows only the HRV bands, labels
  them and marks the cone of influence without grid lines.
* The "Get Started" article is rewritten for the 2.0.0 workflow, using a real
  recording.

## Changes

* Every `plot()` method returns a `ggplot` or `patchwork` object that is drawn
  when printed, so figures can be modified with `+` and `&` before drawing.
  Inside loops, use `print(plot(x))`. gridExtra is no longer needed.
* `estimate_RRi_curve()` stops with a clear message when there are fewer than
  seven observations.




# CardioCurveR 1.0.0

- Initial CRAN submission.

