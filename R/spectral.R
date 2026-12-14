#' Standard HRV frequency bands
#'
#' Returns the frequency bands recommended by the Task Force of the European
#' Society of Cardiology and the North American Society of Pacing and
#' Electrophysiology (1996). Pass a modified copy to the spectral functions to
#' use other bands (for instance for animals or for exercise).
#'
#' @param ulf,vlf,lf,hf Length-2 numeric vectors with the band limits in Hz.
#'   Set `ulf = NULL` to drop the ultra-low band (the default; it needs 24-h
#'   recordings).
#'
#' @returns A named list of length-2 numeric vectors.
#'
#' @references
#' Task Force of the European Society of Cardiology and the North American
#' Society of Pacing and Electrophysiology (1996). Heart rate variability:
#' standards of measurement, physiological interpretation and clinical use.
#' *Circulation*, 93(5), 1043-1065. \doi{10.1161/01.CIR.93.5.1043}
#'
#' @seealso [hrv_frequency()], [psd_rri()], [fit_band()].
#'
#' @examples
#' hrv_bands()
#' hrv_bands(hf = c(0.15, 0.6))   # extended HF band, e.g. during exercise
#'
#' # Add an ultra-low band for 24 h recordings
#' hrv_bands(ulf = c(0, 0.0033))
#'
#' # Use them in the spectrum and in the metrics
#' rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
#' hrv_frequency(rr, bands = hrv_bands(hf = c(0.15, 0.6)))[, c("lf_power", "hf_power")]
#' @export
hrv_bands <- function(vlf = c(0.0033, 0.04), lf = c(0.04, 0.15), hf = c(0.15, 0.4),
                      ulf = NULL) {
  bands <- list(ulf = ulf, vlf = vlf, lf = lf, hf = hf)
  bands <- bands[!vapply(bands, is.null, logical(1))]
  for (nm in names(bands)) .check_interval(bands[[nm]], nm, positive = FALSE)
  bands
}

#' Power spectral density of an RR series
#'
#' Estimates the power spectral density (PSD) of the tachogram with the Welch
#' periodogram (on the series resampled at `fs`) or the Lomb-Scargle
#' periodogram (directly on the unevenly spaced beats, no resampling).
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals.
#' @param method `"welch"` (default) or `"lomb"`.
#' @param fs Resampling rate (Hz) for `"welch"`.
#' @param window Segment length in seconds for `"welch"` (default 120 s; shorter
#'   recordings use a single segment).
#' @param overlap Fraction of overlap between Welch segments (default 0.5).
#' @param detrend Detrending applied first: `"linear"` (default), `"mean"`,
#'   `"smoothness_priors"` (see [detrend_rri()]) or `"none"`.
#' @param f_max Highest frequency (Hz) for `"lomb"`; the Welch range ends at `fs / 2`.
#' @param n_freq Number of frequencies for `"lomb"`.
#'
#' @returns An object of class `rri_psd`: a data frame with columns `freq` (Hz)
#'   and `power` (ms^2/Hz), with the method stored in the attribute `"method"`.
#'   It has a [plot()][plot.rri_psd] method.
#'
#' @details
#' The Welch PSD uses Hann-windowed segments, is one-sided and is scaled so that
#' its integral equals the variance of the series. The Lomb-Scargle periodogram
#' is computed exactly on the beat times and is rescaled so that its integral up
#' to `f_max` equals the variance of the series.
#'
#' @references
#' Welch, P. (1967). The use of fast Fourier transform for the estimation of
#' power spectra. *IEEE Transactions on Audio and Electroacoustics*, 15(2), 70-73.
#' \doi{10.1109/TAU.1967.1161901}
#'
#' Lomb, N. R. (1976). Least-squares frequency analysis of unequally spaced
#' data. *Astrophysics and Space Science*, 39, 447-462. \doi{10.1007/BF00648343}
#'
#' @seealso [hrv_frequency()] for band powers.
#'
#' @examples
#' rr <- clean_rri(sim_RRi$RRi_simulated)
#' psd <- psd_rri(rr, method = "welch")
#' plot(psd)
#'
#' # Lomb-Scargle, without resampling
#' plot(psd_rri(rr, method = "lomb"))
#'
#' # The rest period only, with 60 s Welch windows
#' rest <- clean_rri(window_rri(as_rri(sim_RRi, time_unit = "min"), to = 5))
#' psd5 <- psd_rri(rest, window = 60)
#' psd5[which.max(psd5$power), ]   # dominant frequency
#' @aliases rri_psd
#' @export
psd_rri <- function(x, method = c("welch", "lomb"), fs = 4, window = 120,
                    overlap = 0.5,
                    detrend = c("linear", "mean", "smoothness_priors", "none"),
                    f_max = 0.5, n_freq = 512L) {
  method <- match.arg(method)
  detrend <- match.arg(detrend)
  rri <- .as_rri_input(x)
  rri <- rri[is.finite(rri$RRi), ]
  if (nrow(rri) < 10L) stop("At least 10 valid beats are needed for a PSD.", call. = FALSE)

  if (detrend == "smoothness_priors") {
    rri <- detrend_rri(rri)
    detrend <- "mean"
  }

  psd <- switch(method,
    welch = .psd_welch(rri, fs, window, overlap, detrend),
    lomb  = .psd_lomb(rri, f_max, n_freq, detrend)
  )
  attr(psd, "method") <- method
  class(psd) <- c("rri_psd", "data.frame")
  psd
}

#' Remove mean or linear trend from y(t).
#' @noRd
.detrend_vec <- function(y, t, how) {
  switch(how,
    none   = y,
    mean   = y - mean(y),
    linear = as.numeric(stats::residuals(stats::lm(y ~ t)))
  )
}

#' Welch PSD on the resampled series.
#' @noRd
.psd_welch <- function(rri, fs, window, overlap, detrend) {
  .check_scalar(fs, "fs", 0, lower_open = TRUE)
  .check_scalar(window, "window", 0, lower_open = TRUE)
  .check_scalar(overlap, "overlap", 0, 1, upper_open = TRUE)

  rs <- resample_rri(rri, fs = fs)
  y <- .detrend_vec(rs$RRi, rs$time, detrend)
  n <- length(y)
  seg <- min(n, as.integer(round(window * fs)))
  step <- max(1L, as.integer(round(seg * (1 - overlap))))
  starts <- seq(1L, n - seg + 1L, by = step)

  w <- 0.5 - 0.5 * cos(2 * pi * (seq_len(seg) - 1) / (seg - 1))     # Hann
  idx <- outer(seq_len(seg) - 1L, starts, `+`)                       # seg x n_segments
  segs <- matrix(y[idx], nrow = seg)
  segs <- sweep(segs, 2L, colMeans(segs))                            # per-segment mean
  spec <- Mod(stats::mvfft(segs * w))^2
  pxx <- rowMeans(spec) / (fs * sum(w^2))

  n_pos <- floor(seg / 2) + 1L
  pxx <- pxx[seq_len(n_pos)]
  pxx[-c(1L, if (seg %% 2L == 0L) n_pos)] <- 2 * pxx[-c(1L, if (seg %% 2L == 0L) n_pos)]
  data.frame(freq = (seq_len(n_pos) - 1) * fs / seg, power = pxx)
}

#' Lomb-Scargle PSD on the beat times.
#' @noRd
.psd_lomb <- function(rri, f_max, n_freq, detrend) {
  .check_scalar(f_max, "f_max", 0, lower_open = TRUE)
  .check_scalar(n_freq, "n_freq", 8)
  t <- .time_s(rri)
  y <- .detrend_vec(rri$RRi, t, if (detrend == "none") "mean" else detrend)
  span <- diff(range(t))
  freq <- seq(1 / span, f_max, length.out = as.integer(n_freq))
  w <- 2 * pi * freq

  # Time offset tau(w) makes the sine and cosine terms orthogonal (exact LS)
  tau <- atan2(colSums(sin(outer(2 * t, w))), colSums(cos(outer(2 * t, w)))) / (2 * w)
  arg <- outer(t, w) - matrix(w * tau, length(t), length(w), byrow = TRUE)
  cs <- cos(arg); sn <- sin(arg)
  p <- 0.5 * (colSums(y * cs)^2 / colSums(cs^2) + colSums(y * sn)^2 / colSums(sn^2))

  power <- p * stats::var(y) / .trapz(freq, p)                       # integral = variance
  data.frame(freq = freq, power = power)
}

#' Band powers from a PSD (internal).
#' @noRd
.band_powers <- function(psd, bands) {
  pw <- vapply(bands, function(b) {
    i <- psd$freq >= b[1] & psd$freq < b[2]
    if (sum(i) < 2L) return(NA_real_)
    .trapz(psd$freq[i], psd$power[i])
  }, numeric(1))
  peak <- vapply(bands, function(b) {
    i <- which(psd$freq >= b[1] & psd$freq < b[2])
    if (!length(i)) return(NA_real_)
    psd$freq[i][which.max(psd$power[i])]
  }, numeric(1))
  list(power = pw, peak = peak)
}

#' Continuous wavelet transform of an RR series
#'
#' Computes the Morlet continuous wavelet transform (CWT) of the tachogram
#' resampled at `fs`, following Torrence and Compo (1998). The wavelet
#' scalogram shows how the power at each frequency changes over time, which is
#' what non-stationary recordings (rest-exercise-recovery) need. It is also the
#' spectral anchor of the SPARK model and the time-varying spectrum of BAND.
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals.
#'   With `signal = "hr"` the transform uses the heart rate in Hz (1000 / RRi).
#' @param fs Resampling rate in Hz (default 4).
#' @param omega0 Morlet nondimensional frequency (default 6).
#' @param dj Scale resolution in octaves (default 1/12).
#' @param f_min,f_max Frequency range (Hz) of the scales. With `f_min = NULL`
#'   the largest scale is 17% of the series length (Torrence & Compo, 1998);
#'   with `f_max = NULL` the smallest scale is twice the sampling interval.
#' @param signal `"rr"` (default, ms) or `"hr"` (Hz).
#'
#' @returns An object of class `rri_cwt`, a list with `time` (s), `freq` (Hz),
#'   `period` (s), `power` (frequency x time matrix of \eqn{|W|^2}), `coi` (cone
#'   of influence, as a period in s for each time) and `fs`. It has a
#'   [plot()][plot.rri_cwt] method.
#'
#' @references
#' Torrence, C., & Compo, G. P. (1998). A practical guide to wavelet analysis.
#' *Bulletin of the American Meteorological Society*, 79(1), 61-78.
#' \doi{10.1175/1520-0477(1998)079<0061:APGTWA>2.0.CO;2}
#'
#' @seealso [psd_rri()] for a spectrum of the whole recording, [fit_band()] to model band power over time, [hrv_bands()].
#'
#' @examples
#' w <- cwt_rri(clean_rri(sim_RRi$RRi_simulated))
#' plot(w)
#'
#' # Heart rate instead of RR intervals, and only up to 0.4 Hz
#' rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
#' plot(cwt_rri(rr, signal = "hr", f_max = 0.4))
#'
#' # A finer scale resolution, at a higher computing cost
#' w2 <- cwt_rri(rr, dj = 1 / 24)
#' dim(w2$power)
#' @aliases rri_cwt
#' @export
cwt_rri <- function(x, fs = 4, omega0 = 6, dj = 1 / 12, f_min = NULL, f_max = 0.5,
                    signal = c("rr", "hr")) {
  signal <- match.arg(signal)
  rri <- .as_rri_input(x)
  rs <- resample_rri(rri, fs = fs)
  y <- if (signal == "hr") 1000 / rs$RRi else rs$RRi
  w <- .morlet_cwt(y - mean(y), dt = 1 / fs, omega0 = omega0, dj = dj,
                   f_min = f_min, f_max = f_max)
  w$time <- rs$time
  w$fs <- fs
  w$signal <- signal
  class(w) <- "rri_cwt"
  w
}

#' Morlet CWT core (Torrence & Compo, 1998), vectorized over scales.
#' @noRd
.morlet_cwt <- function(y, dt, omega0 = 6, dj = 1 / 12, f_min = NULL, f_max = NULL) {
  n <- length(y)
  if (n < 8L) stop("The series is too short for a wavelet transform.", call. = FALSE)
  fourier_factor <- 4 * pi / (omega0 + sqrt(2 + omega0^2))

  s0 <- if (is.null(f_max)) 2 * dt else max(2 * dt, 1 / (f_max * fourier_factor))
  max_scale <- if (is.null(f_min)) n * 0.17 * 2 * dt else 1 / (f_min * fourier_factor)
  J <- max(1L, round(log2(max_scale / s0) / dj))
  scales <- s0 * 2^((0:J) * dj)

  # Zero padding to the next power of two (twice) limits wrap-around effects
  npad <- 2^(ceiling(log2(n)) + 1)
  ypad <- c(y, rep(0, npad - n))
  k <- seq_len(npad / 2)
  k <- c(0, k, -rev(seq_len((npad - 1) %/% 2))) * 2 * pi / (npad * dt)
  k <- k[seq_len(npad)]
  f_hat <- stats::fft(ypad)

  # Daughter wavelets in Fourier space, scales x frequencies
  sk <- outer(scales, k)
  daughter <- exp(-(sk - omega0)^2 / 2) * (sk > 0)
  daughter <- daughter * sqrt(2 * pi * scales / dt) * pi^(-0.25)
  wave <- t(stats::mvfft(t(sweep(daughter, 2L, f_hat, `*`)), inverse = TRUE)) / npad
  wave <- wave[, seq_len(n), drop = FALSE]

  half <- seq_len(floor((n + 1) / 2) - 1)
  coi <- fourier_factor / sqrt(2) * dt *
    c(1e-5, half, rev(seq_len(ceiling(n / 2) - 1)), 1e-5)[seq_len(n)]
  period <- fourier_factor * scales
  list(freq = 1 / period, period = period, scale = scales,
       power = Mod(wave)^2, coi = coi, dt = dt)
}

#' Global (time-averaged) wavelet spectrum inside the cone of influence.
#' @noRd
.global_cwt_power <- function(w) {
  pw <- w$power
  pw[outer(w$period, w$coi, `>`)] <- NA
  gp <- rowMeans(pw, na.rm = TRUE)
  ord <- order(w$freq)
  data.frame(freq = w$freq[ord], power = gp[ord])
}

#' Time-varying band power shares from a CWT.
#' @noRd
.cwt_band_shares <- function(w, bands) {
  shares <- vapply(bands, function(b) {
    i <- w$freq >= b[1] & w$freq < b[2]
    if (!any(i)) return(rep(NA_real_, ncol(w$power)))
    colSums(w$power[i, , drop = FALSE] / w$scale[i])
  }, numeric(ncol(w$power)))
  shares <- matrix(shares, ncol = length(bands), dimnames = list(NULL, names(bands)))
  shares / rowSums(shares)
}
