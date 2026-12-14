#' CardioCurveR: Nonlinear Modeling and Preprocessing of R-R Interval Dynamics
#'
#' CardioCurveR takes beat-to-beat RR intervals from the raw file to the final
#' results.
#'
#' * **Import**: [read_rri()] reads text, CSV, Polar `.hrm`, Excel, R-peak and
#'   heart-rate exports in any unit, Garmin `.fit` files and ECGs in EDF or
#'   BDF; [as_rri()] converts data already in R.
#' * **ECG**: [read_ecg()] reads a raw ECG, [detect_rpeaks()] finds its R
#'   peaks (Pan-Tompkins), [plot_ecg()] shows them and [ecg_to_rri()] turns
#'   them into RR intervals.
#' * **Check**: [quality_rri()] tests duration, artifacts and gaps.
#' * **Prepare**: [clean_rri()] detects and corrects artifacts;
#'   [filter_signal()], [detrend_rri()], [resample_rri()], [window_rri()] and
#'   [segment_rri()] filter, detrend, resample and split recordings.
#' * **Describe**: [hrv_metrics()] gives time, frequency and nonlinear HRV
#'   indices; [psd_rri()], [cwt_rri()] and [hrv_windowed()] follow them over
#'   frequency and time.
#' * **Model**: the dual-logistic model of exercise and recovery
#'   ([estimate_RRi_curve()], Castillo-Aguilar et al., 2025), BAND
#'   ([fit_band()]), SPARK ([fit_spark()]) and STATE ([state_recovery()]);
#'   and classic models: heart rate recovery ([fit_hrr()]), autoregressive
#'   spectra ([psd_ar()]), the IPFM pacemaker ([simulate_ipfm()]) and the
#'   point-process model ([fit_pointprocess()]).
#' * **Compare groups**: [fit_cohort()] fits every recording,
#'   [compare_groups()] tests group, session and covariate effects on each
#'   parameter with linear or mixed models, and [fit_mixed_curve()] fits one
#'   nonlinear mixed model for the whole study.
#' * **Report**: [tidy_fit()], [fit_table()] and [compare_fits()] give
#'   parameter tables for papers and model comparison; [plot_cohort()] draws
#'   group mean curves; [methods_text()] drafts the methods paragraph with
#'   references; [cardio_report()] writes an HTML report of a recording.
#'
#' [rri_batch()] runs any of these over a folder or a list of recordings,
#' [cardio_cli()] does the same from a terminal, [cardio_app()] opens the main
#' steps in a point-and-click app, and every plot is a `ggplot` styled with
#' [theme_cardio()].
#'
#' The dual-logistic model is
#' \deqn{
#' RRi(t) = \alpha + \frac{\beta}{1 + e^{\lambda (t-\tau)}} + \frac{-c \cdot \beta}{1 + e^{\phi (t-\tau-\delta)}}
#' }
#' where \eqn{\alpha} is the baseline RR interval, \eqn{\beta} the amplitude of the
#' drop, \eqn{\lambda} and \eqn{\tau} its rate and timing, and \eqn{c},
#' \eqn{\phi} and \eqn{\delta} the proportion, rate and delay of the recovery.
#'
#' @references Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., &
#'   Núñez-Espinosa, C. (2025). Enhancing cardiovascular monitoring: a
#'   non-linear model for characterizing RR interval fluctuations in exercise
#'   and recovery. *Scientific Reports*, 15, 8628.
#'   \doi{10.1038/s41598-025-93654-6}
#'
#'   Castillo-Aguilar, M., Medina-Ortiz, D., Méndez Muñoz, R., Mabe-Castro, D.,
#'   Beelders, N., Uribe-Ojeda, A., Navarrete, M. A., & Núñez-Espinosa, C.
#'   (2026). BAND: a probabilistic framework for modeling non-stationary heart
#'   rate variability in rest-stress-rest dynamics. *Technologies*, 14(9), 528.
#'   \doi{10.3390/technologies14090528}
#'
#'   Castillo-Aguilar, M., Beelders, N., & Núñez-Espinosa, C. (2026). SPARK:
#'   physiology-informed inference of latent cardiac autonomic dynamics from RR
#'   intervals. *bioRxiv* (preprint). \doi{10.64898/2026.11.06.764976}
#'
#'   Castillo-Aguilar, M., Mabe-Castro, D., & Núñez-Espinosa, C. (2026). A
#'   systems theory of cardiac-autonomic trajectories and equilibria. *bioRxiv*
#'   (preprint). \doi{10.64898/2026.11.02.763675}
#'
#' @name CardioCurveR
NULL

#' @keywords internal
"_PACKAGE"

## usethis namespace: start
#' @useDynLib CardioCurveR, .registration = TRUE
#' @importFrom Rcpp sourceCpp
#' @importFrom stats coef confint fitted nobs residuals vcov
## usethis namespace: end
NULL

# Computed variables used in ggplot2::after_stat().
utils::globalVariables("density")
