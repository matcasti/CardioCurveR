# Which function do I need?

Find your task in the left column; the function links to its help page
and the last column to the article with worked examples.

## Get data in

| I want to… | Function | Article |
|----|----|----|
| read a file in any common format or unit | [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md) | [Data preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md) |
| turn a vector or data frame into a recording | [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md) | [Data preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md) |
| read a raw ECG from EDF, BDF or text | [`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md), [`as_ecg()`](https://matcasti.github.io/CardioCurveR/reference/as_ecg.md) | [From ECG to RR](https://matcasti.github.io/CardioCurveR/articles/ecg.md) |
| find the R peaks and get RR intervals | [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md), [`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md) | [From ECG to RR](https://matcasti.github.io/CardioCurveR/articles/ecg.md) |
| look at the ECG and the detected peaks | [`plot_ecg()`](https://matcasti.github.io/CardioCurveR/reference/plot_ecg.md) | [From ECG to RR](https://matcasti.github.io/CardioCurveR/articles/ecg.md) |
| check the detector against a reference | [`rpeak_agreement()`](https://matcasti.github.io/CardioCurveR/reference/rpeak_agreement.md), [`simulate_ecg()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ecg.md) | [From ECG to RR](https://matcasti.github.io/CardioCurveR/articles/ecg.md) |
| practise on realistic data with a known truth | [`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md), [`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md) | [Visual tour](https://matcasti.github.io/CardioCurveR/articles/visual-tour.md) |
| simulate a classic experiment with known phases (standing, paced breathing, stress) | [`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md), [`rri_protocols()`](https://matcasti.github.io/CardioCurveR/reference/rri_protocols.md) | [Teaching](https://matcasti.github.io/CardioCurveR/articles/teaching.md) |
| plant artifacts and score a detector | [`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md), [`artifact_agreement()`](https://matcasti.github.io/CardioCurveR/reference/artifact_agreement.md) | [Teaching](https://matcasti.github.io/CardioCurveR/articles/teaching.md) |
| simulate a whole study with a known group effect | [`simulate_study()`](https://matcasti.github.io/CardioCurveR/reference/simulate_study.md) | [Teaching](https://matcasti.github.io/CardioCurveR/articles/teaching.md) |

## Check and clean

| I want to… | Function | Article |
|----|----|----|
| see whether a recording is usable | [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md) | [Reports](https://matcasti.github.io/CardioCurveR/articles/reports.md) |
| remove artifacts and ectopic beats in one step | [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md) | [Data preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md) |
| choose the detection and correction rules myself | [`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md), [`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md) | [Data preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md) |
| cut rest, exercise and recovery phases | [`window_rri()`, `segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md) | [Data preparation](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md) |
| find where the rhythm changes, without protocol times | [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md) | [Changes of regime](https://matcasti.github.io/CardioCurveR/articles/regimes.md) |
| remove slow trends or resample evenly | [`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md), [`resample_rri()`](https://matcasti.github.io/CardioCurveR/reference/resample_rri.md) | [HRV analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md) |

## Heart rate variability

| I want to… | Function | Article |
|----|----|----|
| all standard indices at once | [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md) | [HRV analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md) |
| only time, frequency or nonlinear indices | [`hrv_time()`](https://matcasti.github.io/CardioCurveR/reference/hrv_time.md), [`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md), [`hrv_nonlinear()`](https://matcasti.github.io/CardioCurveR/reference/hrv_nonlinear.md) | [HRV analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md) |
| indices over sliding windows, and their plot | [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md), [`plot()`](https://matcasti.github.io/CardioCurveR/reference/plot.rri_hrv.md) | [HRV analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md) |
| indices for each phase (rest, exercise, recovery) | [`hrv_metrics(by = "segment")`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md) | [FAQ](https://matcasti.github.io/CardioCurveR/articles/faq.md) |
| a spectrum (Welch, Lomb-Scargle or autoregressive) | [`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md), [`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md) | [HRV analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md), [Classic models](https://matcasti.github.io/CardioCurveR/articles/classic-models.md) |
| how the spectrum changes over time | [`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md) | [HRV analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md) |

## Model the response to exercise

| I want to… | Function | Article |
|----|----|----|
| describe the RR curve of rest, exercise and recovery | [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md) | [Dual-logistic model](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.md) |
| report drop and recovery in physiological units | [`dual_logistic_features()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic_features.md) | [Dual-logistic model](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.md) |
| uncertainty of the curve parameters | [`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md) | [Dual-logistic model](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.md) |
| model the variability and the LF/HF shares over time | [`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md) | [BAND](https://matcasti.github.io/CardioCurveR/articles/band.md) |
| separate vagal-like and sympathetic-like drives | [`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md) | [SPARK](https://matcasti.github.io/CardioCurveR/articles/spark.md) |
| measure leaving and returning to rest | [`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md) | [STATE](https://matcasti.github.io/CardioCurveR/articles/state.md) |
| classic heart rate recovery (HRR60, T30, tau) | [`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md) | [Classic models](https://matcasti.github.io/CardioCurveR/articles/classic-models.md) |
| beat-by-beat heart rate with a point process | [`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md) | [Classic models](https://matcasti.github.io/CardioCurveR/articles/classic-models.md) |

## Compare groups

| I want to… | Function | Article |
|----|----|----|
| fit the same model to every participant | [`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md) | [Comparing groups](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.md) |
| see every parameter by group | [`plot_parameters()`](https://matcasti.github.io/CardioCurveR/reference/plot_parameters.md) | [Comparing groups](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.md) |
| test group, session or covariate effects on each parameter | [`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md) | [Comparing groups](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.md) |
| one nonlinear mixed model for the whole study | [`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md) | [Comparing groups](https://matcasti.github.io/CardioCurveR/articles/group-comparisons.html#one-mixed-model-for-the-whole-study) |

## Report

| I want to… | Function | Article |
|----|----|----|
| a parameter table for a paper | [`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md), [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md) | [Classic models](https://matcasti.github.io/CardioCurveR/articles/classic-models.html#tables-for-papers-and-model-comparison) |
| compare models with AIC, BIC and weights | [`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md) | [Classic models](https://matcasti.github.io/CardioCurveR/articles/classic-models.html#tables-for-papers-and-model-comparison) |
| group mean curves with confidence intervals | [`plot_cohort()`, `cohort_summary()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md) | [Reports](https://matcasti.github.io/CardioCurveR/articles/reports.md) |
| a methods paragraph with references and DOIs | [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md) | [Reports](https://matcasti.github.io/CardioCurveR/articles/reports.md) |
| an HTML report of one recording | [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md) | [Reports](https://matcasti.github.io/CardioCurveR/articles/reports.md) |
| figures styled for a journal | [`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md) | [Figures for publication](https://matcasti.github.io/CardioCurveR/articles/publication-plots.md) |

## Work at scale

| I want to… | Function | Article |
|----|----|----|
| run any analysis over a folder of files | [`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md) | [Batch processing](https://matcasti.github.io/CardioCurveR/articles/batch-processing.md) |
| explore one recording without code | [`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md) | [Interactive app](https://matcasti.github.io/CardioCurveR/articles/interactive-app.md) |
| run it from a terminal, a script or a cluster | [`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md), [`install_cli()`](https://matcasti.github.io/CardioCurveR/reference/install_cli.md) | [Command line](https://matcasti.github.io/CardioCurveR/articles/command-line.md) |
