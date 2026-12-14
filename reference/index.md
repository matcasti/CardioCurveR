# Package index

## About the package

- [`CardioCurveR-package`](https://matcasti.github.io/CardioCurveR/reference/CardioCurveR-package.md)
  : CardioCurveR: Nonlinear Modeling of R-R Interval Dynamics
- [`CardioCurveR`](https://matcasti.github.io/CardioCurveR/reference/CardioCurveR.md)
  : CardioCurveR: Nonlinear Modeling and Preprocessing of R-R Interval
  Dynamics

## Import

Read files in any common format and unit, or convert data already in R.

- [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  : Read RR intervals from a file

- [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  [`is_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  :

  Create an RR interval (`rri`) object

- [`import_RRi_txt()`](https://matcasti.github.io/CardioCurveR/reference/import_RRi_txt.md)
  : Import RRi Signal from a TXT File and Preprocess It

## From ECG to RR intervals

Read an ECG, detect its R peaks, look at them and check them against a
reference.

- [`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md)
  : Read an ECG from a file
- [`as_ecg()`](https://matcasti.github.io/CardioCurveR/reference/as_ecg.md)
  : ECG signal
- [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
  : Detect R peaks in an ECG
- [`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md)
  : RR intervals from an ECG
- [`plot_ecg()`](https://matcasti.github.io/CardioCurveR/reference/plot_ecg.md)
  : Plot an ECG with its R peaks
- [`rpeak_agreement()`](https://matcasti.github.io/CardioCurveR/reference/rpeak_agreement.md)
  : Agreement between detected and reference R peaks
- [`simulate_ecg()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ecg.md)
  : Simulate an ECG

## Check quality

Duration, artifacts and gaps of each recording, against limits you set.

- [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md)
  : Check the quality of a recording
- [`plot(`*`<rri_quality>`*`)`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_quality.md)
  : Plot quality checks

## Prepare

Detect and correct artifacts, filter, detrend, resample and split
recordings.

- [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
  : Clean an RR series in one step
- [`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md)
  : Detect artifacts and ectopic beats in an RR series
- [`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md)
  : Correct flagged beats in an RR series
- [`clean_outlier()`](https://matcasti.github.io/CardioCurveR/reference/clean_outlier.md)
  : Clean RR-Interval Signal Using Local Smoothing and Adaptive Outlier
  Replacement
- [`filter_signal()`](https://matcasti.github.io/CardioCurveR/reference/filter_signal.md)
  : Low-Pass Filter for RR Interval Signals with Edge Trimming
- [`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md)
  : Remove slow trends from an RR series
- [`resample_rri()`](https://matcasti.github.io/CardioCurveR/reference/resample_rri.md)
  : Resample an RR series at a constant rate
- [`window_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
  [`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
  : Select or label time windows of an RR series

## Heart rate variability

- [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
  : All HRV metrics in one call
- [`hrv_time()`](https://matcasti.github.io/CardioCurveR/reference/hrv_time.md)
  : Time-domain HRV metrics
- [`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md)
  : Frequency-domain HRV metrics
- [`hrv_nonlinear()`](https://matcasti.github.io/CardioCurveR/reference/hrv_nonlinear.md)
  : Nonlinear HRV metrics
- [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
  : HRV metrics in sliding windows
- [`plot(`*`<rri_hrv>`*`)`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_hrv.md)
  [`plot(`*`<rri_hrv_windowed>`*`)`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_hrv.md)
  : Plot HRV metrics
- [`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md)
  : Standard HRV frequency bands
- [`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md)
  : Power spectral density of an RR series
- [`print(`*`<rri_cwt>`*`)`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md)
  [`tidy_fit(`*`<rri_cwt>`*`)`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md)
  [`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md)
  : Continuous wavelet transform of an RR series

## Dual-logistic model

- [`dual_logistic()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic.md)
  : Dual-Logistic Model for RR Interval Dynamics (Castillo-Aguilar et
  al.)
- [`dual_logistic_features()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic_features.md)
  : Derived physiological features of a dual-logistic curve
- [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
  : Estimate the dual-logistic RRi curve (Castillo-Aguilar et al., 2025)
- [`print(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`summary(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`print(`*`<summary.RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`plot(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`coef(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`vcov(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`confint(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`fitted(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`residuals(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`nobs(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`predict(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  [`logLik(`*`<RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/RRi_fit-methods.md)
  : Methods for dual-logistic fits
- [`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md)
  : Bootstrap RRi Model Parameter Estimates
- [`print(`*`<boot_RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/print.boot_RRi_fit.md)
  : Print method for boot_RRi_fit objects
- [`summary(`*`<boot_RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/summary.boot_RRi_fit.md)
  : Summary method for boot_RRi_fit objects
- [`print(`*`<summary.boot_RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/print.summary.boot_RRi_fit.md)
  : Print summary of boot_RRi_fit objects
- [`plot(`*`<boot_RRi_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/plot.boot_RRi_fit.md)
  : Plot method for boot_RRi_fit objects

## BAND

- [`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)
  : Fit the BAND model (two-stage maximum likelihood)
- [`print(`*`<band_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/band_fit-methods.md)
  [`summary(`*`<band_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/band_fit-methods.md)
  [`coef(`*`<band_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/band_fit-methods.md)
  [`vcov(`*`<band_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/band_fit-methods.md)
  [`predict(`*`<band_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/band_fit-methods.md)
  [`plot(`*`<band_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/band_fit-methods.md)
  [`logLik(`*`<band_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/band_fit-methods.md)
  : Methods for BAND fits
- [`band_stan_data()`](https://matcasti.github.io/CardioCurveR/reference/band_stan_data.md)
  : Data for the Bayesian BAND model in Stan

## SPARK

- [`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md)
  : Fit the SPARK phase-domain model of autonomic dynamics
- [`print(`*`<spark_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_fit-methods.md)
  [`coef(`*`<spark_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_fit-methods.md)
  [`summary(`*`<spark_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_fit-methods.md)
  [`plot(`*`<spark_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_fit-methods.md)
  : Methods for SPARK fits
- [`spark_states()`](https://matcasti.github.io/CardioCurveR/reference/spark_states.md)
  : Reconstructed states of a SPARK fit
- [`tidy_fit(`*`<spark_diagnostics>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_diagnostics.md)
  [`spark_diagnostics()`](https://matcasti.github.io/CardioCurveR/reference/spark_diagnostics.md)
  [`print(`*`<spark_diagnostics>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_diagnostics.md)
  [`plot(`*`<spark_diagnostics>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_diagnostics.md)
  : Diagnostics of a SPARK fit
- [`spark_priors()`](https://matcasti.github.io/CardioCurveR/reference/spark_priors.md)
  [`print(`*`<spark_priors>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_priors.md)
  : SPARK prior specification
- [`spark_control()`](https://matcasti.github.io/CardioCurveR/reference/spark_control.md)
  [`print(`*`<spark_control>`*`)`](https://matcasti.github.io/CardioCurveR/reference/spark_control.md)
  : SPARK filter and optimizer settings
- [`simulate_spark()`](https://matcasti.github.io/CardioCurveR/reference/simulate_spark.md)
  : Simulate RR intervals from the SPARK generative model

## STATE

- [`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md)
  [`plot(`*`<state_recovery>`*`)`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md)
  : STATE recovery descriptors
- [`state_params()`](https://matcasti.github.io/CardioCurveR/reference/state_params.md)
  : STATE model parameters
- [`plot(`*`<state_landscape>`*`)`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md)
  [`state_landscape()`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md)
  [`state_exact()`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md)
  : Exact results of the STATE model
- [`tidy_fit(`*`<state_sim>`*`)`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md)
  [`simulate_state()`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md)
  [`summary(`*`<state_sim>`*`)`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md)
  [`plot(`*`<state_sim>`*`)`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md)
  : Simulate the STATE model

## Classic models

Seminal models of RR intervals: heart rate recovery, autoregressive
spectra, the IPFM pacemaker and the inverse Gaussian point process.

- [`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md)
  : Heart rate recovery after exercise
- [`summary(`*`<hrr_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/hrr_fit-methods.md)
  [`coef(`*`<hrr_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/hrr_fit-methods.md)
  [`predict(`*`<hrr_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/hrr_fit-methods.md)
  [`plot(`*`<hrr_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/hrr_fit-methods.md)
  [`logLik(`*`<hrr_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/hrr_fit-methods.md)
  [`nobs(`*`<hrr_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/hrr_fit-methods.md)
  : Methods for heart rate recovery fits
- [`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md)
  [`summary(`*`<rri_ar>`*`)`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md)
  : Autoregressive (parametric) spectrum of an RR series
- [`plot(`*`<rri_ar>`*`)`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_ar.md)
  : Plot an autoregressive spectrum
- [`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md)
  : Fit the inverse Gaussian point-process model of heartbeat dynamics
- [`coef(`*`<pp_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/pp_fit-methods.md)
  [`summary(`*`<pp_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/pp_fit-methods.md)
  [`logLik(`*`<pp_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/pp_fit-methods.md)
  [`nobs(`*`<pp_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/pp_fit-methods.md)
  [`plot(`*`<pp_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/pp_fit-methods.md)
  : Methods for point-process fits
- [`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md)
  : Simulate beats with the integral pulse frequency modulation (IPFM)
  model

## Changes of regime

Find where the heart rhythm changes and which stretches share a state:
change-point search (PELT, binary segmentation) and a Markov-switching
model.

- [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)
  : Detect changes of regime in an RR series
- [`print(`*`<rri_regimes>`*`)`](https://matcasti.github.io/CardioCurveR/reference/rri_regimes-methods.md)
  [`summary(`*`<rri_regimes>`*`)`](https://matcasti.github.io/CardioCurveR/reference/rri_regimes-methods.md)
  [`plot(`*`<rri_regimes>`*`)`](https://matcasti.github.io/CardioCurveR/reference/rri_regimes-methods.md)
  : Methods for regime detection results

## Tables and model comparison

Parameters of any model in one format, tables for papers, and
information criteria.

- [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
  : Parameters of any CardioCurveR fit as a tidy data frame
- [`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md)
  : A parameter table ready for a paper
- [`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md)
  : Compare models fitted to the same recording

## Comparing groups

Fit every recording, compare the parameters with linear or mixed models,
or fit one nonlinear mixed model.

- [`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
  [`plot(`*`<cohort_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
  [`tidy_fit(`*`<cohort_fit>`*`)`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
  : Fit one model to every recording of a study
- [`plot_parameters()`](https://matcasti.github.io/CardioCurveR/reference/plot_parameters.md)
  : See the parameters of every recording by group
- [`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
  [`plot(`*`<group_comparison>`*`)`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
  : Compare model parameters between groups or sessions
- [`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
  [`tidy_fit(`*`<mixed_curve>`*`)`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
  [`coef(`*`<mixed_curve>`*`)`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
  [`logLik(`*`<mixed_curve>`*`)`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
  [`predict(`*`<mixed_curve>`*`)`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
  [`plot(`*`<mixed_curve>`*`)`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
  : One-stage mixed model of the dual-logistic curve

## Group curves and reports

Mean curves per group, a methods paragraph with references, and an HTML
report per recording.

- [`cohort_summary()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
  [`plot_cohort()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
  [`print(`*`<cohort_summary>`*`)`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
  [`plot(`*`<cohort_summary>`*`)`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
  [`tidy_fit(`*`<cohort_summary>`*`)`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
  : Average curves across recordings and groups
- [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
  : Write the methods section for your analysis
- [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
  : Write an HTML report of one recording

## Interactive app

- [`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md)
  : Analyse a recording in an interactive app

## Batch processing and command line

- [`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
  : Process many RR recordings in one call

- [`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md)
  : Use CardioCurveR from the command line

- [`install_cli()`](https://matcasti.github.io/CardioCurveR/reference/install_cli.md)
  :

  Put the `cardiocurver` command on your path

## Plots and theme

- [`plot(`*`<rri>`*`)`](https://matcasti.github.io/CardioCurveR/reference/plot.rri.md)
  : Plot an RR series
- [`plot(`*`<rri_psd>`*`)`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_psd.md)
  : Plot a power spectral density
- [`plot(`*`<rri_cwt>`*`)`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_cwt.md)
  : Plot a wavelet scalogram
- [`plot_poincare()`](https://matcasti.github.io/CardioCurveR/reference/plot_poincare.md)
  : Poincaré plot
- [`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md)
  [`cardio_colors()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md)
  : CardioCurveR plotting theme and colours

## Simulated data and teaching

Recordings and whole studies with a known truth: protocols with phases,
planted artifacts to find, and group effects to recover.

- [`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md)
  : Simulate a recording that follows a protocol
- [`rri_protocols()`](https://matcasti.github.io/CardioCurveR/reference/rri_protocols.md)
  : Protocols for simulated recordings
- [`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md)
  : Add artifacts with a known position to a recording
- [`artifact_agreement()`](https://matcasti.github.io/CardioCurveR/reference/artifact_agreement.md)
  : Score an artifact detection against the truth
- [`tidy_fit(`*`<rri_study>`*`)`](https://matcasti.github.io/CardioCurveR/reference/simulate_study.md)
  [`simulate_study()`](https://matcasti.github.io/CardioCurveR/reference/simulate_study.md)
  : Simulate a study with groups and sessions
- [`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)
  : Simulate a beat-by-beat RR recording around exercise
- [`sim_RRi`](https://matcasti.github.io/CardioCurveR/reference/sim_RRi.md)
  : Simulated RR recording: rest, exercise and recovery
- [`sim_cohort`](https://matcasti.github.io/CardioCurveR/reference/sim_cohort.md)
  : Simulated study: two groups, before and after training
