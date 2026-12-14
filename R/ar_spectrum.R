# Autoregressive spectrum ------------------------------------------------------

#' Autoregressive (parametric) spectrum of an RR series
#'
#' Fits an autoregressive (AR) model to the evenly resampled RR series and
#' returns its spectrum, the parametric alternative to the Welch periodogram
#' used in the classic work of Pagani et al. (1986) and accepted by the Task
#' Force (1996). The AR spectrum is smooth, resolves close peaks in short
#' recordings and splits into components: each pair of complex poles of the
#' model is one oscillation, with its frequency given by the pole angle and
#' its sharpness by the pole modulus.
#'
#' The spectrum (one-sided, ms\eqn{^2}/Hz) is
#' \deqn{P(f) = \frac{2\,\sigma^2 / f_s}{\left|1 - \sum_{k=1}^{p} a_k e^{-i 2\pi f k / f_s}\right|^2}}
#' with AR coefficients \eqn{a_k}, innovation variance \eqn{\sigma^2} and
#' sampling rate \eqn{f_s}. The order is chosen by AIC unless given; the Task
#' Force suggests orders between 8 and 20 for 2-5 minute recordings.
#'
#' @inheritParams psd_rri
#' @param order Model order. `NULL` (default) chooses it by AIC up to `max_order`.
#' @param max_order Largest order considered when `order` is `NULL`.
#' @param ar_method Estimation method passed to [stats::ar()]: `"burg"`
#'   (default, stable for short series), `"yule-walker"`, `"ols"` or `"mle"`.
#'
#' @returns An object of class `rri_ar` (also an `rri_psd`, so [hrv_frequency()]
#'   style band integration and `plot()` work) with columns `freq` and `power`
#'   and attributes `order`, `coef`, `sigma2`, `aic` (AIC by order) and `poles`
#'   (a data frame with the frequency, modulus and band of each pole).
#'   `summary()` gives the band powers.
#'
#' @references
#' Pagani, M., Lombardi, F., Guzzetti, S., Rimoldi, O., Furlan, R.,
#' Pizzinelli, P., Sandrone, G., Malfatto, G., Dell'Orto, S., & Piccaluga, E.
#' (1986). Power spectral analysis of heart rate and arterial pressure
#' variabilities as a marker of sympatho-vagal interaction in man and
#' conscious dog. *Circulation Research*, 59(2), 178-193.
#' \doi{10.1161/01.RES.59.2.178}
#'
#' Task Force of the European Society of Cardiology and the North American
#' Society of Pacing and Electrophysiology (1996). Heart rate variability:
#' standards of measurement, physiological interpretation and clinical use.
#' *Circulation*, 93(5), 1043-1065. \doi{10.1161/01.CIR.93.5.1043}
#'
#' @seealso [psd_rri()] for the Welch and Lomb-Scargle spectra.
#'
#' @examples
#' rr <- simulate_ipfm(duration = 300, seed = 1)
#' ar <- psd_ar(rr)
#' ar
#' summary(ar)
#' plot(ar)
#' @aliases rri_ar
#' @export
psd_ar <- function(x, order = NULL, max_order = 20, fs = 4,
                   detrend = c("linear", "mean", "smoothness_priors"),
                   ar_method = c("burg", "yule-walker", "ols", "mle"),
                   f_max = 0.5, n_freq = 512L) {
  detrend <- match.arg(detrend)
  ar_method <- match.arg(ar_method)
  .check_scalar(fs, "fs", 0, lower_open = TRUE)
  .check_scalar(f_max, "f_max", 0, fs / 2, lower_open = TRUE)
  .check_scalar(n_freq, "n_freq", 16)
  .check_scalar(max_order, "max_order", 1)
  if (!is.null(order)) .check_scalar(order, "order", 1)
  if (!is.null(order) && order != round(order)) stop("`order` must be a whole number.", call. = FALSE)
  if (max_order != round(max_order)) stop("`max_order` must be a whole number.", call. = FALSE)
  rri <- .as_rri_input(x)
  rri <- rri[is.finite(rri$RRi), ]
  if (nrow(rri) < 20L) stop("At least 20 valid beats are needed for an AR spectrum.", call. = FALSE)
  if (detrend == "smoothness_priors") { rri <- detrend_rri(rri); detrend <- "mean" }

  rs <- resample_rri(rri, fs = fs)
  y <- .detrend_vec(rs$RRi, rs$time, detrend)
  p_max <- as.integer(order %||% max_order)
  if (p_max >= length(y) / 3)
    stop("The series is too short for this order; lower `order` or `max_order`.", call. = FALSE)
  fit <- stats::ar(y, aic = is.null(order), order.max = p_max, method = ar_method,
                   demean = TRUE)
  if (fit$order < 1L) {   # white noise: keep a first-order model so the poles exist
    fit <- stats::ar(y, aic = FALSE, order.max = 1L, method = ar_method, demean = TRUE)
  }
  a <- as.numeric(fit$ar); p <- length(a); s2 <- fit$var.pred

  freq <- seq(0, f_max, length.out = as.integer(n_freq))
  z <- exp(-1i * 2 * pi * outer(freq / fs, seq_len(p)))
  den <- Mod(1 - z %*% a)^2
  power <- as.numeric(2 * s2 / fs / den)

  roots <- polyroot(c(-rev(a), 1))
  pf <- Arg(roots) * fs / (2 * pi)
  poles <- data.frame(freq = abs(pf), modulus = Mod(roots), real = Re(roots), imag = Im(roots))
  poles <- poles[pf >= 0, , drop = FALSE]          # one of each conjugate pair
  poles$band <- .which_band(poles$freq, hrv_bands())
  poles <- poles[order(poles$freq), , drop = FALSE]; rownames(poles) <- NULL

  out <- data.frame(freq = freq, power = power)
  attr(out, "method") <- "ar"
  attr(out, "order") <- p
  attr(out, "coef") <- a
  attr(out, "sigma2") <- s2
  attr(out, "aic") <- if (!is.null(fit$aic) && is.null(order)) fit$aic else NULL
  attr(out, "poles") <- poles
  attr(out, "fs") <- fs
  class(out) <- c("rri_ar", "rri_psd", "data.frame")
  out
}

#' Band a frequency falls in (internal).
#' @noRd
.which_band <- function(f, bands) {
  out <- rep(NA_character_, length(f))
  for (b in names(bands)) out[f >= bands[[b]][1] & f < bands[[b]][2]] <- toupper(b)
  out
}

#' @export
print.rri_ar <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat(sprintf("<rri_ar> autoregressive spectrum, order %d (%s)\n", attr(x, "order"),
              if (is.null(attr(x, "aic"))) "fixed" else "chosen by AIC"))
  pl <- attr(x, "poles"); pl <- pl[!is.na(pl$band), , drop = FALSE]
  if (nrow(pl)) {
    cat("  Poles in the HRV bands:\n")
    print(.round_df(pl[, c("band", "freq", "modulus")], 3), row.names = FALSE)
  }
  bp <- summary(x)
  cat(sprintf("  LF %.0f ms^2, HF %.0f ms^2, LF/HF %.2f\n",
              bp$power[bp$band == "LF"], bp$power[bp$band == "HF"],
              bp$power[bp$band == "LF"] / bp$power[bp$band == "HF"]))
  invisible(x)
}

#' @rdname psd_ar
#' @param object An `rri_ar` object.
#' @param bands Frequency bands, see [hrv_bands()].
#' @param ... Unused.
#' @export
summary.rri_ar <- function(object, bands = hrv_bands(), ...) {
  .check_dots(..., .fn = "summary")
  bp <- .band_powers(object, bands)
  tot <- sum(bp$power, na.rm = TRUE)
  lfhf <- bp$power[names(bands) %in% c("lf", "hf")]
  data.frame(band = toupper(names(bands)), power = unname(bp$power),
             peak = unname(bp$peak), relative = unname(bp$power) / tot,
             normalised = ifelse(names(bands) %in% c("lf", "hf"),
                                 unname(bp$power) / sum(lfhf, na.rm = TRUE), NA_real_))
}

#' Plot an autoregressive spectrum
#'
#' The spectrum, with the HRV bands shaded, beside the poles of the model on
#' the unit circle. Poles close to the circle are sharp oscillations; their
#' angle gives the frequency.
#'
#' @param x An `rri_ar` object from [psd_ar()].
#' @param which Panels: `"spectrum"` and `"poles"`.
#' @inheritParams plot.rri_psd
#' @returns A `ggplot`/patchwork object.
#' @examples
#' plot(psd_ar(simulate_ipfm(duration = 300, seed = 1)))
#' @export
plot.rri_ar <- function(x, which = c("spectrum", "poles"), bands = hrv_bands(),
                        log = FALSE, max_freq = NULL, ...) {
  .check_dots(..., .fn = "plot")
  which <- match.arg(which, several.ok = TRUE)
  col <- cardio_colors()
  p_s <- p_p <- NULL
  if ("spectrum" %in% which) {
    p_s <- plot.rri_psd(x, bands = bands, log = log, max_freq = max_freq)
  }
  if ("poles" %in% which) {
    pl <- attr(x, "poles")
    pl$band <- ifelse(is.na(pl$band), "other", pl$band)
    pal <- c(VLF = col[["vlf"]], LF = col[["lf"]], HF = col[["hf"]], other = col[["neutral"]])
    th <- seq(0, 2 * pi, length.out = 361)
    circ <- data.frame(x = cos(th), y = sin(th))
    mirror <- pl; mirror$imag <- -mirror$imag
    both <- rbind(pl, mirror)
    p_p <- ggplot2::ggplot(both, ggplot2::aes(.data$real, .data$imag)) +
      ggplot2::geom_path(data = circ, ggplot2::aes(.data$x, .data$y), colour = "grey70") +
      ggplot2::geom_hline(yintercept = 0, colour = "grey85") +
      ggplot2::geom_vline(xintercept = 0, colour = "grey85") +
      ggplot2::geom_point(ggplot2::aes(colour = .data$band), size = 2.2) +
      ggplot2::scale_colour_manual(values = pal, breaks = intersect(names(pal), unique(both$band))) +
      ggplot2::coord_equal(xlim = c(-1.05, 1.05), ylim = c(-1.05, 1.05)) +
      ggplot2::labs(title = "Poles of the model", subtitle = sprintf("Order %d", attr(x, "order")),
                    x = "Real", y = "Imaginary", colour = NULL) +
      .cardio_theme()
  }
  if (is.null(p_p)) return(.draw(p_s))
  if (is.null(p_s)) return(.draw(p_p))
  .draw(patchwork::wrap_plots(p_s, p_p, widths = c(1.7, 1)))
}
