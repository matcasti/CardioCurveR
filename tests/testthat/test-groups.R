grp_data <- function(n_per = 3, seed = 1) {
  set.seed(seed)
  grp <- rep(c("Control", "Training"), each = n_per)
  recs <- lapply(seq_along(grp), function(i) simulate_rri(duration = 15, artifacts = 0,
    seed = i, params = c(alpha = stats::rnorm(1, 820, 25), beta = stats::rnorm(1, -330, 20),
                         c = 0.85, lambda = -3, phi = if (grp[i] == "Training") -3 else -1.5,
                         tau = 6, delta = 3)))
  names(recs) <- sprintf("P%02d", seq_along(grp))
  list(recs = recs, design = data.frame(id = names(recs), group = grp, age = 60 + seq_along(grp)))
}
gd <- grp_data()
cf <- fit_cohort(gd$recs, gd$design, progress = FALSE)

test_that("fit_cohort fits every recording and keeps the design", {
  expect_s3_class(cf, "cohort_fit")
  expect_identical(cf$model, "dual-logistic")
  expect_identical(cf$terms, c("alpha", "beta", "c", "lambda", "phi", "tau", "delta"))
  p <- as.data.frame(cf)
  expect_identical(names(p), c("id", "group", "age", cf$terms))
  expect_identical(p$id, names(gd$recs))
  expect_identical(p$group, gd$design$group)
  expect_true(all(cf$status$status == "ok"))
  expect_equal(nrow(cf$status), 6)
  expect_true(all(cf$status$n_beats > 900))
  expect_named(cf$fits, names(gd$recs))
  # the per-recording estimates are the ones of estimate_RRi_curve()
  one <- estimate_RRi_curve(clean_rri(gd$recs$P01))
  expect_equal(unlist(p[1, cf$terms]), one$parameters, tolerance = 1e-6, ignore_attr = TRUE)
  # phi separates the groups
  expect_lt(max(p$phi[p$group == "Training"]), min(p$phi[p$group == "Control"]))
  expect_output(print(cf), "dual-logistic model on 6 recordings \\(6 fitted\\)")
  expect_output(print(cf), "design:    group, age")
})

local({
  registerS3method("tidy_fit", "toy_fit", function(x, conf_level = 0.95, ...)
    data.frame(term = "m", estimate = x$m, std_error = NA_real_, conf_low = NA_real_,
               conf_high = NA_real_), envir = asNamespace("CardioCurveR"))
})

test_that("fit_cohort takes files, long data frames, other models and functions", {
  dir <- file.path(tempdir(), "fit_cohort_files"); dir.create(dir, showWarnings = FALSE)
  on.exit(unlink(dir, recursive = TRUE), add = TRUE)
  for (i in 1:3) writeLines(as.character(round(gd$recs[[i]]$RRi)),
                            file.path(dir, sprintf("S%d.txt", i)))
  f <- fit_cohort(dir, progress = FALSE, model = function(r) {
    structure(list(m = mean(r$RRi)), class = "toy_fit")
  }, clean = FALSE)
  expect_s3_class(f, "cohort_fit")
  expect_identical(f$model, "custom")
  expect_identical(f$parameters$id, c("S1", "S2", "S3"))
  expect_false(anyNA(f$status$source))

  long <- do.call(rbind, lapply(names(gd$recs)[1:3], function(n)
    data.frame(subject = n, time = gd$recs[[n]]$time, RRi = gd$recs[[n]]$RRi)))
  fl <- fit_cohort(long, id = "subject", model = "band", progress = FALSE)
  expect_identical(fl$model, "BAND")
  expect_identical(fl$parameters$subject, names(gd$recs)[1:3])
  expect_true(all(c("alpha_s", "f_s", "c_s") %in% fl$terms))

  hr <- fit_cohort(gd$recs[1:2], model = "hrr", progress = FALSE, clean = FALSE)
  expect_identical(hr$model, "heart rate recovery")
  expect_true("hrr60" %in% hr$terms)
})

test_that("fit_cohort keeps going when a recording fails", {
  recs <- c(gd$recs[1:2], list(bad = c(800, 810)))
  expect_warning(f <- fit_cohort(recs, progress = FALSE), "1 of 3 recordings could not be fitted: bad")
  expect_identical(f$status$status, c("ok", "ok", "error"))
  expect_true(nzchar(f$status$message[3]))
  expect_identical(f$parameters$id, c("P01", "P02"))
  expect_error(suppressWarnings(fit_cohort(list(a = c(800, 810)), progress = FALSE)),
               "No recording could be fitted")
})

test_that("fit_cohort validates its input", {
  expect_error(fit_cohort(gd$recs, model = "spark"), "dual-logistic")
  expect_error(fit_cohort(gd$recs, model = 1), "model name or a function")
  expect_error(fit_cohort(gd$recs, design = "x"), "data frame")
  expect_error(fit_cohort(gd$recs, design = data.frame(name = 1)), "no `id` column")
  expect_error(fit_cohort(gd$recs, design = gd$design[1:3, ]), "no row for: P04")
  expect_error(fit_cohort(gd$recs, design = rbind(gd$design, gd$design)), "repeated ids")
  expect_error(fit_cohort(data.frame(RRi = 1:3), id = "who"), "no `who` column")
  expect_error(fit_cohort(gd$recs, id = c("a", "b")), "one column name")
  expect_error(fit_cohort(gd$recs, clean = "yes"), "clean")
  # the design may come in any order and with extra rows
  des <- rbind(gd$design[6:1, ], data.frame(id = "P99", group = "x", age = 1))
  f <- suppressWarnings(fit_cohort(gd$recs[1:2], des, progress = FALSE))
  expect_identical(f$parameters$group, c("Control", "Control"))
})

test_that("plot_parameters draws one panel per parameter", {
  p <- plot_parameters(cf, group = "group")
  expect_s3_class(p, "ggplot")
  b <- ggplot2::ggplot_build(p)
  expect_equal(length(unique(b$layout$layout$PANEL)), 7)
  expect_identical(p$labels$title, "Parameters of 6 recordings")
  expect_s3_class(plot_parameters(cf, parameters = "phi"), "ggplot")
  d <- data.frame(g = c("a", "b", "a", "b"), v = c(1, 2, 3, NA), w = 1:4)
  p2 <- plot_parameters(d, group = "g")
  expect_identical(levels(p2$data$parameter), c("v", "w"))
  expect_false(anyNA(p2$data$value))
  expect_error(plot_parameters(cf, parameters = "zeta"), "Unknown column")
  expect_error(plot_parameters(cf, group = "arm"), "`arm` was not found")
  expect_error(plot_parameters(1:3), "cohort_fit or a data frame")
  expect_error(plot_parameters(d, parameters = "g"), "numeric columns")
})

test_that("plot.cohort_fit draws group curves of the fits", {
  p <- plot(cf, group = "group")
  expect_s3_class(p, "ggplot")
  expect_identical(p$labels$x, "Time (min)")
  expect_match(p$labels$title, "across 6 recordings")
})

test_that("compare_groups matches lm() and adjusts across parameters", {
  cmp <- compare_groups(cf, ~ group)
  expect_s3_class(cmp, "group_comparison")
  expect_identical(names(cmp), c("parameter", "term", "estimate", "std_error", "conf_low",
                                 "conf_high", "df", "statistic", "p_value", "p_adjusted", "n"))
  expect_equal(nrow(cmp), 14)
  m <- lm(phi ~ group, data = as.data.frame(cf))
  r <- cmp[cmp$parameter == "phi" & cmp$term == "groupTraining", ]
  expect_equal(r$estimate, unname(coef(m)[2]))
  expect_equal(c(r$conf_low, r$conf_high), unname(confint(m)[2, ]))
  expect_equal(r$p_value, unname(summary(m)$coefficients[2, 4]))
  expect_lt(r$p_value, 0.001)
  slope <- cmp[cmp$term == "groupTraining", ]
  expect_equal(slope$p_adjusted, p.adjust(slope$p_value, "holm"))
  expect_true(all(is.na(cmp$p_adjusted[cmp$term == "(Intercept)"])))
  expect_s3_class(attr(cmp, "models")$phi, "lm")
  expect_output(print(cmp), "linear model: value ~group")
  expect_output(print(cmp), "p \\(holm\\)")

  none <- compare_groups(cf, ~ group + age, parameters = c("phi", "tau"), p_adjust = "none",
                         conf_level = 0.9)
  expect_equal(none$p_adjusted[none$term == "age"], none$p_value[none$term == "age"])
  expect_equal(attr(none, "conf_level"), 0.9)
  expect_output(print(compare_groups(cf, ~ 1, parameters = "phi")), "intercepts only")
})

test_that("compare_groups fits mixed models for repeated measures", {
  set.seed(3)
  d <- data.frame(participant = rep(1:10, 2), session = rep(c("pre", "post"), each = 10))
  u <- rnorm(10, 0, 0.5)
  d$phi <- -1.5 - 0.7 * (d$session == "pre") + u[d$participant] + rnorm(20, 0, 0.2)
  d$tau <- rnorm(20, 6, 0.3)
  cmp <- compare_groups(d, ~ session, random = ~ 1 | participant)
  expect_identical(unique(cmp$parameter), c("phi", "tau"))
  m <- nlme::lme(phi ~ session, random = ~ 1 | participant, data = d)
  r <- cmp[cmp$parameter == "phi" & cmp$term == "sessionpre", ]
  expect_equal(r$estimate, unname(nlme::fixef(m)[2]))
  expect_equal(r$df, 9)
  expect_lt(r$p_value, 0.001)
  expect_s3_class(attr(cmp, "models")$phi, "lme")
  expect_output(print(cmp), "linear mixed model")
  expect_error(compare_groups(d, ~ session, random = "participant"), "random")
})

test_that("compare_groups validates its input", {
  d <- data.frame(g = rep(c("a", "b"), 3), y = 1:6, z = c(1, NA, 3:6))
  expect_error(compare_groups(d, "g"), "one-sided")
  expect_error(compare_groups(d, y ~ g), "one-sided")
  expect_error(compare_groups(d, ~ arm), "Unknown column")
  expect_error(compare_groups(d, ~ g, parameters = "w"), "Unknown column")
  expect_error(compare_groups(d, ~ g, parameters = "g"), "numeric columns|design variable")
  expect_error(compare_groups(d, ~ g, conf_level = 2), "conf_level")
  expect_error(compare_groups(d, ~ g, p_adjust = "magic"), "arg")
  expect_error(compare_groups(list(), ~ g), "cohort_fit or a data frame")
  expect_error(compare_groups(d[1:2, ], ~ g, parameters = "y"), "Too few recordings")
  expect_error(compare_groups(data.frame(g = "a"), ~ g), "No parameters")
  out <- compare_groups(d, ~ g)
  expect_equal(unique(out$n[out$parameter == "z"]), 5)
})

test_that("plot.group_comparison draws estimates and readable terms", {
  cmp <- compare_groups(cf, ~ group)
  p <- plot(cmp)
  expect_s3_class(p, "ggplot")
  expect_identical(levels(p$data$term), "group: Training")
  expect_identical(p$labels$title, "Differences in model parameters")
  expect_true("p < 0.05" %in% p$data$sig)
  p2 <- plot(cmp, intercept = TRUE)
  expect_true("(Intercept)" %in% levels(p2$data$term))
  expect_error(plot(compare_groups(cf, ~ 1, parameters = "phi")), "intercepts only")
  expect_identical(CardioCurveR:::.pretty_terms(c("groupB", "age", "groupB:sessionpre"),
                                                c("group", "session", "age")),
                   c("group: B", "age", "group: B \u00d7 session: pre"))
})

test_that("fit_mixed_curve recovers a group difference with partial pooling", {
  skip_on_cran()
  gd2 <- grp_data(4, seed = 2)
  mm <- fit_mixed_curve(gd2$recs, gd2$design, ~ group, progress = FALSE)
  expect_s3_class(mm, "mixed_curve")
  expect_equal(mm$n_clusters, 8)
  expect_true(length(mm$random) >= 2)
  t <- tidy_fit(mm)
  expect_identical(names(t), c("term", "estimate", "std_error", "conf_low", "conf_high", "df",
                               "statistic", "p_value"))
  expect_equal(nrow(t), 14)
  expect_equal(unique(t$df), 6)
  d_phi <- t[t$term == "phi.groupTraining", ]
  expect_equal(d_phi$estimate, -1.5, tolerance = 0.15)
  expect_lt(d_phi$p_value, 0.001)
  expect_gt(t$p_value[t$term == "tau.groupTraining"], 0.01)
  expect_equal(coef(mm), stats::setNames(t$estimate, t$term))
  expect_s3_class(logLik(mm), "logLik")
  # binned data: about one row per 5 s
  expect_equal(nrow(mm$data), 8 * 180, tolerance = 0.02)

  nd <- data.frame(time = c(0, 7, 14), group = "Training")
  pr <- predict(mm, nd)
  expect_length(pr, 3)
  expect_lt(pr[2], pr[1])
  expect_length(predict(mm), nrow(mm$data))
  expect_length(predict(mm, transform(nd, .cluster = "P05"), level = 1), 3)
  expect_error(predict(mm, nd, level = 2), "level")
  expect_error(predict(mm, data.frame(t = 1)), "time")
  expect_error(predict(mm, data.frame(time = 1)), "group")
  expect_error(predict(mm, nd, level = 1), ".cluster")

  expect_output(print(mm), "dual-logistic mixed model, 8 recordings, fixed ~group")
  expect_output(print(mm), "bins of 5 s")
  p <- plot(mm)
  expect_s3_class(p, "ggplot")
  expect_identical(p$labels$title, "Dual-logistic mixed model")
  expect_s3_class(plot(mm, points = FALSE), "ggplot")
  ft <- fit_table(mm, format = "long")
  expect_true("phi.groupTraining" %in% ft$term)

  one <- fit_mixed_curve(gd2$recs[1:4], random = c("alpha", "beta"), bin = 10, progress = FALSE)
  expect_identical(one$random, c("alpha", "beta"))
  expect_equal(nrow(tidy_fit(one)), 7)
  expect_output(print(one), "4 recordings\n")
  expect_identical(plot(one)$labels$subtitle, "Population curve over 4 recordings")
})

test_that("fit_mixed_curve supports clusters of several recordings", {
  skip_on_cran()
  gd3 <- grp_data(3, seed = 4)
  des <- data.frame(id = names(gd3$recs), person = rep(c("A", "B", "C"), 2),
                    session = rep(c("pre", "post"), each = 3))
  mm <- fit_mixed_curve(gd3$recs, des, ~ session, cluster = "person",
                        random = c("alpha", "beta"), progress = FALSE)
  expect_equal(mm$n_clusters, 3)
  expect_output(print(mm), "3 persons")
})

test_that("fit_mixed_curve validates its input", {
  expect_error(fit_mixed_curve(gd$recs, fixed = "group"), "one-sided")
  expect_error(fit_mixed_curve(gd$recs, random = "zeta"), "must name parameters")
  expect_error(fit_mixed_curve(gd$recs, bin = -1), "bin")
  expect_error(fit_mixed_curve(gd$recs, control = 1), "list")
  expect_error(fit_mixed_curve(gd$recs, gd$design, ~ arm, progress = FALSE), "Unknown column")
  expect_error(fit_mixed_curve(gd$recs, gd$design, cluster = "person", progress = FALSE),
               "Unknown column")
  expect_error(fit_mixed_curve(gd$recs[1:2], progress = FALSE), "At least 3 recordings")
})

test_that("methods_text describes the group analyses", {
  m <- methods_text(cf, compare_groups(cf, ~ group), software = FALSE)
  txt <- as.character(m)
  expect_match(txt, "Each recording was fitted separately with the dual-logistic model")
  expect_match(txt, "6 of 6 recordings were fitted")
  expect_match(txt, "Each of the 7 parameters was regressed on the design with a linear model on group")
  expect_match(txt, "Holm method \\(Holm, 1979\\)")
  expect_match(txt, "jstor.org/stable/4615733")
  d2 <- data.frame(participant = rep(1:6, 2), session = rep(c("pre", "post"), each = 6),
                   phi = c(1, 2, 3, 2, 1, 3, 2, 3, 4, 3, 2, 5))
  m2 <- as.character(methods_text(compare_groups(d2, ~ session, random = ~ 1 | participant,
                                                 p_adjust = "BH"), software = FALSE))
  expect_match(m2, "The parameter phi was regressed")
  expect_match(m2, "random intercept for each participant")
  expect_match(m2, "10.1007/b98882")
  expect_no_match(m2, "adjusted")
  m3 <- as.character(methods_text(compare_groups(cf, ~ group, parameters = c("phi", "tau"),
                                                 p_adjust = "BH"), software = FALSE))
  expect_match(m3, "adjusted across parameters \\(BH\\)")
  mm <- structure(list(fixed = ~ group, random = c("alpha", "beta"), cluster = "person",
                       id = "id", bin = 5, n_clusters = 10, k = 2), class = "mixed_curve")
  m4 <- as.character(methods_text(mm, software = FALSE))
  expect_match(m4, "random effects on alpha and beta for each person")
  expect_match(m4, "8 degrees of freedom")
  expect_match(m4, "10.2307/2532087")
})
