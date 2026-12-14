#' Protocols for simulated recordings
#'
#' Ready-made protocols for [simulate_protocol()]: each is a table with one
#' row per phase. They cover the experiments most often used to teach heart
#' rate variability, and any of them can be changed or a new one written as a
#' data frame with the same columns.
#'
#' \describe{
#'   \item{`rest`}{Ten minutes supine at rest: the reference recording for
#'     time- and frequency-domain HRV.}
#'   \item{`orthostatic`}{Active standing test: lying, standing up (the heart
#'     rate overshoots for about 20 s) and standing. Vagal withdrawal lowers
#'     RMSSD and the HF share.}
#'   \item{`paced_breathing`}{Spontaneous breathing, then 6 breaths per minute
#'     (0.1 Hz, so the respiratory oscillation moves into the LF band and grows),
#'     then 12 breaths per minute.}
#'   \item{`exercise`}{Rest, constant-load exercise and recovery, the shape
#'     modelled by [estimate_RRi_curve()].}
#'   \item{`incremental`}{Rest, three exercise stages of rising load and
#'     recovery: a staircase for [detect_regimes()].}
#'   \item{`mental_stress`}{Baseline, a stressful task with faster breathing,
#'     and recovery.}
#' }
#'
#' @param name Optional name of one protocol; `NULL` (default) returns all.
#'
#' @returns A data frame (or a named list of data frames) with the columns
#'   `phase` (name), `minutes` (duration), `hr` (mean heart rate, bpm), `sdnn`
#'   (beat-to-beat SD, ms), `breathing` (breaths per minute), `hf_share`
#'   (share of the variability carried by breathing, 0 to 1) and
#'   `transition_s` (time constant, in seconds, of the change into the phase).
#'
#' @seealso [simulate_protocol()], which turns a protocol into a recording.
#' @examples
#' names(rri_protocols())
#' rri_protocols("orthostatic")
#'
#' # A protocol of your own: change one phase of a ready-made one
#' p <- rri_protocols("paced_breathing")
#' p$breathing[2] <- 5
#' p
#' @export
rri_protocols <- function(name = NULL) {
  ph <- function(phase, minutes, hr, sdnn, breathing, hf_share, transition_s)
    data.frame(phase = phase, minutes = minutes, hr = hr, sdnn = sdnn, breathing = breathing,
               hf_share = hf_share, transition_s = transition_s)
  all <- list(
    rest = ph("rest", 10, 64, 55, 14, 0.6, 10),
    orthostatic = ph(c("supine", "stand-up", "standing"), c(5, 0.35, 5),
                     c(62, 92, 80), c(55, 35, 38), c(14, 16, 15), c(0.65, 0.3, 0.3),
                     c(10, 4, 25)),
    paced_breathing = ph(c("spontaneous", "6/min", "12/min"), c(3, 3, 3),
                         c(66, 66, 67), c(45, 85, 50), c(15, 6, 12), c(0.6, 0.85, 0.65),
                         c(10, 15, 15)),
    exercise = ph(c("rest", "exercise", "recovery"), c(5, 6, 9),
                  c(72, 140, 92), c(40, 10, 30), c(14, 30, 20), c(0.6, 0.3, 0.45),
                  c(10, 30, 60)),
    incremental = ph(c("rest", "stage 1", "stage 2", "stage 3", "recovery"), c(3, 3, 3, 3, 5),
                     c(72, 100, 120, 145, 100), c(40, 20, 12, 8, 25), c(14, 20, 26, 32, 22),
                     c(0.6, 0.45, 0.35, 0.3, 0.4), c(10, 20, 20, 20, 50)),
    mental_stress = ph(c("baseline", "task", "recovery"), c(5, 5, 5),
                       c(70, 82, 72), c(50, 34, 46), c(14, 19, 14), c(0.6, 0.35, 0.55),
                       c(10, 15, 30))
  )
  if (is.null(name)) return(all)
  if (!is.character(name) || length(name) != 1L || !name %in% names(all))
    stop("`name` must be one of: ", paste(names(all), collapse = ", "), ".", call. = FALSE)
  all[[name]]
}

#' Simulate a recording that follows a protocol
#'
#' Turns a protocol, a table of phases such as lying and standing or rest,
#' exercise and recovery, into a realistic beat-by-beat recording. The beats
#' come from the SPARK pacemaker of [simulate_rri()]: a vagal-like and a
#' sympathetic-like drive, respiratory sinus arrhythmia at the breathing rate
#' of each phase and a slower rhythm near 0.1 Hz. Each phase sets the mean
#' heart rate, the variability, the breathing rate and the share of the
#' variability tied to breathing, and the recording moves from one phase to
#' the next with the time constant of the new phase.
#'
#' Because the truth is known (the phase of each beat, when it changed, and
#' the target heart rate and SDNN), the recordings are made for teaching and
#' for checking methods: students can measure HRV per phase and compare it
#' with the settings, test [detect_regimes()] against the true changes, or
#' clean the artifacts of [add_artifacts()] and score the result with
#' [artifact_agreement()].
#'
#' @param protocol The name of a protocol in [rri_protocols()] (default
#'   `"orthostatic"`) or a data frame with the same columns: `phase`,
#'   `minutes`, `hr`, `sdnn` and, optionally, `breathing` (default 14),
#'   `hf_share` (default 0.5) and `transition_s` (default 20).
#' @param artifacts Share of beats replaced by artifacts (default 0), see
#'   [add_artifacts()].
#' @param seed Optional random seed.
#' @param spark Settings of the SPARK engine, as in [simulate_rri()]: a list
#'   with any of `vagal`, `kp`, `ks`, `lR` and `h`.
#'
#' @returns An [rri][as_rri] object with time in minutes and the columns
#'   `phase` (a factor in protocol order), `RRi_mean` and `RRi_sd` (the target
#'   mean and SD at each beat), `breathing` (the set breathing rate),
#'   `true_artifact`, and the drives `x_p` and `x_s`. `attr(x, "truth")` holds
#'   the protocol with the start and end of each phase (`protocol`), the times
#'   of the changes (`changepoints`, minutes) and the engine settings.
#'
#' @seealso [rri_protocols()] for the ready-made protocols, [simulate_rri()]
#'   for an exercise test set by the dual-logistic parameters,
#'   [simulate_study()] for a whole study, and the article "Teaching with
#'   simulated data".
#' @examples
#' stand <- simulate_protocol("orthostatic", seed = 1)
#' stand
#' plot(stand)
#'
#' # HRV per phase, next to the settings
#' hrv_metrics(stand, by = "phase", domains = "time")[, c("phase", "mean_hr", "sdnn", "rmssd")]
#' attr(stand, "truth")$protocol[, c("phase", "hr", "sdnn")]
#'
#' # Slow breathing moves the respiratory peak from HF into LF
#' pb <- simulate_protocol("paced_breathing", seed = 2)
#' plot(pb)
#'
#' # A protocol of your own
#' tilt <- data.frame(phase = c("supine", "tilt"), minutes = c(4, 4),
#'                    hr = c(60, 85), sdnn = c(60, 35), transition_s = c(10, 40))
#' plot(simulate_protocol(tilt, seed = 3))
#' @export
simulate_protocol <- function(protocol = "orthostatic", artifacts = 0, seed = NULL,
                              spark = list()) {
  pr <- .check_protocol(protocol)
  .check_scalar(artifacts, "artifacts", 0, 0.5)
  if (!is.list(spark) || (length(spark) && (is.null(names(spark)) || any(names(spark) == ""))))
    stop("`spark` must be a named list, e.g. list(vagal = 0.5).", call. = FALSE)
  bad <- setdiff(names(spark), c("vagal", "kp", "ks", "lR", "h"))
  if (length(bad))
    stop("Unknown `spark` setting(s): ", paste(bad, collapse = ", "),
         ". Use vagal, kp, ks, lR or h.", call. = FALSE)
  sp <- utils::modifyList(list(vagal = 0.4, kp = 1 / 4, ks = 1 / 150, lR = 0.02, h = 0.02,
                               resp_drift = 0.04), spark)
  for (nm in c("vagal", "kp", "ks")) .check_scalar(sp[[nm]], nm, 0, lower_open = TRUE)
  .check_scalar(sp$h, "h", 0, 0.1, lower_open = TRUE)
  if (!is.null(seed)) set.seed(seed)

  start <- c(0, cumsum(pr$minutes))[seq_len(nrow(pr))]
  end <- start + pr$minutes
  duration <- sum(pr$minutes)
  # Each setting moves towards the level of the new phase with that phase's
  # time constant, so a short phase need not reach its level.
  path <- function(level) function(t) {
    v <- rep(level[1], length(t))
    for (j in seq_along(level)[-1]) {
      on <- t > start[j]
      v[on] <- v[on] + (level[j] - level[j - 1]) *
        (1 - exp(-(t[on] - start[j]) * 60 / pr$transition_s[j]))
    }
    v
  }
  hr <- path(pr$hr); sdf <- path(pr$sdnn); hsh <- path(pr$hf_share)
  br <- path(pr$breathing / 60)
  mu <- function(t) 60000 / hr(t)
  sim <- .spark_beats(duration, mu, sdf, hsh, br, 0.1, sp)
  rr <- sim$rr
  time <- c(0, cumsum(rr[-length(rr)])) / 60000
  phase <- factor(pr$phase[findInterval(time, start)], levels = pr$phase)
  df <- data.frame(time = time, RRi = rr, phase = phase, RRi_mean = mu(time), RRi_sd = sdf(time),
                   breathing = pr$breathing[as.integer(phase)], true_artifact = FALSE,
                   x_p = sim$x_p, x_s = sim$x_s)
  out <- .new_rri(df, "min")
  pr$start <- start; pr$end <- end
  attr(out, "truth") <- list(name = if (is.character(protocol)) protocol else "custom",
                             protocol = pr, changepoints = start[-1], engine = "spark",
                             spark = sp[c("vagal", "kp", "ks", "lR", "h")])
  if (artifacts > 0) out <- add_artifacts(out, rate = artifacts)
  out
}

.check_protocol <- function(protocol) {
  if (is.character(protocol)) return(rri_protocols(protocol))
  if (!is.data.frame(protocol))
    stop("`protocol` must be the name of a protocol in rri_protocols() or a data frame.",
         call. = FALSE)
  need <- c("phase", "minutes", "hr", "sdnn")
  miss <- setdiff(need, names(protocol))
  if (length(miss))
    stop("`protocol` lacks the column(s) ", paste0("`", miss, "`", collapse = ", "),
         ". See rri_protocols() for an example.", call. = FALSE)
  pr <- as.data.frame(protocol)
  if (!nrow(pr)) stop("`protocol` has no phases.", call. = FALSE)
  pr$phase <- as.character(pr$phase)
  if (anyDuplicated(pr$phase)) stop("Phase names must be unique.", call. = FALSE)
  if (is.null(pr$breathing)) pr$breathing <- 14
  if (is.null(pr$hf_share)) pr$hf_share <- 0.5
  if (is.null(pr$transition_s)) pr$transition_s <- 20
  chk <- function(col, lo, hi, what) {
    v <- pr[[col]]
    if (!is.numeric(v) || anyNA(v) || any(v < lo | v > hi))
      stop(sprintf("`%s` must be %s (between %g and %g).", col, what, lo, hi), call. = FALSE)
  }
  chk("minutes", 0.05, 600, "the duration of each phase in minutes")
  chk("hr", 30, 220, "the mean heart rate of each phase in bpm")
  chk("sdnn", 1, 300, "the beat-to-beat SD of each phase in ms")
  chk("breathing", 3, 60, "the breathing rate in breaths per minute")
  chk("hf_share", 0, 1, "the share of variability tied to breathing")
  chk("transition_s", 0.5, 600, "the time constant of each change in seconds")
  pr[c("phase", "minutes", "hr", "sdnn", "breathing", "hf_share", "transition_s")]
}

#' Add artifacts with a known position to a recording
#'
#' Plants the three classic errors of beat detection in an RR series, so that
#' cleaning can be practised and scored against the truth:
#' \describe{
#'   \item{`"ectopic"`}{A premature beat followed by a compensatory pause: one
#'     interval is shortened to 60% and the next lengthened by the same amount.}
#'   \item{`"missed"`}{A beat that was not detected: two intervals merge into one.}
#'   \item{`"extra"`}{A false detection (a T wave or noise): one interval is
#'     split in two.}
#' }
#' The beats involved are marked in the logical column `true_artifact`.
#'
#' @param x An [rri][as_rri] object, a data frame with time and RR columns or a
#'   numeric vector of RR intervals.
#' @param rate Share of beats to corrupt (default 0.02).
#' @param types Kinds of artifact to plant, used in turn: any of `"ectopic"`,
#'   `"missed"` and `"extra"`.
#' @param seed Optional random seed.
#'
#' @returns `x` as an [rri][as_rri] object with the artifacts added, the other
#'   columns carried along, and `true_artifact` marking the beats changed (and
#'   any marked before). The positions and kinds are in `attr(x,
#'   "planted_artifacts")`.
#'
#' @seealso [artifact_agreement()] to score a cleaning, [clean_rri()],
#'   [detect_artifacts()].
#' @examples
#' rest <- simulate_protocol("rest", seed = 1)
#' noisy <- add_artifacts(rest, rate = 0.03, seed = 2)
#' plot(noisy)
#' head(attr(noisy, "planted_artifacts"))
#'
#' # Only missed beats
#' table(attr(add_artifacts(rest, types = "missed", seed = 3), "planted_artifacts")$type)
#' @export
add_artifacts <- function(x, rate = 0.02, types = c("ectopic", "missed", "extra"), seed = NULL) {
  x <- .as_rri_input(x)
  .check_scalar(rate, "rate", 0, 0.5)
  if (!is.character(types) || !length(types) || !all(types %in% c("ectopic", "missed", "extra")))
    stop('`types` must be one or more of "ectopic", "missed" and "extra".', call. = FALSE)
  if (!is.null(seed)) set.seed(seed)
  k <- nrow(x)
  art <- if (is.logical(x$true_artifact)) x$true_artifact else logical(k)
  n_art <- round(rate * k)
  if (n_art == 0L || k < 8L) {
    x$true_artifact <- art
    attr(x, "planted_artifacts") <- data.frame(time = numeric(), type = character())
    return(x)
  }
  idx <- sort(sample(seq(2L, k - 2L), min(n_art, k - 3L)))
  idx <- idx[c(TRUE, diff(idx) > 2L)]
  type <- rep_len(types, length(idx))
  type <- type[sample.int(length(type))]
  conv <- switch(attr(x, "time_unit") %||% "s", min = 60000, ms = 1, 1000)
  rr <- x$RRi; tt <- x$time
  times <- rep(1L, k)                       # how many rows each original row becomes
  split_f <- stats::runif(length(idx), 0.35, 0.65)
  for (j in seq_along(idx)) {
    i <- idx[j]
    if (type[j] == "ectopic") {
      shift <- 0.4 * rr[i]
      rr[i + 1L] <- rr[i + 1L] + shift; rr[i] <- rr[i] - shift
      tt[i + 1L] <- tt[i + 1L] - shift / conv
      art[c(i, i + 1L)] <- TRUE
    } else if (type[j] == "missed") {
      rr[i] <- rr[i] + rr[i + 1L]; times[i + 1L] <- 0L; art[i] <- TRUE
    } else {
      times[i] <- 2L; art[i] <- TRUE
    }
  }
  rows <- rep(seq_len(k), times)
  out <- x[rows, , drop = FALSE]
  new_rr <- rr[rows]; new_t <- tt[rows]; new_art <- art[rows]
  for (j in which(type == "extra")) {
    pos <- match(idx[j], rows)              # first of the two copies
    f <- split_f[j]
    new_t[pos + 1L] <- new_t[pos] + f * rr[idx[j]] / conv
    new_rr[pos + 1L] <- (1 - f) * rr[idx[j]]
    new_rr[pos] <- f * rr[idx[j]]
  }
  out$RRi <- new_rr; out$time <- new_t; out$true_artifact <- new_art
  rownames(out) <- NULL
  attr(out, "planted_artifacts") <- data.frame(time = x$time[idx], type = type)
  attr(out, "time_unit") <- attr(x, "time_unit")
  attr(out, "truth") <- attr(x, "truth")
  out
}

#' Score an artifact detection against the truth
#'
#' Compares the beats flagged by a detector with the beats marked in
#' `true_artifact` (by [add_artifacts()], [simulate_protocol()] or
#' [simulate_rri()]). A flag within `tolerance` beats of a true artifact
#' counts as a hit, because an ectopic beat changes two intervals and a
#' detector may flag either.
#'
#' @param x An [rri][as_rri] object with a logical `true_artifact` column, as
#'   returned by the simulators or after [clean_rri()] with a correction that
#'   keeps every beat.
#' @param detected Logical vector of flagged beats. By default the `artifact`
#'   column of a cleaned recording, or [detect_artifacts()] when there is none.
#' @param tolerance Beats of slack between a flag and a true artifact (default 1).
#'
#' @returns A one-row data frame with the number of beats, of true and flagged
#'   artifacts, hits, false alarms and misses, and the sensitivity, positive
#'   predictive value and F1 score.
#'
#' @seealso [add_artifacts()], [detect_artifacts()], [clean_rri()].
#' @examples
#' noisy <- add_artifacts(simulate_protocol("rest", seed = 1), rate = 0.03, seed = 2)
#' artifact_agreement(noisy)
#'
#' # Compare detection rules
#' rbind(
#'   range = artifact_agreement(noisy, detect_artifacts(noisy, methods = "range")),
#'   all = artifact_agreement(clean_rri(noisy))
#' )
#' @export
artifact_agreement <- function(x, detected = NULL, tolerance = 1) {
  x <- .as_rri_input(x)
  if (!is.logical(x$true_artifact))
    stop(paste("`x` needs a logical `true_artifact` column, as made by add_artifacts(),",
               "simulate_protocol() or simulate_rri()."), call. = FALSE)
  .check_scalar(tolerance, "tolerance", 0)
  if (is.null(detected))
    detected <- if (is.logical(x$artifact)) x$artifact else detect_artifacts(x)
  if (!is.logical(detected) || length(detected) != nrow(x))
    stop(sprintf("`detected` must be a logical vector with one value per beat (%d).", nrow(x)),
         call. = FALSE)
  truth <- x$true_artifact
  detected[is.na(detected)] <- FALSE
  near <- function(a, b) {
    ib <- which(b)
    if (!length(ib)) return(rep(FALSE, sum(a)))
    vapply(which(a), function(i) any(abs(ib - i) <= tolerance), logical(1))
  }
  hit_t <- near(truth, detected)    # true artifacts found
  hit_d <- near(detected, truth)    # flags that point at a true artifact
  sens <- if (sum(truth)) mean(hit_t) else NA_real_
  ppv <- if (sum(detected)) mean(hit_d) else NA_real_
  data.frame(n_beats = nrow(x), true_artifacts = sum(truth), flagged = sum(detected),
             hits = sum(hit_t), false_alarms = sum(!hit_d), misses = sum(!hit_t),
             sensitivity = sens, ppv = ppv,
             f1 = if (is.finite(sens) && is.finite(ppv) && sens + ppv > 0)
               2 * sens * ppv / (sens + ppv) else NA_real_)
}

#' Simulate a study with groups and sessions
#'
#' Builds a whole study of exercise tests with a known effect: participants
#' drawn from a population, assigned to groups, recorded in one or more
#' sessions, with an effect of the group on the dual-logistic parameters in
#' the last session. Each recording comes from [simulate_rri()] (SPARK
#' engine), so it can go through [fit_cohort()], [compare_groups()] or
#' [fit_mixed_curve()], and the estimates can be compared with the truth.
#' This is how the dataset [sim_cohort] was made, and it is meant for
#' teaching study design, power and the two-stage analysis.
#'
#' @param n_per_group Participants in each group (default 5).
#' @param groups Group names (default `c("Control", "Training")`).
#' @param sessions Session names (default `c("pre", "post")`). With one
#'   session the effect is a difference between groups.
#' @param effects Named list with one entry per group that changes: a named
#'   vector of changes added to the parameters in the last session. Any of the
#'   dual-logistic parameters (`alpha`, `beta`, `c`, `lambda`, `phi`, `tau`,
#'   `delta`) and `vagal` (resting vagal tone of the SPARK engine, Hz). The
#'   default makes training slow the resting heart rate and speed up the
#'   recovery.
#' @param population Named vector of the population means of the
#'   dual-logistic parameters and `vagal`.
#' @param between_sd Named vector of the between-participant SDs of the same
#'   parameters (0 or missing means no variation).
#' @param duration Length of each recording in minutes (default 15).
#' @param artifacts Share of beats replaced by artifacts in each recording
#'   (default 0.01).
#' @param seed Optional random seed.
#'
#' @returns An object of class `rri_study`: a list with `data` (a long data
#'   frame with `id`, `participant`, `group`, `session`, `time` in seconds and
#'   `RRi`, like [sim_cohort]), `design` (one row per recording) and `truth`
#'   (the true parameters of each recording). It has `print()` and `plot()`
#'   methods.
#'
#' @seealso [fit_cohort()], [compare_groups()], [sim_cohort],
#'   [simulate_rri()].
#' @examples
#' st <- simulate_study(n_per_group = 3, duration = 12, seed = 1)
#' st
#' plot(st)
#'
#' # Fit everyone and compare the change in recovery with the truth
#' \donttest{
#' cf <- fit_cohort(st$data, st$design, progress = FALSE)
#' compare_groups(cf, ~ group * session, random = ~ 1 | participant, parameters = "phi")
#' aggregate(phi ~ group + session, st$truth, mean)
#' }
#' @export
simulate_study <- function(n_per_group = 5, groups = c("Control", "Training"),
                           sessions = c("pre", "post"),
                           effects = list(Training = c(alpha = 40, phi = -1, c = 0.1, vagal = 0.1)),
                           population = c(alpha = 820, beta = -380, c = 0.8, lambda = -3,
                                          phi = -1.6, tau = 5, delta = 3, vagal = 0.38),
                           between_sd = c(alpha = 40, beta = 30, c = 0.04, lambda = 0.3,
                                          phi = 0.15, tau = 0.2, delta = 0.2, vagal = 0.04),
                           duration = 15, artifacts = 0.01, seed = NULL) {
  .check_scalar(n_per_group, "n_per_group", lower = 1)
  if (!is.character(groups) || !length(groups) || anyDuplicated(groups))
    stop("`groups` must be distinct group names.", call. = FALSE)
  if (!is.character(sessions) || !length(sessions) || anyDuplicated(sessions))
    stop("`sessions` must be distinct session names.", call. = FALSE)
  pars <- c("alpha", "beta", "c", "lambda", "phi", "tau", "delta", "vagal")
  if (!is.numeric(population) || !all(pars %in% names(population)))
    stop("`population` must give ", paste(pars, collapse = ", "), ".", call. = FALSE)
  if (!is.numeric(between_sd) || is.null(names(between_sd)) ||
      any(!names(between_sd) %in% pars) || any(between_sd < 0))
    stop("`between_sd` must be a named vector of SDs (0 or more) of ",
         paste(pars, collapse = ", "), ".", call. = FALSE)
  if (!is.list(effects) || (length(effects) && is.null(names(effects))))
    stop("`effects` must be a named list, e.g. list(Training = c(phi = -1)).", call. = FALSE)
  bad_g <- setdiff(names(effects), groups)
  if (length(bad_g))
    stop("`effects` names group(s) not in `groups`: ", paste(bad_g, collapse = ", "), ".",
         call. = FALSE)
  for (g in names(effects)) {
    e <- effects[[g]]
    if (!is.numeric(e) || is.null(names(e)) || any(!names(e) %in% pars))
      stop(sprintf("`effects$%s` must be a named numeric vector of %s.", g,
                   paste(pars, collapse = ", ")), call. = FALSE)
  }
  .check_scalar(duration, "duration", 1)
  .check_scalar(artifacts, "artifacts", 0, 0.5)
  if (!is.null(seed)) set.seed(seed)

  n <- as.integer(n_per_group)
  sdv <- stats::setNames(rep(0, length(pars)), pars)
  sdv[names(between_sd)] <- between_sd
  people <- data.frame(participant = sprintf("P%02d", seq_len(n * length(groups))),
                       group = factor(rep(groups, each = n), levels = groups))
  recs <- list(); truth <- list()
  for (i in seq_len(nrow(people))) {
    base <- vapply(pars, function(p) stats::rnorm(1, population[[p]], sdv[[p]]), numeric(1))
    alpha_s <- stats::rnorm(1, 40, 6)
    for (s in sessions) {
      pr <- base
      g <- as.character(people$group[i])
      if (s == sessions[length(sessions)] && !is.null(effects[[g]])) {
        e <- effects[[g]]
        pr[names(e)] <- pr[names(e)] + e
      }
      pr[["c"]] <- min(max(pr[["c"]], 0.05), 1)
      pr[["vagal"]] <- max(pr[["vagal"]], 0.05)
      sim <- simulate_rri(duration = duration, params = pr[1:7],
                          sd_params = c(alpha_s = max(alpha_s, 10), f_s = -0.6, c_s = 0.8),
                          artifacts = artifacts, spark = list(vagal = pr[["vagal"]]))
      id <- if (length(sessions) > 1L) paste(people$participant[i], s, sep = "_") else
        people$participant[i]
      recs[[id]] <- data.frame(id = id, participant = people$participant[i], group = g,
                               session = s, time = round(sim$time * 60, 3),
                               RRi = round(sim$RRi, 1))
      truth[[id]] <- data.frame(id = id, participant = people$participant[i], group = g,
                                session = s, as.list(pr))
    }
  }
  fac <- function(d) {
    d$group <- factor(d$group, levels = groups)
    d$session <- factor(d$session, levels = sessions)
    rownames(d) <- NULL
    d
  }
  data <- fac(do.call(rbind, recs))
  truth <- fac(do.call(rbind, truth))
  design <- truth[c("id", "participant", "group", "session")]
  structure(list(data = data, design = design, truth = truth,
                 settings = list(n_per_group = n, groups = groups, sessions = sessions,
                                 effects = effects, population = population,
                                 between_sd = sdv, duration = duration,
                                 artifacts = artifacts)),
            class = "rri_study")
}

#' @export
print.rri_study <- function(x, ...) {
  .check_dots(..., .fn = "print")
  s <- x$settings
  cat(sprintf("<rri_study> %d participants (%d per group: %s), %d session(s): %s\n",
              s$n_per_group * length(s$groups), s$n_per_group, paste(s$groups, collapse = ", "),
              length(s$sessions), paste(s$sessions, collapse = ", ")))
  cat(sprintf("  %d recordings of %g min, %d beats in all\n", nrow(x$design), s$duration,
              nrow(x$data)))
  if (length(s$effects)) {
    cat("  True effects in the last session:\n")
    for (g in names(s$effects))
      cat(sprintf("    %s: %s\n", g, paste(sprintf("%s %+g", names(s$effects[[g]]),
                                                       s$effects[[g]]), collapse = ", ")))
  } else cat("  No effect: every group comes from the same population.\n")
  cat("  Use $data with fit_cohort(), $design for the design and $truth for the true parameters.\n")
  invisible(x)
}

#' @export
plot.rri_study <- function(x, ...) {
  .check_dots(..., .fn = "plot")
  d <- do.call(rbind, lapply(split(x$data, x$data$id), function(r) {
    cl <- suppressMessages(clean_rri(as_rri(r, time_unit = "s")))
    r$RRi <- cl$RRi
    r
  }))
  d$cell <- if (length(unique(d$session)) > 1L)
    interaction(d$group, d$session, sep = ", ", lex.order = TRUE) else d$group
  plot_cohort(d, group = "cell") +
    ggplot2::labs(title = "Simulated study", x = "Time (s)",
                  subtitle = "Mean RR curve of each group and session, after cleaning")
}
