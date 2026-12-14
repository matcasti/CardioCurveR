#' Time-domain HRV metrics
#'
#' Computes the standard time-domain heart rate variability indices of the
#' Task Force (1996) from a series of normal-to-normal (NN) intervals.
#'
#' @param x An [rri] object, a data frame or a numeric vector of RR intervals
#'   in ms. Clean the series first (see [clean_rri()]): corrected beats are
#'   used as they are, missing values are dropped and successive differences
#'   that span a missing beat are not used.
#'
#' @returns A one-row data frame with:
#' \describe{
#'   \item{n_beats}{Number of NN intervals used.}
#'   \item{mean_rr, median_rr}{Mean and median NN interval (ms).}
#'   \item{sdnn}{Standard deviation of NN intervals (ms).}
#'   \item{rmssd}{Root mean square of successive differences (ms).}
#'   \item{sdsd}{Standard deviation of successive differences (ms).}
#'   \item{nn50, pnn50, nn20, pnn20}{Count and percentage of successive
#'     differences larger than 50 and 20 ms.}
#'   \item{cvnn}{Coefficient of variation, `sdnn / mean_rr` (%).}
#'   \item{mean_hr, sd_hr, min_hr, max_hr}{Instantaneous heart rate summary (bpm).}
#'   \item{hti}{HRV triangular index: beats divided by the height of the NN
#'     histogram with 7.8125 ms (1/128 s) bins.}
#' }
#'
#' @references
#' Task Force of the European Society of Cardiology and the North American
#' Society of Pacing and Electrophysiology (1996). Heart rate variability:
#' standards of measurement, physiological interpretation and clinical use.
#' *Circulation*, 93(5), 1043-1065. \doi{10.1161/01.CIR.93.5.1043}
#'
#' Shaffer, F., & Ginsberg, J. P. (2017). An overview of heart rate variability
#' metrics and norms. *Frontiers in Public Health*, 5, 258.
#' \doi{10.3389/fpubh.2017.00258}
#'
#' @seealso [hrv_frequency()], [hrv_nonlinear()], [hrv_metrics()], [hrv_windowed()].
#'
#' @examples
#' rr <- clean_rri(sim_RRi$RRi_simulated)
#' hrv_time(rr)
#'
#' # Any numeric vector of RR intervals works
#' hrv_time(c(812, 798, 805, 830, 790, 801))
#'
#' # The usual short-term set
#' hrv_time(rr)[, c("mean_rr", "sdnn", "rmssd", "pnn50", "mean_hr")]
#'
#' # One row per phase with hrv_metrics()
#' ph <- segment_rri(clean_rri(as_rri(sim_RRi, time_unit = "min")),
#'                   breaks = c(0, 5, 10, Inf), labels = c("rest", "exercise", "recovery"))
#' hrv_metrics(ph, domains = "time", by = "segment")[, c("segment", "rmssd")]
#' @export
hrv_time <- function(x) {
  nn <- .nn_series(x)
  rr <- nn$rr
  d <- nn$diffs
  if (length(rr) < 3L) stop("At least 3 valid NN intervals are needed.", call. = FALSE)
  hr <- 60000 / rr
  bins <- seq(min(rr), max(rr) + 7.8125, by = 7.8125)

  data.frame(
    n_beats   = length(rr),
    mean_rr   = mean(rr),
    median_rr = stats::median(rr),
    sdnn      = stats::sd(rr),
    rmssd     = sqrt(mean(d^2)),
    sdsd      = stats::sd(d),
    nn50      = sum(abs(d) > 50),
    pnn50     = 100 * mean(abs(d) > 50),
    nn20      = sum(abs(d) > 20),
    pnn20     = 100 * mean(abs(d) > 20),
    cvnn      = 100 * stats::sd(rr) / mean(rr),
    mean_hr   = mean(hr),
    sd_hr     = stats::sd(hr),
    min_hr    = min(hr),
    max_hr    = max(hr),
    hti       = length(rr) / max(graphics::hist(rr, breaks = bins, plot = FALSE)$counts)
  )
}

#' Frequency-domain HRV metrics
#'
#' Integrates the power spectral density of the tachogram (see [psd_rri()]) over
#' the HRV frequency bands.
#'
#' @inheritParams psd_rri
#' @param bands Named list of frequency bands, see [hrv_bands()].
#' @param ... Further arguments passed to [psd_rri()] (`fs`, `window`,
#'   `overlap`, `detrend`, `f_max`, `n_freq`).
#'
#' @returns A one-row data frame with, for each band `b`: `b_power` (ms^2),
#'   `b_log` (natural log of the power), `b_rel` (% of total power) and
#'   `b_peak` (Hz); plus `total_power` (ms^2, from the lowest to the highest band
#'   limit), `lf_nu` and `hf_nu` (normalized units, % of LF + HF) and `lf_hf`.
#'
#' @details
#' Band power needs recordings long enough to contain several cycles of the
#' slowest band: at least 1 minute for HF, 2 minutes for LF and much longer for
#' VLF (Task Force, 1996). Use [hrv_windowed()] for non-stationary recordings.
#'
#' @references
#' Task Force of the European Society of Cardiology and the North American
#' Society of Pacing and Electrophysiology (1996). Heart rate variability:
#' standards of measurement, physiological interpretation and clinical use.
#' *Circulation*, 93(5), 1043-1065. \doi{10.1161/01.CIR.93.5.1043}
#'
#' @seealso [hrv_metrics()], [psd_rri()], [psd_ar()], [hrv_bands()].
#'
#' @examples
#' rr <- clean_rri(sim_RRi$RRi_simulated)
#' hrv_frequency(rr)
#' hrv_frequency(rr, method = "lomb")
#'
#' # Short recordings: the 5 min at rest
#' rest <- window_rri(as_rri(sim_RRi, time_unit = "min"), from = 0, to = 5)
#' hrv_frequency(clean_rri(rest))[, c("lf_nu", "hf_nu", "lf_hf")]
#'
#' # Exercise HF band and shorter Welch windows (passed to psd_rri())
#' hrv_frequency(rr, bands = hrv_bands(hf = c(0.15, 0.6)), window = 60)
#' @export
hrv_frequency <- function(x, method = c("welch", "lomb"), bands = hrv_bands(), ...) {
  method <- match.arg(method)
  if (!is.list(bands) || is.null(names(bands)) || any(names(bands) == ""))
    stop("`bands` must be a named list, see hrv_bands().", call. = FALSE)
  nn <- .nn_rri(x)
  psd <- psd_rri(nn, method = method, ...)
  bp <- .band_powers(psd, bands)

  lims <- range(unlist(bands))
  inside <- psd$freq >= lims[1] & psd$freq < lims[2]
  total <- .trapz(psd$freq[inside], psd$power[inside])

  out <- list()
  for (b in names(bands)) {
    out[[paste0(b, "_power")]] <- bp$power[[b]]
    out[[paste0(b, "_log")]]   <- log(bp$power[[b]])
    out[[paste0(b, "_rel")]]   <- 100 * bp$power[[b]] / total
    out[[paste0(b, "_peak")]]  <- bp$peak[[b]]
  }
  out$total_power <- total
  if (all(c("lf", "hf") %in% names(bands))) {
    lf <- bp$power[["lf"]]; hf <- bp$power[["hf"]]
    out$lf_nu <- 100 * lf / (lf + hf)
    out$hf_nu <- 100 * hf / (lf + hf)
    out$lf_hf <- lf / hf
  }
  as.data.frame(out)
}

#' Nonlinear HRV metrics
#'
#' Computes the Poincaré plot descriptors, sample entropy and detrended
#' fluctuation analysis (DFA) scaling exponents of an NN series.
#'
#' @inheritParams hrv_time
#' @param m Embedding dimension for sample entropy (default 2).
#' @param r Tolerance for sample entropy as a fraction of the SD of the series
#'   (default 0.2).
#' @param dfa_short,dfa_long Box-size ranges (beats) for the short-term
#'   (\eqn{\alpha_1}) and long-term (\eqn{\alpha_2}) DFA exponents.
#'
#' @returns A one-row data frame with `sd1`, `sd2` (ms), `sd1_sd2`, `ellipse_area`
#'   (\eqn{\pi \cdot SD1 \cdot SD2}, ms^2), `sampen`, `dfa_alpha1` and
#'   `dfa_alpha2`. Values that the series is too short for are `NA`.
#'
#' @details
#' * **Poincaré:** \eqn{SD1^2 = Var(\Delta RR)/2} and
#'   \eqn{SD2^2 = 2\,SDNN^2 - SD1^2} (Brennan et al., 2001).
#' * **Sample entropy:** \eqn{-\log(A/B)}, where \eqn{B} and \eqn{A} count pairs of
#'   templates of length `m` and `m + 1` within tolerance (Chebyshev distance),
#'   excluding self-matches (Richman & Moorman, 2000). Computed exactly in
#'   \eqn{O(N^2)} time, vectorized over lags.
#' * **DFA:** the integrated series is split into non-overlapping boxes (from
#'   both ends), detrended linearly in each box, and \eqn{\alpha} is the slope of
#'   \eqn{\log F(n)} on \eqn{\log n} (Peng et al., 1995).
#'
#' @references
#' Brennan, M., Palaniswami, M., & Kamen, P. (2001). Do existing measures of
#' Poincaré plot geometry reflect nonlinear features of heart rate
#' variability? *IEEE Transactions on Biomedical Engineering*, 48(11), 1342-1347.
#' \doi{10.1109/10.959330}
#'
#' Richman, J. S., & Moorman, J. R. (2000). Physiological time-series analysis
#' using approximate entropy and sample entropy. *American Journal of
#' Physiology-Heart and Circulatory Physiology*, 278(6), H2039-H2049.
#' \doi{10.1152/ajpheart.2000.278.6.H2039}
#'
#' Peng, C. K., Havlin, S., Stanley, H. E., & Goldberger, A. L. (1995).
#' Quantification of scaling exponents and crossover phenomena in nonstationary
#' heartbeat time series. *Chaos*, 5(1), 82-87. \doi{10.1063/1.166141}
#'
#' @seealso [hrv_metrics()], [plot_poincare()].
#'
#' @examples
#' rr <- clean_rri(sim_RRi$RRi_simulated)
#' hrv_nonlinear(rr)
#'
#' # Sample entropy with m = 1 and a tolerance of 0.15 SD
#' hrv_nonlinear(rr, m = 1, r = 0.15)[, "sampen"]
#'
#' # DFA over other scales
#' hrv_nonlinear(rr, dfa_short = c(4, 11), dfa_long = c(12, 48))[, c("dfa_alpha1", "dfa_alpha2")]
#'
#' # The Poincare plot behind SD1 and SD2
#' plot_poincare(rr)
#' @export
hrv_nonlinear <- function(x, m = 2L, r = 0.2, dfa_short = c(4, 16), dfa_long = c(16, 64)) {
  .check_scalar(m, "m", 1)
  .check_scalar(r, "r", 0, lower_open = TRUE)
  .check_interval(dfa_short, "dfa_short")
  .check_interval(dfa_long, "dfa_long")
  nn <- .nn_series(x)
  rr <- nn$rr
  if (length(rr) < 3L) stop("At least 3 valid NN intervals are needed.", call. = FALSE)

  sd1 <- sqrt(stats::var(nn$diffs) / 2)
  sd2 <- sqrt(max(2 * stats::var(rr) - sd1^2, 0))
  data.frame(
    sd1 = sd1, sd2 = sd2, sd1_sd2 = sd1 / sd2, ellipse_area = pi * sd1 * sd2,
    sampen = .sample_entropy(rr, as.integer(m), r * stats::sd(rr)),
    dfa_alpha1 = .dfa_alpha(rr, dfa_short),
    dfa_alpha2 = .dfa_alpha(rr, dfa_long)
  )
}

#' All HRV metrics in one call
#'
#' Binds the time-domain, frequency-domain and nonlinear metrics into one row,
#' or one row per phase with `by`.
#'
#' @inheritParams hrv_time
#' @param domains Any of `"time"`, `"frequency"` and `"nonlinear"`.
#' @param frequency_args,nonlinear_args Lists of arguments passed to
#'   [hrv_frequency()] and [hrv_nonlinear()].
#' @param by Optional name of a column of `x` that splits the recording, such
#'   as the `segment` column added by [segment_rri()]. The metrics are then
#'   computed for each value, in order, and missing values of the column are
#'   left out. A group with too few beats for a metric gets `NA`.
#'
#' @returns A one-row data frame of class `rri_hrv`, or with `by` one row per
#'   group whose first column is named after `by`. It has a
#'   [plot()][plot.rri_hrv] method, and [methods_text()] describes it.
#'
#' @seealso [hrv_windowed()] for sliding windows, [segment_rri()] to mark
#'   phases.
#'
#' @examples
#' rr <- clean_rri(sim_RRi$RRi_simulated)
#' hrv_metrics(rr)
#'
#' # Only the time domain, the fastest
#' hrv_metrics(rr, domains = "time")
#'
#' # Lomb-Scargle spectrum and a shorter entropy embedding
#' hrv_metrics(rr, frequency_args = list(method = "lomb"),
#'             nonlinear_args = list(m = 1))[, c("lf_hf", "sampen")]
#'
#' # One row per phase: rest, exercise and recovery (time in minutes here)
#' rr <- as_rri(sim_RRi$RRi_simulated, time = sim_RRi$time, time_unit = "min")
#' phases <- segment_rri(clean_rri(rr), breaks = c(0, 5, 10, Inf),
#'                       labels = c("rest", "exercise", "recovery"))
#' hrv_metrics(phases, domains = "time", by = "segment")[, c("segment", "mean_rr", "rmssd")]
#'
#' @aliases hrv
#' @export
hrv_metrics <- function(x, domains = c("time", "frequency", "nonlinear"),
                        frequency_args = list(), nonlinear_args = list(), by = NULL) {
  domains <- match.arg(domains, several.ok = TRUE)
  if (!is.list(frequency_args) || !is.list(nonlinear_args))
    stop("`frequency_args` and `nonlinear_args` must be lists.", call. = FALSE)
  if (!is.null(by)) return(.as_hrv(.hrv_by(x, by, domains, frequency_args, nonlinear_args)))
  x <- .as_rri_input(x)
  parts <- list(
    time      = if ("time" %in% domains) hrv_time(x),
    frequency = if ("frequency" %in% domains) do.call(hrv_frequency, c(list(x), frequency_args)),
    nonlinear = if ("nonlinear" %in% domains) do.call(hrv_nonlinear, c(list(x), nonlinear_args))
  )
  .as_hrv(do.call(cbind, unname(parts[!vapply(parts, is.null, logical(1))])))
}

#' hrv_metrics() for each value of a column.
#' @noRd
.hrv_by <- function(x, by, domains, frequency_args, nonlinear_args) {
  if (!is.character(by) || length(by) != 1L)
    stop("`by` must be the name of one column.", call. = FALSE)
  rri <- .as_rri_input(x)
  if (!by %in% names(rri))
    stop(sprintf("`x` has no column `%s`. Add one with segment_rri(), or name another column.", by),
         call. = FALSE)
  g <- rri[[by]]
  lev <- if (is.factor(g)) levels(droplevels(g)) else unique(as.character(g[!is.na(g)]))
  if (!length(lev)) stop(sprintf("Column `%s` has no values.", by), call. = FALSE)
  errs <- character()
  rows <- lapply(lev, function(l) {
    tryCatch(suppressWarnings(hrv_metrics(rri[!is.na(g) & as.character(g) == l, ], domains,
                                          frequency_args, nonlinear_args)),
             error = function(e) { errs <<- c(errs, conditionMessage(e)); NULL })
  })
  ok <- !vapply(rows, is.null, logical(1))
  if (!any(ok)) stop("No group had enough beats for the metrics: ", errs[1], call. = FALSE)
  na_row <- rows[[which(ok)[1]]][NA_integer_, , drop = FALSE]
  rows[!ok] <- list(na_row)
  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  key <- data.frame(lev, stringsAsFactors = FALSE)
  names(key) <- by
  if (is.factor(g)) key[[by]] <- factor(lev, levels = lev)
  cbind(key, out)
}

#' HRV metrics in sliding windows
#'
#' Computes HRV metrics in sliding time windows, to follow how variability
#' changes across rest, exercise and recovery.
#'
#' @inheritParams hrv_metrics
#' @param window Window length in seconds (default 60).
#' @param step Step between window starts in seconds (default 30).
#' @param ... Further arguments passed to [hrv_metrics()].
#'
#' @returns A data frame of class `rri_hrv_windowed` with one row per window:
#'   `start`, `end` and `mid` (in the time unit of `x`), followed by the
#'   metrics. Windows where a metric cannot be computed get `NA`. It has a
#'   [plot()][plot.rri_hrv] method, and [methods_text()] describes it.
#'
#' @seealso [hrv_metrics()], [plot.rri_hrv()], and [detect_regimes()] to find the phases from the data.
#'
#' @examples
#' rr <- as_rri(sim_RRi$RRi_simulated, time = sim_RRi$time, time_unit = "min")
#' w <- hrv_windowed(rr, window = 60, step = 30, domains = "time")
#' head(w[, c("mid", "rmssd", "sdnn")])
#'
#' # Plot RMSSD across rest, exercise and recovery
#' plot(w, metrics = c("mean_hr", "rmssd"))
#'
#' # Two-minute windows with the frequency domain
#' w2 <- hrv_windowed(clean_rri(rr), window = 120, step = 60, domains = "frequency")
#' head(w2[, c("mid", "lf_nu", "hf_nu")])
#' @export
hrv_windowed <- function(x, window = 60, step = 30, domains = "time", ...) {
  .check_scalar(window, "window", 0, lower_open = TRUE)
  .check_scalar(step, "step", 0, lower_open = TRUE)
  rri <- .as_rri_input(x)
  t <- .time_s(rri)
  scale <- if (identical(attr(rri, "time_unit"), "min")) 60 else 1
  rng <- range(t, na.rm = TRUE)
  if (diff(rng) < window) stop("The recording is shorter than `window`.", call. = FALSE)
  starts <- seq(rng[1], rng[2] - window, by = step)

  dots <- list(...)
  bad <- setdiff(names(dots), c("frequency_args", "nonlinear_args"))
  if (length(dots) && (is.null(names(dots)) || length(bad)))
    stop(sprintf("Unknown argument(s): %s. `hrv_windowed()` takes `window` and `step` (in seconds), `domains`, `frequency_args` and `nonlinear_args`.",
                 paste(if (length(bad)) bad else "unnamed", collapse = ", ")), call. = FALSE)
  errs <- character()
  rows <- lapply(starts, function(s) {
    seg <- rri[t >= s & t < s + window, ]
    tryCatch(suppressWarnings(hrv_metrics(seg, domains = domains, ...)),
             error = function(e) { errs <<- c(errs, conditionMessage(e)); NULL })
  })
  template <- rows[!vapply(rows, is.null, logical(1))]
  if (!length(template))
    stop("No window had enough beats for the metrics (", errs[1],
         "). Try a longer `window`, in seconds.", call. = FALSE)
  na_row <- template[[1]][NA_integer_, , drop = FALSE]
  rows <- lapply(rows, function(r) r %||% na_row)

  out <- do.call(rbind, rows)
  rownames(out) <- NULL
  out <- cbind(data.frame(start = starts / scale, end = (starts + window) / scale,
                          mid = (starts + window / 2) / scale), out)
  .as_hrv(out, "rri_hrv_windowed", window = window, step = step,
          time_unit = attr(rri, "time_unit") %||% "s")
}

# Internal ---------------------------------------------------------------------

#' rri object without missing values.
#' @noRd
.nn_rri <- function(x) {
  rri <- .as_rri_input(x)
  rri[is.finite(rri$RRi), ]
}

#' NN intervals and successive differences that do not span a missing beat.
#' @noRd
.nn_series <- function(x) {
  rri <- .as_rri_input(x)
  bad <- !is.finite(rri$RRi)
  rr_all <- rri$RRi
  d <- diff(rr_all)
  d <- d[!(bad[-1L] | bad[-length(bad)])]
  list(rr = rr_all[!bad], diffs = d)
}

#' Exact sample entropy (Richman & Moorman, 2000), vectorized over lags.
#' @noRd
.sample_entropy <- function(x, m, tol) {
  n <- length(x)
  if (n < m + 3L) return(NA_real_)
  A <- 0; B <- 0
  for (d in seq_len(n - m - 1L)) {
    y <- abs(x[seq_len(n - d)] - x[(1L + d):n])
    L <- n - m - d                                  # templates i = 1..L
    dm <- y[seq_len(L)]
    if (m > 1L) for (k in seq_len(m - 1L)) dm <- pmax(dm, y[seq_len(L) + k])
    B <- B + sum(dm <= tol)
    A <- A + sum(pmax(dm, y[seq_len(L) + m]) <= tol)
  }
  if (A == 0 || B == 0) return(NA_real_)
  -log(A / B)
}

#' DFA fluctuation function F(n) for one box size, boxes from both ends.
#' @noRd
.dfa_fluct <- function(profile, n) {
  N <- length(profile)
  k <- N %/% n
  idx <- c(seq_len(k * n), (N - k * n + 1L):N)
  seg <- matrix(profile[idx], nrow = n)
  tc <- seq_len(n) - (n + 1) / 2
  slope <- colSums(tc * seg) / sum(tc^2)
  res <- sweep(seg, 2L, colMeans(seg)) - outer(tc, slope)
  sqrt(mean(res^2))
}

#' DFA scaling exponent over a range of box sizes.
#' @noRd
.dfa_alpha <- function(x, range) {
  N <- length(x)
  sizes <- unique(round(exp(seq(log(range[1]), log(range[2]), length.out = 12))))
  sizes <- sizes[sizes >= 4 & sizes <= N %/% 4]
  if (length(sizes) < 3L) return(NA_real_)
  profile <- cumsum(x - mean(x))
  fl <- vapply(sizes, function(n) .dfa_fluct(profile, n), numeric(1))
  unname(stats::coef(stats::lm(log(fl) ~ log(sizes)))[2])
}
