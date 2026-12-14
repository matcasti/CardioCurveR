#' Detect changes of regime in an RR series
#'
#' Splits a recording into stretches where the RR intervals keep a stable level
#' (and, by default, a stable variability), and finds the moments where they
#' change: the start of exercise, a change of workload, a posture change, the
#' recovery, or a spontaneous shift during a long recording. No protocol times
#' are needed.
#'
#' Three methods are available:
#' \describe{
#'   \item{`"pelt"` (default)}{Pruned exact linear time search (Killick et al.,
#'     2012). It finds the segmentation with the lowest penalised Gaussian cost
#'     exactly, in about linear time.}
#'   \item{`"binseg"`}{Binary segmentation (Scott & Knott, 1974). Splits the
#'     series one change at a time; approximate but easy to cap with
#'     `max_changes`.}
#'   \item{`"hmm"`}{A Markov-switching autoregression (Hamilton, 1989): a
#'     hidden Markov model (Rabiner, 1989) whose states have their own level
#'     and variability, with a shared AR(1) term for the beat-to-beat
#'     memory. It is fitted by expectation-maximisation and decoded with the
#'     Viterbi algorithm. Unlike the two searches, a state can recur: rest,
#'     exercise and a second rest share the same regime. Without `n_regimes`,
#'     1 to 4 states are compared by BIC, so a recording without changes keeps
#'     a single regime.}
#' }
#'
#' RR intervals are autocorrelated, which makes a plain likelihood see change
#' where there is only slow drift. With `adjust_autocorrelation = TRUE` the
#' penalty is multiplied by \eqn{(1 + \phi)/(1 - \phi)}, where \eqn{\phi} is
#' the lag-one autocorrelation left after removing a running median as long as
#' `min_length`. This is the factor by which autocorrelation inflates the
#' variance of a segment mean. `min_length` also stops segments shorter than a
#' physiologically meaningful stretch.
#'
#' Both searches model each segment as a constant level, so a gradual change,
#' such as the drop at the start of exercise, shows up as a few short steps.
#' A longer `min_length`, a larger penalty, or `method = "hmm"` groups them.
#'
#' For `"pelt"` and `"binseg"` each segment is its own regime unless
#' `n_regimes` is given; then segments with similar levels are grouped by an
#' exact one-dimensional k-means on the segment means, weighted by the number
#' of beats. Regimes are numbered from the slowest heart rate (`R1`, longest
#' RR) to the fastest.
#'
#' @param x An `rri` object, a data frame with time and RR columns, or a
#'   numeric vector of RR intervals. Clean artifacts first ([clean_rri()]): an
#'   uncorrected ectopic beat can look like a short regime.
#' @param method `"pelt"`, `"binseg"` or `"hmm"`, see Details.
#' @param change_in `"meanvar"` (default) looks for changes in level and
#'   variability; `"mean"` for changes in level only.
#' @param signal Look for changes in the RR intervals (`"rr"`, default) or in
#'   the heart rate (`"hr"`).
#' @param penalty Cost added for each change: `"mbic"` (default, modified BIC
#'   of Zhang & Siegmund, 2007), `"bic"`, `"aic"`, or a positive number on the
#'   scale of \eqn{-2} log-likelihood. Larger values find fewer changes. A
#'   number is used as given, without the autocorrelation factor.
#' @param min_length Shortest segment, in seconds (default 30).
#' @param n_regimes Number of regimes. For `"hmm"`, the number of states
#'   (`NULL` compares 1 to 4 by BIC). For `"pelt"` and `"binseg"`, the number of
#'   groups of segments (`NULL` keeps each segment apart).
#' @param max_changes Largest number of change points for `"binseg"`
#'   (default: no limit besides the penalty).
#' @param adjust_autocorrelation Scale the penalty for autocorrelation (see
#'   Details).
#' @param time Beat times when `x` is a numeric vector (see [as_rri()]).
#'
#' @returns An object of class `rri_regimes`, a list with:
#'   \describe{
#'     \item{data}{The recording as an `rri` object with three more columns:
#'       `segment` and `regime` (factors) and `level`, the mean RR interval
#'       (ms) of the beat's segment.}
#'     \item{segments}{One row per segment: `segment`, `regime`, `start`, `end`
#'       (in the time unit of the recording), `duration_s`, `n_beats`,
#'       `mean_rr`, `sd_rr`, `rmssd` and `mean_hr`.}
#'     \item{regimes}{One row per regime with its number of segments, total
#'       time, share of the recording and pooled RR mean and SD.}
#'     \item{changepoints}{Times of the changes, in the time unit of the
#'       recording.}
#'     \item{settings}{Method, cost, penalty per change, autocorrelation factor
#'       and minimum length used.}
#'     \item{hmm}{For `method = "hmm"`: state means and SDs, the AR(1)
#'       coefficient, the transition matrix, the log-likelihood and the BIC of
#'       each number of states tried.}
#'   }
#'   Methods: `print()`, `summary()`, `plot()` and [tidy_fit()]. The
#'   segments can be passed to [segment_rri()] as `breaks`, and the `data`
#'   element to [hrv_metrics()] with `by = "segment"` or `by = "regime"`.
#'
#' @references
#' Killick, R., Fearnhead, P., & Eckley, I. A. (2012). Optimal detection of
#' changepoints with a linear computational cost. *Journal of the American
#' Statistical Association*, 107(500), 1590-1598.
#' \doi{10.1080/01621459.2012.737745}
#'
#' Scott, A. J., & Knott, M. (1974). A cluster analysis method for grouping
#' means in the analysis of variance. *Biometrics*, 30(3), 507-512.
#' \doi{10.2307/2529204}
#'
#' Zhang, N. R., & Siegmund, D. O. (2007). A modified Bayes information
#' criterion with applications to the analysis of comparative genomic
#' hybridization data. *Biometrics*, 63(1), 22-32.
#' \doi{10.1111/j.1541-0420.2006.00662.x}
#'
#' Hamilton, J. D. (1989). A new approach to the economic analysis of
#' nonstationary time series and the business cycle. *Econometrica*, 57(2),
#' 357-384. \doi{10.2307/1912559}
#'
#' Rabiner, L. R. (1989). A tutorial on hidden Markov models and selected
#' applications in speech recognition. *Proceedings of the IEEE*, 77(2),
#' 257-286. \doi{10.1109/5.18626}
#'
#' @seealso [segment_rri()] to cut a recording at known times,
#'   [estimate_RRi_curve()] for a smooth model of rest, exercise and recovery,
#'   and `vignette("regimes", package = "CardioCurveR")` on the website.
#'
#' @examples
#' rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
#' reg <- detect_regimes(rr)
#' reg
#' plot(reg)
#'
#' # The segments as a table, and HRV for each one
#' reg$segments
#' hrv_metrics(reg$data, by = "segment", domains = "time")[, c("segment", "mean_rr", "rmssd")]
#'
#' # Three recurring regimes with a hidden Markov model
#' hmm <- detect_regimes(rr, method = "hmm", n_regimes = 3)
#' hmm$regimes
#' plot(hmm)
#'
#' # Fewer, longer segments: a larger penalty or a longer minimum
#' detect_regimes(rr, min_length = 120)$changepoints
#'
#' # Cut the recording at the changes found
#' head(segment_rri(rr, breaks = reg))
#' @aliases rri_regimes
#' @export
detect_regimes <- function(x, method = c("pelt", "binseg", "hmm"),
                           change_in = c("meanvar", "mean"), signal = c("rr", "hr"),
                           penalty = "mbic", min_length = 30, n_regimes = NULL,
                           max_changes = NULL, adjust_autocorrelation = TRUE, time = NULL) {
  method <- match.arg(method)
  change_in <- match.arg(change_in)
  signal <- match.arg(signal)
  .check_scalar(min_length, "min_length", lower = 0, lower_open = TRUE)
  .check_flag(adjust_autocorrelation, "adjust_autocorrelation")
  if (!is.null(n_regimes)) .check_scalar(n_regimes, "n_regimes", lower = 1)
  if (!is.null(max_changes)) .check_scalar(max_changes, "max_changes", lower = 0)
  if (is.character(penalty)) {
    if (length(penalty) != 1L || !penalty %in% c("mbic", "bic", "aic"))
      stop('`penalty` must be "mbic", "bic", "aic" or a positive number.', call. = FALSE)
  } else {
    .check_scalar(penalty, "penalty", lower = 0, lower_open = TRUE)
  }
  if (method == "hmm" && !is.null(max_changes))
    warning("`max_changes` is used only by method = \"binseg\".", call. = FALSE)

  rri <- if (is.null(time)) .as_rri_input(x) else as_rri(x, time = time)
  t_all <- .time_s(rri)
  ok <- is.finite(rri$RRi) & is.finite(t_all)
  if (sum(ok) < 10L)
    stop("At least 10 valid beats are needed to look for regimes.", call. = FALSE)
  t <- t_all[ok]
  rr <- rri$RRi[ok]
  if (is.unsorted(t))
    stop(paste("Beat times must be increasing. For a table with several recordings, run",
               "detect_regimes() on each one, e.g. lapply(split(d, d$id), detect_regimes)."),
         call. = FALSE)
  if (!"artifact" %in% names(rri) && length(rr) >= 30L) {
    flag <- tryCatch(detect_artifacts(rri), error = function(e) NULL)
    pct <- if (is.logical(flag)) 100 * mean(flag, na.rm = TRUE) else 0
    if (is.finite(pct) && pct > 2)
      message(sprintf(paste("%.1f%% of beats look like artifacts, which appear as short bursts",
                            "of variability. Clean the series first, e.g.",
                            "detect_regimes(clean_rri(x))."), pct))
  }
  y <- if (signal == "hr") 60000 / rr else rr
  n <- length(y)
  minseg <- max(3L, as.integer(ceiling(min_length / (stats::median(rr) / 1000))))
  # Boundary times: start of each beat, then the end of the last one
  tb <- c(t, t[n] + rr[n] / 1000)
  too_short <- (tb[n + 1L] - tb[1]) < 2 * min_length
  if (too_short)
    warning(sprintf("`min_length` (%g s) leaves room for no change in a %.0f s recording.",
                    min_length, diff(range(t))), call. = FALSE)

  ac <- .regime_autocorrelation(y, minseg)
  factor <- if (adjust_autocorrelation) (1 + ac$phi) / (1 - ac$phi) else 1
  k <- if (change_in == "mean") 2 else 3
  pen <- if (is.numeric(penalty)) penalty else
    factor * switch(penalty, mbic = (k + 1) * log(n), bic = k * log(n), aic = 2 * k)
  sigma2 <- ac$sigma2
  vfloor <- max(1e-8, 1e-4 * stats::var(y))
  cost_type <- if (change_in == "mean") 0L else 1L

  hmm <- NULL
  if (method == "pelt") {
    cps <- if (too_short) integer() else
      regimes_pelt_cpp(y - mean(y), tb, min_length, 3L, pen, cost_type, sigma2, vfloor)
    seg <- .runs_from_cps(cps, n)
  } else if (method == "binseg") {
    cps <- .binseg(y - mean(y), tb, min_length, pen, cost_type, sigma2, vfloor,
                   max_changes %||% Inf)
    seg <- .runs_from_cps(cps, n)
  } else {
    hmm <- .regime_hmm(y, n_regimes, tb, min_length, change_in)
    seg <- .runs_from_cps(which(diff(hmm$path) != 0L), n)
  }

  # Regime of each segment
  seg_mean <- tapply(y, seg, mean)
  seg_n <- tabulate(seg)
  if (method == "hmm") {
    state <- hmm$path[!duplicated(seg)]
    reg <- .rank_regimes(state, tapply(rr, hmm$path, mean)[as.character(sort(unique(hmm$path)))],
                         sort(unique(hmm$path)))
    hmm <- .label_hmm_states(hmm, state, reg)
  } else if (!is.null(n_regimes) && n_regimes < length(seg_mean)) {
    cl <- .kmeans_1d(as.numeric(seg_mean), seg_n, as.integer(n_regimes))
    cl_rr <- tapply(rr, cl[seg], mean)
    reg <- .rank_regimes(cl, cl_rr, as.integer(names(cl_rr)))
  } else {
    reg <- .rank_regimes(seq_along(seg_mean), tapply(rr, seg, mean), seq_along(seg_mean))
  }

  .regimes_object(rri, ok, t, rr, seg, reg, method, change_in, signal, pen, ac$phi, factor,
                  min_length, minseg, penalty, hmm)
}

# Lag-one autocorrelation and noise variance after removing a running median
# as long as the shortest segment.
.regime_autocorrelation <- function(y, minseg) {
  w <- min(length(y) - (1L - length(y) %% 2L), 2L * (minseg %/% 2L) + 1L)
  w <- max(3L, w)
  r <- y - stats::runmed(y, w, endrule = "median")
  phi <- if (length(r) > 3L && stats::sd(r) > 0) stats::cor(r[-1], r[-length(r)]) else 0
  if (!is.finite(phi)) phi <- 0
  phi <- min(max(phi, 0), 0.9)
  s2 <- stats::var(r)
  if (!is.finite(s2) || s2 <= 0) s2 <- max(stats::var(y), 1e-8)
  list(phi = phi, sigma2 = s2)
}

.runs_from_cps <- function(cps, n) {
  b <- c(0L, as.integer(cps), n)
  rep.int(seq_len(length(b) - 1L), diff(b))
}

# Binary segmentation with Gaussian costs from cumulative sums.
.binseg <- function(y, tb, min_length, pen, type, sigma2, vfloor, max_changes) {
  n <- length(y)
  S1 <- c(0, cumsum(y)); S2 <- c(0, cumsum(y^2))
  cost <- function(s, t) {
    m <- t - s; a <- S1[t + 1] - S1[s + 1]; b <- S2[t + 1] - S2[s + 1]
    rss <- pmax(b - a^2 / m, 0)
    if (type == 0L) rss / sigma2 else m * log(pmax(rss / m, vfloor))
  }
  best_split <- function(s, t) {
    if (t - s < 6L) return(c(gain = -Inf, at = NA))
    u <- seq.int(s + 3L, t - 3L)
    u <- u[tb[u + 1] - tb[s + 1] >= min_length & tb[t + 1] - tb[u + 1] >= min_length]
    if (!length(u)) return(c(gain = -Inf, at = NA))
    g <- cost(s, t) - cost(s, u) - cost(u, t)
    i <- which.max(g)
    c(gain = g[i], at = u[i])
  }
  segs <- list(c(0L, n))
  cand <- list(best_split(0L, n))
  cps <- integer()
  while (length(cps) < max_changes) {
    gains <- vapply(cand, `[[`, numeric(1), "gain")
    j <- which.max(gains)
    if (!length(j) || !is.finite(gains[j]) || gains[j] <= pen) break
    at <- as.integer(cand[[j]][["at"]]); s <- segs[[j]][1]; t <- segs[[j]][2]
    cps <- c(cps, at)
    segs <- c(segs[-j], list(c(s, at), c(at, t)))
    cand <- c(cand[-j], list(best_split(s, at), best_split(at, t)))
  }
  sort(cps)
}

# Markov-switching model, EM + Viterbi, with runs shorter than min_length
# merged into their closest neighbour.
.regime_hmm <- function(y, n_regimes, tb, min_length, change_in) {
  n <- length(y)
  Ks <- if (is.null(n_regimes)) 1:4 else as.integer(n_regimes)
  Ks <- Ks[Ks <= max(1L, floor((tb[n + 1L] - tb[1]) / min_length))]
  if (!length(Ks)) Ks <- 1L
  fits <- lapply(Ks, function(K) .hmm_em(y, K, change_in))
  npar <- vapply(Ks, function(K) K * (K - 1) + K + (if (change_in == "mean") 1 else K) + 1 + (K - 1),
                 numeric(1))
  bic <- -2 * vapply(fits, `[[`, numeric(1), "loglik") + npar * log(n - 1)
  best <- fits[[which.min(bic)]]
  path <- if (best$K == 1L) rep(1L, n - 1L) else
    regimes_viterbi_cpp(best$logB, log(best$A), log(best$pi))
  path <- .merge_short_runs(c(path[1], path), tb, min_length, best$mu)
  best$path <- path
  best$bic <- data.frame(n_regimes = Ks, bic = bic)
  best$chosen_by_bic <- is.null(n_regimes) && length(Ks) > 1L
  best
}

# Order the states of the fitted model as the regimes (R1 = longest RR) and name
# them; a state that no segment kept after merging is listed last as unused.
.label_hmm_states <- function(hmm, state, reg) {
  K <- length(hmm$mu)
  lab_of <- as.character(reg)[!duplicated(state)]
  names(lab_of) <- state[!duplicated(state)]
  lbl <- vapply(seq_len(K), function(k) lab_of[as.character(k)] %||% NA_character_, character(1))
  pos <- match(lbl, levels(reg))
  o <- order(is.na(pos), pos, -hmm$mu)
  lbl[is.na(lbl)] <- paste0("unused", seq_len(sum(is.na(lbl))))
  lbl <- lbl[o]
  A <- hmm$A[o, o, drop = FALSE]
  dimnames(A) <- list(from = lbl, to = lbl)
  hmm$A <- A
  hmm$mu <- stats::setNames(hmm$mu[o], lbl)
  hmm$sd <- stats::setNames(rep_len(hmm$sd, K)[o], lbl)
  hmm
}

# Markov-switching AR(1) with a switching intercept (Hamilton, 1989):
# y[t] = c[k] + phi * y[t - 1] + e, e ~ N(0, s[k]^2); the regime mean is
# c[k] / (1 - phi). The emission depends on the current state only, so the
# usual forward-backward recursions apply.
.hmm_em <- function(y, K, change_in, maxit = 200L, tol = 1e-7) {
  yc <- y[-1]; yl <- y[-length(y)]; n <- length(yc)
  dens <- function(c, phi, s) vapply(seq_len(K), function(k)
    stats::dnorm(yc, c[k] + phi * yl, s[k], log = TRUE), numeric(n))
  r0 <- y - stats::runmed(y, max(3L, 2L * (min(length(y), 61L) %/% 2L) - 1L))
  phi <- if (stats::sd(r0) > 0) stats::cor(r0[-1], r0[-length(r0)]) else 0
  phi <- min(max(phi, 0), 0.95)
  mu <- as.numeric(stats::quantile(y, (seq_len(K) - 0.5) / K))
  c <- mu * (1 - phi)
  vmin <- 1e-4 * stats::var(y) + 1e-8
  s <- pmax(rep(stats::sd(yc - phi * yl) / sqrt(K), K), sqrt(vmin))
  A <- if (K == 1L) matrix(1) else { a <- matrix(0.002 / (K - 1), K, K); diag(a) <- 0.998; a }
  p0 <- rep(1 / K, K)
  vmin <- 1e-4 * stats::var(y) + 1e-8
  ll_old <- -Inf
  for (it in seq_len(maxit)) {
    logB <- dens(c, phi, s)
    if (K == 1L) {
      g <- matrix(1, n, 1); ll <- sum(logB); xi <- matrix(n - 1)
    } else {
      fb <- regimes_hmm_fb_cpp(logB, log(A), log(p0))
      g <- fb$gamma; ll <- fb$loglik; xi <- fb$xi
    }
    w <- colSums(g) + 1e-10
    for (inner in 1:3) {
      c <- as.numeric(crossprod(g, yc - phi * yl)) / w
      wt <- g %*% (1 / s^2)
      res <- yc - as.numeric(g %*% (c / s^2)) / as.numeric(wt)
      phi_new <- sum(wt * res * yl) / sum(wt * yl^2)
      phi <- if (is.finite(phi_new)) min(max(phi_new, 0), 0.995) else phi
    }
    e2 <- vapply(seq_len(K), function(k) sum(g[, k] * (yc - c[k] - phi * yl)^2) / w[k], numeric(1))
    if (change_in == "mean") e2 <- rep(sum(e2 * w) / sum(w), K)
    s <- sqrt(pmax(e2, vmin))
    if (K > 1L) {
      A <- xi + 1e-8; A <- A / rowSums(A)
      p0 <- pmax(g[1, ], 1e-10); p0 <- p0 / sum(p0)
    }
    if (!is.finite(ll) || abs(ll - ll_old) < tol * abs(ll)) break
    ll_old <- ll
  }
  logB <- dens(c, phi, s)
  ll <- if (K == 1L) sum(logB) else regimes_hmm_fb_cpp(logB, log(A), log(p0))$loglik
  list(mu = c / (1 - phi), sd = s / sqrt(1 - phi^2), phi = phi, A = A, pi = p0,
       loglik = ll, logB = logB, K = K, iterations = it)
}

.merge_short_runs <- function(path, tb, min_length, mu) {
  repeat {
    r <- rle(path)
    end <- cumsum(r$lengths); start <- c(1L, end[-length(end)] + 1L)
    dur <- tb[end + 1L] - tb[start]
    if (length(r$lengths) <= 1L || all(dur >= min_length)) break
    i <- which.min(dur)
    nb <- c(if (i > 1L) i - 1L, if (i < length(r$lengths)) i + 1L)
    to <- nb[which.min(abs(mu[r$values[nb]] - mu[r$values[i]]))]
    r$values[i] <- r$values[to]
    path <- inverse.rle(r)
  }
  path
}

# Exact weighted 1-D k-means by dynamic programming on sorted values.
.kmeans_1d <- function(v, w, K) {
  o <- order(v); x <- v[o]; ww <- w[o]; m <- length(x)
  K <- min(K, m)
  sse <- function(i, j) {
    xi <- x[i:j]; wi <- ww[i:j]; mm <- sum(wi * xi) / sum(wi); sum(wi * (xi - mm)^2)
  }
  D <- matrix(Inf, K, m); B <- matrix(0L, K, m)
  for (j in seq_len(m)) D[1, j] <- sse(1L, j)
  if (K > 1L) for (k in 2:K) for (j in k:m) {
    c <- vapply(k:j, function(i) D[k - 1L, i - 1L] + sse(i, j), numeric(1))
    D[k, j] <- min(c); B[k, j] <- (k:j)[which.min(c)]
  }
  cl <- integer(m); j <- m
  for (k in K:1) {
    i <- if (k == 1L) 1L else B[k, j]
    cl[i:j] <- k; j <- i - 1L
  }
  out <- integer(m); out[o] <- cl
  out
}

# Map raw group ids to labels R1..RK ordered from the longest mean RR.
.rank_regimes <- function(ids, mean_rr, levels_ids) {
  ord <- levels_ids[order(-as.numeric(mean_rr))]
  lab <- paste0("R", seq_along(ord))
  factor(lab[match(ids, ord)], levels = lab)
}

.regimes_object <- function(rri, ok, t, rr, seg, reg, method, change_in, signal, pen, phi,
                            factor, min_length, minseg, penalty, hmm) {
  unit <- attr(rri, "time_unit") %||% "s"
  k <- if (identical(unit, "min")) 60 else 1
  nseg <- max(seg)
  seg_lab <- paste0("S", seq_len(nseg))
  reg_seg <- droplevels(reg[seq_len(nseg)])
  reg <- reg_seg
  first <- which(!duplicated(seg))
  tb <- c(t, t[length(t)] + rr[length(rr)] / 1000)
  tu <- rri$time[ok]
  starts_u <- tu[first]
  segments <- data.frame(
    segment = factor(seg_lab, levels = seg_lab),
    regime = reg_seg,
    start = starts_u, end = c(starts_u[-1], max(tu)),
    duration_s = tb[c(first[-1], length(t) + 1L)] - tb[first],
    n_beats = tabulate(seg, nseg),
    mean_rr = as.numeric(tapply(rr, seg, mean)),
    sd_rr = as.numeric(tapply(rr, seg, stats::sd)),
    rmssd = as.numeric(tapply(rr, seg, function(v) sqrt(mean(diff(v)^2)))),
    mean_hr = as.numeric(tapply(60000 / rr, seg, mean)),
    stringsAsFactors = FALSE)
  # Every beat of the recording, invalid ones included, gets the segment of its time
  idx <- findInterval(rri$time, starts_u)
  idx[idx < 1L] <- 1L
  data <- rri
  data$segment <- factor(seg_lab[idx], levels = seg_lab)
  data$regime <- factor(as.character(reg_seg)[idx], levels = levels(reg))
  data$level <- segments$mean_rr[idx]
  rs <- split(seq_along(rr), reg_seg[seg])
  regimes <- data.frame(
    regime = factor(names(rs), levels = levels(reg)),
    n_segments = as.integer(table(factor(reg_seg, levels = levels(reg)))[names(rs)]),
    duration_s = vapply(names(rs), function(r) sum(segments$duration_s[reg_seg == r]), numeric(1)),
    share = vapply(names(rs), function(r) sum(segments$duration_s[reg_seg == r]), numeric(1)) /
      sum(segments$duration_s),
    mean_rr = vapply(rs, function(i) mean(rr[i]), numeric(1)),
    sd_rr = vapply(rs, function(i) stats::sd(rr[i]), numeric(1)),
    row.names = NULL)
  regimes <- regimes[order(regimes$regime), ]
  rownames(regimes) <- NULL
  structure(list(
    data = data, segments = segments, regimes = regimes,
    changepoints = starts_u[-1],
    settings = list(method = method, change_in = change_in, signal = signal,
                    penalty = if (is.numeric(penalty)) "user" else penalty,
                    penalty_value = pen, phi = phi, autocorrelation_factor = factor,
                    min_length = min_length, time_unit = unit),
    hmm = if (is.null(hmm)) NULL else
      list(mean = hmm$mu, sd = hmm$sd, ar = hmm$phi, transition = hmm$A, loglik = hmm$loglik,
           bic = hmm$bic, chosen_by_bic = isTRUE(hmm$chosen_by_bic))),
    class = "rri_regimes")
}

.regime_method_label <- function(s) {
  m <- switch(s$method, pelt = "PELT", binseg = "binary segmentation", hmm = "hidden Markov model")
  ch <- if (s$change_in == "mean") "level" else "level and variability"
  sprintf("%s, changes in %s of %s", m, ch, if (s$signal == "hr") "heart rate" else "RR intervals")
}

#' Methods for regime detection results
#'
#' @param x,object An `rri_regimes` object from [detect_regimes()].
#' @param y Plot RR intervals (`"rr"`, ms) or heart rate (`"hr"`, bpm).
#' @param ... Not used; a misspelled argument gives a warning.
#'
#' @returns `print()` returns `x` invisibly; `summary()` returns a list with
#'   the settings, segments and regimes; `plot()` returns a `ggplot` object
#'   with the signal, a shaded band per segment coloured by regime, the level
#'   of each segment and dashed lines at the changes.
#'
#' @examples
#' reg <- detect_regimes(clean_rri(as_rri(sim_RRi, time_unit = "min")), n_regimes = 3)
#' print(reg)
#' summary(reg)
#' plot(reg)
#' plot(reg, y = "hr") + ggplot2::labs(title = "Exercise test")
#' @name rri_regimes-methods
NULL

#' @rdname rri_regimes-methods
#' @export
print.rri_regimes <- function(x, ...) {
  .check_dots(..., .fn = "print")
  s <- x$settings
  cp <- x$changepoints
  cat(sprintf("<rri_regimes> %s\n", .regime_method_label(s)))
  cat(sprintf("  %d segment(s), %d regime(s); %d change(s)%s\n", nrow(x$segments),
              nrow(x$regimes), length(cp),
              if (length(cp)) paste0(" at ", paste(format(round(cp, 2)), collapse = ", "),
                                     " ", s$time_unit) else ""))
  if (s$method == "hmm") {
    b <- x$hmm$bic
    cat(sprintf("  Shortest segment %g s; %d state(s)%s; AR(1) coefficient %.2f\n",
                s$min_length, length(x$hmm$mean),
                if (nrow(b) > 1L) sprintf(" chosen by BIC among %s", paste(b$n_regimes, collapse = ", ")) else "",
                x$hmm$ar))
  } else {
    cat(sprintf("  Shortest segment %g s; penalty %.1f per change (autocorrelation factor %.2f)\n",
                s$min_length, s$penalty_value, s$autocorrelation_factor))
  }
  tab <- x$segments
  tab[c("start", "end")] <- lapply(tab[c("start", "end")], round, 2)
  tab[c("duration_s", "mean_rr", "sd_rr", "rmssd", "mean_hr")] <-
    lapply(tab[c("duration_s", "mean_rr", "sd_rr", "rmssd", "mean_hr")], round, 1)
  print(tab, row.names = FALSE)
  invisible(x)
}

#' @rdname rri_regimes-methods
#' @export
summary.rri_regimes <- function(object, ...) {
  .check_dots(..., .fn = "summary")
  structure(list(settings = object$settings, segments = object$segments,
                 regimes = object$regimes, hmm = object$hmm),
            class = "summary.rri_regimes")
}

#' @export
print.summary.rri_regimes <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat(sprintf("Regimes: %s\n\n", .regime_method_label(x$settings)))
  cat("Segments\n")
  print(x$segments, row.names = FALSE, digits = 4)
  cat("\nRegimes\n")
  print(x$regimes, row.names = FALSE, digits = 4)
  if (!is.null(x$hmm)) {
    cat("\nTransition probabilities from one beat to the next (rows: from, columns: to)\n")
    print(round(x$hmm$transition, 4))
  }
  invisible(x)
}

#' Colours for regimes (Okabe-Ito, recycled).
#' @noRd
.regime_colors <- function(n) {
  base <- getOption("CardioCurveR.regime_colors") %||%
    c("#0072B2", "#E69F00", "#009E73", "#CC79A7", "#56B4E9", "#D55E00", "#F0E442", "#999999")
  rep_len(base, n)
}

#' @rdname rri_regimes-methods
#' @export
plot.rri_regimes <- function(x, y = c("rr", "hr"), ...) {
  .check_dots(..., .fn = "plot")
  y <- match.arg(y)
  col <- cardio_colors()
  tr <- function(v) if (y == "hr") 60000 / v else v
  d <- x$data[is.finite(x$data$RRi), ]
  s <- x$segments
  sig <- data.frame(time = d$time, value = tr(d$RRi))
  lev <- data.frame(start = s$start, end = s$end, value = tr(s$mean_rr), regime = s$regime)
  rect <- data.frame(start = s$start, end = s$end, regime = s$regime)
  grouped <- nrow(x$regimes) < nrow(s)
  pal <- stats::setNames(.regime_colors(nlevels(s$regime)), levels(s$regime))
  p <- ggplot2::ggplot() +
    ggplot2::geom_rect(data = rect, ggplot2::aes(xmin = .data$start, xmax = .data$end,
                                                 ymin = -Inf, ymax = Inf, fill = .data$regime),
                       alpha = 0.14) +
    ggplot2::geom_line(data = sig, ggplot2::aes(.data$time, .data$value),
                       colour = col[["signal"]], linewidth = 0.3) +
    ggplot2::geom_segment(data = lev, ggplot2::aes(x = .data$start, xend = .data$end,
                                                   y = .data$value, yend = .data$value,
                                                   colour = .data$regime),
                          linewidth = 1.1, lineend = "round") +
    ggplot2::scale_fill_manual(values = pal, name = "Regime") +
    ggplot2::scale_colour_manual(values = pal, name = "Regime") +
    ggplot2::labs(title = if (y == "hr") "Heart rate regimes" else "RR interval regimes",
                  subtitle = sprintf("%s; %d change(s)", .regime_method_label(x$settings),
                                     length(x$changepoints)),
                  x = sprintf("Time (%s)", x$settings$time_unit),
                  y = if (y == "hr") "Heart rate (bpm)" else "RR interval (ms)") +
    .cardio_theme()
  if (length(x$changepoints))
    p <- p + ggplot2::geom_vline(xintercept = x$changepoints, linetype = "dashed",
                                 colour = col[["neutral"]], linewidth = 0.35)
  if (!grouped) p <- p + ggplot2::guides(fill = "none", colour = "none")
  .draw(p)
}

#' @export
tidy_fit.rri_regimes <- function(x, conf_level = 0.95, ...) {
  .check_dots(..., .fn = "tidy_fit")
  s <- x$segments
  # Standard error of a segment mean, inflated for autocorrelation
  se <- s$sd_rr / sqrt(s$n_beats) * sqrt(x$settings$autocorrelation_factor)
  out <- .wald(as.character(s$segment), s$mean_rr, se, conf_level)
  cbind(out[1], regime = s$regime, start = s$start, end = s$end, out[-1])
}
