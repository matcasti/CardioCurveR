# CardioCurveR 2.0.0

## New features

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

