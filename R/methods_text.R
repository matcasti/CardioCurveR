#' Write the methods section for your analysis
#'
#' Drafts the paragraph of a methods section that describes how the RR data
#' were processed and modelled, with the settings read from your own objects,
#' and the reference list with DOIs. Pass what you used: cleaned recordings,
#' quality checks, spectra and fitted models; name analyses that leave no
#' object (such as HRV indices) in `analyses`. Read the draft before you use
#' it: it states what the objects record, not why you chose it.
#'
#' @param ... Objects from the package: a recording cleaned by [clean_rri()],
#'   a [quality_rri()] result, a spectrum from [psd_rri()] or [psd_ar()], and
#'   fits from [estimate_RRi_curve()], [boot_RRi_parameters()], [fit_band()],
#'   [fit_spark()], [state_recovery()], [fit_hrr()] or [fit_pointprocess()],
#'   changes of regime from [detect_regimes()],
#'   R peaks from [detect_rpeaks()] (or RR intervals from [ecg_to_rri()]),
#'   and the group analyses of [fit_cohort()], [compare_groups()] and
#'   [fit_mixed_curve()]. A list of such objects is accepted too.
#' @param analyses Analyses that leave no object to read, any of `"time"`,
#'   `"frequency"` and `"nonlinear"` (HRV indices from [hrv_metrics()] and its
#'   helpers), `"comparison"` ([compare_fits()]) and `"cohort"`
#'   ([plot_cohort()]).
#' @param software Start with the R and CardioCurveR versions (default `TRUE`).
#' @param format `"text"` (default) or `"markdown"` (italics and DOI links).
#'
#' @returns An object of class `cardio_methods`: a list with `text` (the
#'   paragraph) and `references` (one entry per reference, in order of first
#'   citation). Printing it shows both; `as.character()` returns them as one
#'   string (with `format = "markdown"`, accented letters become HTML entities
#'   so they render in any locale).
#'
#' @seealso [fit_table()] for the parameter table, [cardio_report()] for a
#'   full report of one recording.
#'
#' @examples
#' rr <- clean_rri(simulate_rri(seed = 1))
#' fit <- estimate_RRi_curve(rr)
#' methods_text(rr, quality_rri(rr), fit, analyses = c("time", "frequency"))
#'
#' # for an R Markdown or Quarto document
#' m <- methods_text(fit, format = "markdown")
#' cat(as.character(m))
#'
#' @export
methods_text <- function(..., analyses = character(), software = TRUE,
                         format = c("text", "markdown")) {
  format <- match.arg(format)
  .check_flag(software, "software")
  known <- c("time", "frequency", "nonlinear", "comparison", "cohort")
  if (!is.character(analyses) || !all(analyses %in% known))
    stop("`analyses` must be any of ", paste0('"', known, '"', collapse = ", "), ".",
         call. = FALSE)
  objs <- .flatten_objects(list(...))
  if (!length(objs) && !length(analyses) && !software)
    stop("Nothing to describe: pass objects, `analyses` or `software = TRUE`.", call. = FALSE)

  refs <- .refs
  refs$r$year <- R.version$year
  refs$r$cite <- paste0("R Core Team, ", R.version$year)
  env <- new.env()
  env$keys <- character()
  cite <- function(...) {
    k <- c(...)
    env$keys <- union(env$keys, k)
    paste0("(", paste(vapply(k, function(z) refs[[z]]$cite, ""), collapse = "; "), ")")
  }
  em <- function(z) if (format == "markdown") paste0("*", z, "*") else z
  s <- character()

  if (software)
    s <- c(s, sprintf("Analyses were performed in R version %s.%s %s with the CardioCurveR package version %s %s.",
                      R.version$major, R.version$minor, cite("r"),
                      as.character(utils::packageVersion("CardioCurveR")), cite("dual_logistic")))

  for (o in objs) s <- c(s, .describe(o, cite, em))
  for (a in analyses) s <- c(s, .describe_analysis(a, cite))
  s <- unique(s[nzchar(s)])
  if (!length(s)) stop("None of the objects in `...` is one this function describes.",
                       call. = FALSE)

  out_refs <- vapply(env$keys, function(k) .format_ref(refs[[k]], format), "")
  structure(list(text = paste(s, collapse = " "), references = unname(out_refs), format = format),
            class = "cardio_methods")
}

#' @export
print.cardio_methods <- function(x, ...) {
  .check_dots(..., .fn = "print")
  cat(strwrap(x$text, width = getOption("width", 80L) - 2L), sep = "\n")
  cat("\nReferences\n")
  for (r in x$references)
    cat(strwrap(r, width = getOption("width", 80L) - 2L, exdent = 4L), sep = "\n")
  invisible(x)
}

#' @export
as.character.cardio_methods <- function(x, ...) {
  md <- identical(x$format, "markdown")
  out <- paste(c(x$text, if (md) "**References**" else "References", x$references),
               collapse = "\n\n")
  if (md) .html_entities(out) else out
}

#' Non-ASCII characters as HTML entities, so Markdown renders them in any locale.
#' @noRd
.html_entities <- function(x) {
  vapply(x, function(s) {
    cp <- utf8ToInt(enc2utf8(s))
    if (anyNA(cp) || all(cp < 128L)) return(s)
    paste(ifelse(cp < 128L, intToUtf8(cp, multiple = TRUE), sprintf("&#%d;", cp)),
          collapse = "")
  }, "", USE.NAMES = FALSE)
}

.flatten_objects <- function(l) {
  out <- list()
  for (e in l) {
    if (identical(class(e), "list"))
      out <- c(out, .flatten_objects(e))
    else out <- c(out, list(e))
  }
  out
}

.pct <- function(x) sprintf("%.1f%%", 100 * x)

#' One or two sentences for one object.
#' @noRd
.describe <- function(o, cite, em) {
  if (inherits(o, "rri_study"))
    return(.describe_study(o, cite))
  if (inherits(o, "rri_hrv"))
    return(.describe_hrv(o, cite))
  if (inherits(o, "cohort_summary"))
    return(.describe_analysis("cohort", cite))
  if (inherits(o, "rri_cwt"))
    return(sprintf(paste("Time-frequency power was estimated with a continuous Morlet wavelet",
                         "transform of the %s series resampled at %s Hz %s; power outside the",
                         "cone of influence was not interpreted."),
                   if (identical(o$signal, "hr")) "heart rate" else "RR interval",
                   format(o$fs), cite("torrence")))
  if (inherits(o, "spark_diagnostics"))
    return(sprintf(paste("The SPARK fit %s was checked by the time-rescaling theorem: its",
                         "innovations were compared with a uniform distribution by a",
                         "Kolmogorov-Smirnov test (D = %.3f, 95%% bound %.3f), and their",
                         "partial autocorrelation with a 95%% band (%d of %d lags outside)."),
                   cite("spark"), unname(o$ks$statistic), o$ks_bound, o$pacf_violations,
                   length(o$pacf)))
  if (inherits(o, "state_sim"))
    return(sprintf(paste("Recovery was simulated from the STATE model %s for %d replicate%s of",
                         "System%s %s over %.0f s, with process noise %s."),
                   cite("state"), ncol(o$systems[[1]]$S), if (ncol(o$systems[[1]]$S) > 1L) "s" else "",
                   if (length(o$systems) > 1L) "s" else "",
                   paste(names(o$systems), collapse = " and "), max(o$time), format(o$sigma)))
  if (inherits(o, "rri") && !is.null(attr(o, "truth")$protocol)) {
    first <- .describe_protocol(o, cite)
    attr(o, "truth") <- NULL
    rest <- if (is.null(attr(o, "cleaning")) && is.null(attr(o, "rpeaks"))) "" else
      .describe(o, cite, em)
    return(trimws(paste(first, rest)))
  }
  if (inherits(o, "rri_regimes"))
    return(.describe_regimes(o, cite))
  if (inherits(o, "rri_quality") && !is.null(attr(o, "limits"))) {
    lim <- attr(o, "limits")
    return(sprintf(paste("Recordings were accepted for analysis when they lasted at least %s s %s,",
                         "had no more than %s of beats flagged as artifacts and no gap",
                         "longer than %s s between beats."),
                   format(lim$min_duration), cite("task_force"), .pct(lim$max_artifacts),
                   format(lim$max_gap)))
  }
  if (inherits(o, "rpeaks"))
    return(.describe_rpeaks(o, cite))
  if (inherits(o, "rri") && !is.null(attr(o, "rpeaks"))) {
    first <- .describe_rpeaks(attr(o, "rpeaks"), cite)
    attr(o, "rpeaks") <- NULL
    rest <- .describe(o, cite, em)
    return(trimws(paste(first, rest)))
  }
  if (inherits(o, "rri") && !is.null(attr(o, "cleaning"))) {
    cl <- attr(o, "cleaning")
    rule <- c(range = sprintf("an absolute range of plausible intervals %s", cite("task_force")),
              percent = "the relative change from the last accepted beat",
              quotient = sprintf("the quotient filter %s", cite("piskorski")),
              mad = sprintf("a Hampel filter on a running median %s", cite("hampel")),
              loess = "the residuals of a local regression")
    how <- c(spline = "replaced by cubic-spline interpolation",
             linear = "replaced by linear interpolation",
             median = "replaced by the local median", remove = "removed")
    rules <- unname(rule[intersect(cl$detect, names(rule))])
    rules <- if (length(rules) > 1L)
      paste(paste(rules[-length(rules)], collapse = ", "), "and", rules[length(rules)]) else rules
    if (!cl$n_flagged)
      return(sprintf("Artifacts and ectopic beats were sought with %s; none of the %d beats was flagged.",
                     rules, cl$n_beats))
    return(sprintf(paste("Artifacts and ectopic beats were detected with %s; the %d flagged",
                         "beats (%s of %d) were %s."),
                   rules, cl$n_flagged, .pct(cl$share_flagged), cl$n_beats, how[[cl$correct]]))
  }
  if (inherits(o, "rri_ar"))
    return(sprintf(paste("Power spectral density was estimated with an autoregressive model of",
                         "order %d %s, and spectral power was integrated over the standard",
                         "frequency bands %s."),
                   attr(o, "order"), cite("pagani"), cite("task_force")))
  if (inherits(o, "rri_psd")) {
    m <- attr(o, "method") %||% "welch"
    return(if (m == "lomb")
      sprintf(paste("Power spectral density was estimated with the Lomb-Scargle periodogram,",
                    "which handles unevenly spaced beats %s, and integrated over the standard",
                    "frequency bands %s."), cite("lomb"), cite("task_force"))
    else
      sprintf(paste("Power spectral density was estimated with Welch's method on the",
                    "evenly resampled tachogram %s and integrated over the standard",
                    "frequency bands %s."), cite("welch"), cite("task_force")))
  }
  if (inherits(o, "boot_RRi_fit"))
    return(sprintf("Uncertainty in the model parameters was estimated from %d bootstrap refits.",
                   nrow(o)))
  if (inherits(o, "RRi_fit")) {
    loss <- o$settings$loss %||% "huber"
    fitted_by <- if (identical(loss, "l2")) "least squares" else
      sprintf("a robust Huber loss %s", cite("huber"))
    return(sprintf(paste("RR-interval kinetics across rest, exercise and recovery were described",
                         "with the dual-logistic model %s, fitted by %s with multi-start",
                         "bounded optimisation."), cite("dual_logistic"), fitted_by))
  }
  if (inherits(o, "band_fit"))
    return(sprintf(paste("Changes in the mean and the variability of RR intervals, and the",
                         "spectral shares of the variability, were modelled with BAND %s."),
                   cite("band")))
  if (inherits(o, "spark_fit"))
    return(sprintf(paste("Latent vagal-like and sympathetic-like drives were inferred from the",
                         "RR intervals with SPARK %s, anchored on the wavelet spectrum of heart",
                         "rate %s."), cite("spark"), cite("torrence")))
  if (inherits(o, "state_recovery"))
    return(sprintf(paste("Departure from and return to resting autonomic equilibrium were",
                         "described with the STATE framework %s."), cite("state")))
  if (inherits(o, "hrr_fit"))
    return(sprintf(paste("Heart rate recovery was quantified as the fall in heart rate 60 s",
                         "after the end of exercise %s and by a mono-exponential fit and the",
                         "time constant T30 over the first %s s of recovery %s."),
                   cite("cole"), format(diff(o$t30_window)), cite("imai")))
  if (inherits(o, "cohort_fit")) {
    model <- switch(o$model, "dual-logistic" = sprintf("the dual-logistic model %s", cite("dual_logistic")),
                    BAND = sprintf("BAND %s", cite("band")),
                    "heart rate recovery" = "a heart rate recovery model",
                    "a custom model")
    k <- nrow(o$parameters); n <- nrow(o$status)
    return(sprintf(paste("Each recording was fitted separately with %s; %d of %d recordings",
                         "were fitted, and their parameters were carried to a second-stage",
                         "analysis."), model, k, n))
  }
  if (inherits(o, "group_comparison")) {
    f <- paste(deparse(attr(o, "formula")[[2]]), collapse = "")
    vars <- all.vars(attr(o, "formula"))
    on <- if (length(vars)) paste("on", paste(vars, collapse = " and ")) else "on an intercept"
    m <- if (is.null(attr(o, "random")))
      sprintf("a linear model %s", on)
    else sprintf("a linear mixed model %s with %s, fitted by restricted maximum likelihood %s",
                 on, .random_text(attr(o, "random")), cite("pinheiro"))
    adj <- attr(o, "p_adjust")
    np <- length(unique(o$parameter))
    adj_txt <- if (identical(adj, "none") || np == 1L) "" else if (identical(adj, "holm"))
      sprintf(", and p-values were adjusted across parameters with the Holm method %s", cite("holm"))
    else sprintf(", and p-values were adjusted across parameters (%s)", adj)
    what <- if (np == 1L) sprintf("The parameter %s was", o$parameter[1])
            else sprintf("Each of the %d parameters was", np)
    return(sprintf("%s regressed on the design with %s%s.", what, m, adj_txt))
  }
  if (inherits(o, "mixed_curve")) {
    vars <- all.vars(o$fixed)
    fx <- if (length(vars)) sprintf("with every parameter depending on %s",
                                    paste(vars, collapse = " and ")) else "with one population curve"
    unit <- if (identical(o$cluster, o$id)) "recording" else o$cluster
    re <- if (setequal(o$random, .dl_names)) "all seven parameters" else .and_list(o$random)
    return(sprintf(paste("The dual-logistic model %s was fitted as a nonlinear mixed-effects",
                         "model %s %s, with random effects on %s for each %s and beats averaged",
                         "in %s-s bins; fixed effects were tested with t statistics on %d degrees",
                         "of freedom."),
                   cite("dual_logistic"), cite("lindstrom"), fx, re,
                   unit, format(o$bin), max(o$n_clusters - o$k, 1)))
  }
  if (inherits(o, "pp_fit"))
    return(sprintf(paste("Instantaneous heart rate and its variability were estimated with an",
                         "inverse Gaussian point-process model with %d autoregressive terms %s,",
                         "and goodness of fit was checked with the time-rescaling",
                         "Kolmogorov-Smirnov test."), o$order, cite("barbieri")))
  ""
}

.describe_rpeaks <- function(o, cite) {
  sprintf(paste("R peaks were detected in the ECG, sampled at %s Hz, with the Pan-Tompkins",
                "algorithm %s, including its search back for missed beats, and RR intervals",
                "were taken between consecutive peaks."),
          format(signif(attr(o, "fs"), 4)), cite("pan_tompkins"))
}

.and_list <- function(x) if (length(x) < 2L) x else
  paste(paste(x[-length(x)], collapse = ", "), "and", x[length(x)])

.random_text <- function(r) {
  g <- all.vars(r)
  sprintf("a random intercept for each %s", g[length(g)])
}

.describe_analysis <- function(a, cite) {
  switch(a,
    time = sprintf(paste("Time-domain indices (SDNN, RMSSD, pNN50 and the HRV triangular index)",
                         "followed published standards %s."), cite("task_force")),
    frequency = sprintf(paste("Frequency-domain indices were the power in the very-low (VLF),",
                              "low (LF) and high frequency (HF) bands and the LF/HF ratio %s."),
                        cite("task_force")),
    nonlinear = sprintf(paste("Nonlinear indices were the Poincar\u00e9 plot descriptors SD1 and SD2",
                              "%s, sample entropy %s and the short- and long-term detrended",
                              "fluctuation exponents %s."),
                        cite("brennan"), cite("richman"), cite("peng")),
    comparison = sprintf(paste("Competing models were compared with Akaike and Bayesian",
                               "information criteria and Akaike weights %s."), cite("burnham")),
    cohort = paste("Group curves were obtained by averaging each recording on a common time",
                   "grid, with t-based confidence intervals for the mean."))
}

.format_ref <- function(r, format) {
  doi <- if (is.null(r$doi)) "" else if (format == "markdown")
    sprintf(" [https://doi.org/%s](https://doi.org/%s)", r$doi, r$doi)
  else sprintf(" https://doi.org/%s", r$doi)
  src <- if (format == "markdown") paste0("*", r$source, "*") else r$source
  url <- if (!is.null(r$url)) paste0(" ", r$url) else ""
  paste0(r$authors, " (", r$year, "). ", r$title, ". ", src, r$where, ".", doi, url)
}

.describe_hrv <- function(o, cite) {
  dom <- c(time = "rmssd", frequency = "hf_power", nonlinear = "sd1")
  dom <- names(dom)[dom %in% names(o) | (names(dom) == "nonlinear" & "sampen" %in% names(o))]
  parts <- vapply(dom, .describe_analysis, character(1), cite = cite)
  lead <- NULL
  if (inherits(o, "rri_hrv_windowed")) {
    win <- attr(o, "window"); st <- attr(o, "step")
    lead <- if (!is.null(win))
      sprintf("HRV was followed over time in sliding windows of %s s moved by %s s.",
              format(win), format(st)) else "HRV was followed over time in sliding windows."
  } else if (nrow(o) > 1L && !is.numeric(o[[1]])) {
    lev <- as.character(o[[1]])
    lead <- sprintf("HRV was computed separately for each %s (%s).", names(o)[1],
                    paste(lev, collapse = ", "))
  }
  c(lead, unname(parts))
}

.describe_protocol <- function(o, cite) {
  tr <- attr(o, "truth")
  pr <- tr$protocol
  phases <- sprintf("%s (%s min, %s bpm)", pr$phase, vapply(pr$minutes, format, ""),
                    vapply(pr$hr, format, ""))
  ts <- range(pr$transition_s)
  ts <- if (ts[1] == ts[2]) sprintf("a time constant of %s s", format(ts[1])) else
    sprintf("time constants between %s and %s s", format(ts[1]), format(ts[2]))
  nm <- gsub("_", " ", tr$name %||% "custom")
  phases <- if (length(phases) > 1L)
    paste(paste(phases[-length(phases)], collapse = ", "), "and", phases[length(phases)]) else phases
  txt <- sprintf(paste("RR intervals were simulated with the SPARK model %s for %s %s protocol",
                       "of %d phase%s: %s. Heart rate and variability moved toward each phase's",
                       "level with %s."),
                 cite("spark"), if (grepl("^[aeiou]", nm)) "an" else "a", nm, nrow(pr),
                 if (nrow(pr) > 1L) "s" else "", phases, ts)
  pl <- attr(o, "planted_artifacts")
  if (!is.null(pl) && nrow(pl))
    txt <- paste(txt, sprintf("Known artifacts were then planted in %d beats (%s).", nrow(pl),
                              paste(sprintf("%d %s", as.vector(table(pl$type)),
                                            names(table(pl$type))), collapse = ", ")))
  txt
}

.describe_study <- function(o, cite) {
  s <- o$settings
  eff <- s$effects
  eff_txt <- if (!length(eff)) "with no true difference between groups or sessions" else
    paste("with true changes at the last session of", paste(vapply(names(eff), function(g)
      paste(sprintf("%s %+g", names(eff[[g]]), eff[[g]]), collapse = ", "), character(1)),
      sprintf("in %s", names(eff)), collapse = "; "))
  sprintf(paste("A study of %d participant%s per group (%s), each recorded at %s, was simulated",
                "from the dual-logistic model %s with SPARK beat-to-beat variability %s, %s,",
                "and between-participant variation in the curve parameters; each recording",
                "lasted %s min."),
          s$n_per_group, if (s$n_per_group == 1L) "" else "s", paste(s$groups, collapse = ", "),
          if (length(s$sessions) > 1L) sprintf("%d sessions (%s)", length(s$sessions),
            paste(s$sessions, collapse = ", ")) else "one session",
          cite("dual_logistic"), cite("spark"), eff_txt, format(s$duration))
}

.describe_regimes <- function(o, cite) {
  st <- o$settings
  what <- if (st$change_in == "mean") "the mean" else "the mean and the variance"
  sig <- if (st$signal == "hr") "heart rate" else "RR interval"
  res <- sprintf("The recording was split into %d segment(s) and %d regime(s).",
                 nrow(o$segments), nrow(o$regimes))
  if (st$method == "hmm") {
    return(paste(sprintf(paste("Changes of regime in the %s series were detected with a Markov-switching",
                               "autoregressive model %s, a hidden Markov model %s whose states differ in %s",
                               "and share an AR(1) term, fitted by expectation-maximisation and decoded with",
                               "the Viterbi algorithm; %s, and segments shorter than %g s were merged with",
                               "their closest neighbour."),
                         sig, cite("hamilton"), cite("rabiner"), what,
                         if (isTRUE(o$hmm$chosen_by_bic))
                           sprintf("the number of states (%d) was chosen by BIC among %s",
                                   length(o$hmm$mean), paste(o$hmm$bic$n_regimes, collapse = ", ")) else
                           sprintf("the number of states was set to %d", length(o$hmm$mean)),
                         st$min_length), res))
  }
  meth <- if (st$method == "pelt")
    sprintf("the pruned exact linear time (PELT) algorithm %s", cite("pelt")) else
    sprintf("binary segmentation %s", cite("binseg"))
  pen <- switch(st$penalty,
                mbic = sprintf("the modified Bayesian information criterion %s", cite("mbic")),
                bic = "the Bayesian information criterion", aic = "the Akaike information criterion",
                user = sprintf("a penalty of %.1f per change", st$penalty_value))
  ac <- if (st$autocorrelation_factor > 1)
    sprintf(", multiplied by (1 + phi)/(1 - phi) = %.2f to allow for the autocorrelation of the series",
            st$autocorrelation_factor) else ""
  grp <- if (nrow(o$regimes) < nrow(o$segments))
    " Segments were grouped into regimes by one-dimensional k-means on their means." else ""
  paste0(sprintf(paste("Changes in %s of the %s series were detected with %s and a Gaussian cost,",
                       "using %s as the penalty%s and a minimum segment length of %g s."),
                 what, sig, meth, pen, ac, st$min_length), grp, " ", res)
}

#' References used by methods_text(); every DOI is also cited in the help pages.
#' @noRd
.refs <- list(
  r = list(cite = "R Core Team", authors = "R Core Team", year = NULL,
           title = "R: A language and environment for statistical computing",
           source = "R Foundation for Statistical Computing", where = ", Vienna, Austria",
           url = "https://www.R-project.org/"),
  dual_logistic = list(cite = "Castillo-Aguilar et al., 2025",
    authors = "Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & N\u00fa\u00f1ez-Espinosa, C.",
    year = 2025, title = paste("Enhancing cardiovascular monitoring: a non-linear model for",
                               "characterizing RR interval fluctuations in exercise and recovery"),
    source = "Scientific Reports", where = ", 15, 8628", doi = "10.1038/s41598-025-93654-6"),
  band = list(cite = "Castillo-Aguilar et al., 2026a",
    authors = paste("Castillo-Aguilar, M., Medina-Ortiz, D., M\u00e9ndez Mu\u00f1oz, R., Mabe-Castro, D.,",
                    "Beelders, N., Uribe-Ojeda, A., Navarrete, M. A., & N\u00fa\u00f1ez-Espinosa, C."),
    year = "2026a", title = paste("BAND: a probabilistic framework for modeling non-stationary",
                                  "heart rate variability in rest-stress-rest dynamics"),
    source = "Technologies", where = ", 14(9), 528", doi = "10.3390/technologies14090528"),
  spark = list(cite = "Castillo-Aguilar et al., 2026b",
    authors = "Castillo-Aguilar, M., Beelders, N., & N\u00fa\u00f1ez-Espinosa, C.", year = "2026b",
    title = paste("SPARK: physiology-informed inference of latent cardiac autonomic dynamics",
                  "from RR intervals"),
    source = "bioRxiv", where = " (preprint)", doi = "10.64898/2026.11.06.764976"),
  pelt = list(cite = "Killick et al., 2012",
    authors = "Killick, R., Fearnhead, P., & Eckley, I. A.", year = 2012,
    title = "Optimal detection of changepoints with a linear computational cost",
    source = "Journal of the American Statistical Association", where = ", 107(500), 1590-1598",
    doi = "10.1080/01621459.2012.737745"),
  binseg = list(cite = "Scott & Knott, 1974", authors = "Scott, A. J., & Knott, M.", year = 1974,
    title = "A cluster analysis method for grouping means in the analysis of variance",
    source = "Biometrics", where = ", 30(3), 507-512", doi = "10.2307/2529204"),
  mbic = list(cite = "Zhang & Siegmund, 2007", authors = "Zhang, N. R., & Siegmund, D. O.", year = 2007,
    title = paste("A modified Bayes information criterion with applications to the analysis of",
                  "comparative genomic hybridization data"),
    source = "Biometrics", where = ", 63(1), 22-32", doi = "10.1111/j.1541-0420.2006.00662.x"),
  hamilton = list(cite = "Hamilton, 1989", authors = "Hamilton, J. D.", year = 1989,
    title = paste("A new approach to the economic analysis of nonstationary time series and the",
                  "business cycle"),
    source = "Econometrica", where = ", 57(2), 357-384", doi = "10.2307/1912559"),
  rabiner = list(cite = "Rabiner, 1989", authors = "Rabiner, L. R.", year = 1989,
    title = "A tutorial on hidden Markov models and selected applications in speech recognition",
    source = "Proceedings of the IEEE", where = ", 77(2), 257-286", doi = "10.1109/5.18626"),
  state = list(cite = "Castillo-Aguilar et al., 2026c",
    authors = "Castillo-Aguilar, M., Mabe-Castro, D., & N\u00fa\u00f1ez-Espinosa, C.", year = "2026c",
    title = "A systems theory of cardiac-autonomic trajectories and equilibria",
    source = "bioRxiv", where = " (preprint)", doi = "10.64898/2026.11.02.763675"),
  task_force = list(cite = "Task Force, 1996",
    authors = paste("Task Force of the European Society of Cardiology and the North American",
                    "Society of Pacing and Electrophysiology"),
    year = 1996, title = paste("Heart rate variability: standards of measurement, physiological",
                               "interpretation and clinical use"),
    source = "Circulation", where = ", 93(5), 1043-1065", doi = "10.1161/01.CIR.93.5.1043"),
  piskorski = list(cite = "Piskorski & Guzik, 2005", authors = "Piskorski, J., & Guzik, P.",
    year = 2005, title = "Filtering Poincar\u00e9 plots",
    source = "Computational Methods in Science and Technology", where = ", 11(1), 39-48",
    doi = "10.12921/cmst.2005.11.01.39-48"),
  hampel = list(cite = "Hampel, 1974", authors = "Hampel, F. R.", year = 1974,
    title = "The influence curve and its role in robust estimation",
    source = "Journal of the American Statistical Association", where = ", 69(346), 383-393",
    doi = "10.1080/01621459.1974.10482962"),
  huber = list(cite = "Huber, 1964", authors = "Huber, P. J.", year = 1964,
    title = "Robust estimation of a location parameter",
    source = "The Annals of Mathematical Statistics", where = ", 35(1), 73-101",
    doi = "10.1214/aoms/1177703732"),
  welch = list(cite = "Welch, 1967", authors = "Welch, P.", year = 1967,
    title = "The use of fast Fourier transform for the estimation of power spectra",
    source = "IEEE Transactions on Audio and Electroacoustics", where = ", 15(2), 70-73",
    doi = "10.1109/TAU.1967.1161901"),
  lomb = list(cite = "Lomb, 1976", authors = "Lomb, N. R.", year = 1976,
    title = "Least-squares frequency analysis of unequally spaced data",
    source = "Astrophysics and Space Science", where = ", 39, 447-462",
    doi = "10.1007/BF00648343"),
  pagani = list(cite = "Pagani et al., 1986",
    authors = paste("Pagani, M., Lombardi, F., Guzzetti, S., Rimoldi, O., Furlan, R.,",
                    "Pizzinelli, P., Sandrone, G., Malfatto, G., Dell'Orto, S., & Piccaluga, E."),
    year = 1986, title = paste("Power spectral analysis of heart rate and arterial pressure",
                               "variabilities as a marker of sympatho-vagal interaction in man",
                               "and conscious dog"),
    source = "Circulation Research", where = ", 59(2), 178-193", doi = "10.1161/01.RES.59.2.178"),
  brennan = list(cite = "Brennan et al., 2001",
    authors = "Brennan, M., Palaniswami, M., & Kamen, P.", year = 2001,
    title = paste("Do existing measures of Poincar\u00e9 plot geometry reflect nonlinear features of",
                  "heart rate variability?"),
    source = "IEEE Transactions on Biomedical Engineering", where = ", 48(11), 1342-1347",
    doi = "10.1109/10.959330"),
  richman = list(cite = "Richman & Moorman, 2000", authors = "Richman, J. S., & Moorman, J. R.",
    year = 2000, title = paste("Physiological time-series analysis using approximate entropy",
                               "and sample entropy"),
    source = "American Journal of Physiology-Heart and Circulatory Physiology",
    where = ", 278(6), H2039-H2049", doi = "10.1152/ajpheart.2000.278.6.H2039"),
  peng = list(cite = "Peng et al., 1995",
    authors = "Peng, C. K., Havlin, S., Stanley, H. E., & Goldberger, A. L.", year = 1995,
    title = paste("Quantification of scaling exponents and crossover phenomena in",
                  "nonstationary heartbeat time series"),
    source = "Chaos", where = ", 5(1), 82-87", doi = "10.1063/1.166141"),
  torrence = list(cite = "Torrence & Compo, 1998", authors = "Torrence, C., & Compo, G. P.",
    year = 1998, title = "A practical guide to wavelet analysis",
    source = "Bulletin of the American Meteorological Society", where = ", 79(1), 61-78",
    doi = "10.1175/1520-0477(1998)079<0061:APGTWA>2.0.CO;2"),
  cole = list(cite = "Cole et al., 1999",
    authors = "Cole, C. R., Blackstone, E. H., Pashkow, F. J., Snader, C. E., & Lauer, M. S.",
    year = 1999, title = paste("Heart-rate recovery immediately after exercise as a predictor",
                               "of mortality"),
    source = "New England Journal of Medicine", where = ", 341(18), 1351-1357",
    doi = "10.1056/NEJM199910283411804"),
  imai = list(cite = "Imai et al., 1994",
    authors = paste("Imai, K., Sato, H., Hori, M., Kusuoka, H., Ozaki, H., Yokoyama, H.,",
                    "Takeda, H., Inoue, M., & Kamada, T."), year = 1994,
    title = paste("Vagally mediated heart rate recovery after exercise is accelerated in",
                  "athletes but blunted in patients with chronic heart failure"),
    source = "Journal of the American College of Cardiology", where = ", 24(6), 1529-1535",
    doi = "10.1016/0735-1097(94)90150-3"),
  barbieri = list(cite = "Barbieri et al., 2005",
    authors = "Barbieri, R., Matten, E. C., Alabi, A. A., & Brown, E. N.", year = 2005,
    title = paste("A point-process model of human heartbeat intervals: new definitions of",
                  "heart rate and heart rate variability"),
    source = "American Journal of Physiology-Heart and Circulatory Physiology",
    where = ", 288(1), H424-H435", doi = "10.1152/ajpheart.00482.2003"),
  pan_tompkins = list(cite = "Pan & Tompkins, 1985", authors = "Pan, J., & Tompkins, W. J.",
    year = 1985, title = "A real-time QRS detection algorithm",
    source = "IEEE Transactions on Biomedical Engineering", where = ", BME-32(3), 230-236",
    doi = "10.1109/TBME.1985.325532"),
  holm = list(cite = "Holm, 1979", authors = "Holm, S.", year = 1979,
    title = "A simple sequentially rejective multiple test procedure",
    source = "Scandinavian Journal of Statistics", where = ", 6(2), 65-70",
    url = "https://www.jstor.org/stable/4615733"),
  pinheiro = list(cite = "Pinheiro & Bates, 2000", authors = "Pinheiro, J. C., & Bates, D. M.",
    year = 2000, title = "Mixed-effects models in S and S-PLUS", source = "Springer",
    where = "", doi = "10.1007/b98882"),
  lindstrom = list(cite = "Lindstrom & Bates, 1990", authors = "Lindstrom, M. J., & Bates, D. M.",
    year = 1990, title = "Nonlinear mixed effects models for repeated measures data",
    source = "Biometrics", where = ", 46(3), 673-687", doi = "10.2307/2532087"),
  burnham = list(cite = "Burnham & Anderson, 2004", authors = "Burnham, K. P., & Anderson, D. R.",
    year = 2004, title = "Multimodel inference: understanding AIC and BIC in model selection",
    source = "Sociological Methods & Research", where = ", 33(2), 261-304",
    doi = "10.1177/0049124104268644")
)
