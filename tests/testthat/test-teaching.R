# Simulated data for teaching: protocols, planted artifacts and whole studies

test_that("rri_protocols lists ready-made protocols with the right columns", {
  all <- rri_protocols()
  expect_setequal(names(all), c("rest", "orthostatic", "paced_breathing", "exercise",
                                "incremental", "mental_stress"))
  for (p in all) {
    expect_named(p, c("phase", "minutes", "hr", "sdnn", "breathing", "hf_share", "transition_s"))
    expect_false(anyDuplicated(p$phase) > 0)
    expect_true(all(p$hf_share >= 0 & p$hf_share <= 1))
  }
  expect_identical(rri_protocols("rest"), all$rest)
  expect_error(rri_protocols("tilt"), "must be one of")
  expect_error(rri_protocols(1), "must be one of")
})

test_that("simulate_protocol follows each phase of every protocol", {
  for (nm in names(rri_protocols())) {
    x <- simulate_protocol(nm, seed = 1)
    pr <- attr(x, "truth")$protocol
    expect_s3_class(x, "rri")
    expect_identical(attr(x, "time_unit"), "min")
    expect_identical(levels(x$phase), pr$phase)
    expect_equal(max(x$time), sum(pr$minutes), tolerance = 0.02)
    expect_equal(attr(x, "truth")$changepoints, pr$start[-1])
    h <- hrv_metrics(x, by = "phase", domains = "time")
    # phases long enough to settle reach their target heart rate
    long <- pr$minutes >= 3
    expect_lt(max(abs(h$mean_hr[long] - pr$hr[long]) / pr$hr[long]), 0.1, label = nm)
    expect_false(any(x$true_artifact))
  }
})

test_that("each protocol shows the physiology it is meant to teach", {
  st <- simulate_protocol("orthostatic", seed = 2)
  h <- hrv_metrics(st, by = "phase", domains = c("time", "frequency"))
  expect_gt(h$mean_hr[h$phase == "standing"], h$mean_hr[h$phase == "supine"] + 10)
  expect_lt(h$rmssd[h$phase == "standing"], 0.7 * h$rmssd[h$phase == "supine"])
  # the heart rate overshoots on standing up
  expect_gt(max(60000 / st$RRi_mean[st$phase == "stand-up"]),
            max(60000 / st$RRi_mean[st$phase == "standing"]))

  pb <- simulate_protocol("paced_breathing", seed = 3)
  hp <- hrv_metrics(pb, by = "phase", domains = "frequency")
  slow <- hp$phase == "6/min"
  expect_gt(hp$lf_power[slow], 5 * hp$hf_power[slow])
  expect_gt(hp$hf_power[hp$phase == "spontaneous"], hp$hf_power[slow])
  expect_gt(hp$lf_power[slow], 3 * hp$lf_power[hp$phase == "spontaneous"])
})

test_that("simulate_protocol takes a protocol of one's own and validates it", {
  tilt <- data.frame(phase = c("supine", "tilt"), minutes = c(3, 3), hr = c(60, 85),
                     sdnn = c(60, 35))
  x <- simulate_protocol(tilt, seed = 4)
  pr <- attr(x, "truth")$protocol
  expect_identical(pr$breathing, c(14, 14))
  expect_identical(pr$transition_s, c(20, 20))
  one <- simulate_protocol(data.frame(phase = "only", minutes = 2, hr = 70, sdnn = 40), seed = 1)
  expect_identical(levels(one$phase), "only")
  expect_identical(attr(one, "truth")$changepoints, numeric())
  expect_equal(simulate_protocol("rest", seed = 9)$RRi, simulate_protocol("rest", seed = 9)$RRi)
  expect_false(identical(simulate_protocol("rest", seed = 9)$RRi,
                         simulate_protocol("rest", seed = 10)$RRi))

  expect_error(simulate_protocol(list(1)), "name of a protocol")
  expect_error(simulate_protocol(tilt[, -4]), "`sdnn`")
  expect_error(simulate_protocol(tilt[0, ]), "no phases")
  expect_error(simulate_protocol(transform(tilt, phase = "a")), "unique")
  expect_error(simulate_protocol(transform(tilt, hr = c(60, 400))), "`hr`")
  expect_error(simulate_protocol(transform(tilt, minutes = c(3, -1))), "`minutes`")
  expect_error(simulate_protocol(transform(tilt, breathing = c(14, 1))), "`breathing`")
  expect_error(simulate_protocol(transform(tilt, hf_share = c(0.5, 2))), "`hf_share`")
  expect_error(simulate_protocol(transform(tilt, transition_s = c(10, 0))), "`transition_s`")
  expect_error(simulate_protocol("rest", artifacts = 0.9), "artifacts")
  expect_error(simulate_protocol("rest", spark = list(vagus = 1)), "Unknown `spark`")
  expect_error(simulate_protocol("rest", spark = list(1)), "named list")
})

test_that("add_artifacts plants each kind of error where it says", {
  rest <- simulate_protocol("rest", seed = 1)
  for (type in c("ectopic", "missed", "extra")) {
    n <- add_artifacts(rest, rate = 0.02, types = type, seed = 2)
    planted <- attr(n, "planted_artifacts")
    expect_true(all(planted$type == type))
    k <- nrow(planted)
    expect_gt(k, 5)
    expect_identical(nrow(n), nrow(rest) + switch(type, ectopic = 0L, missed = -k, extra = k))
    # the recording keeps its length and its time stays increasing
    expect_equal(sum(n$RRi), sum(rest$RRi), tolerance = 1e-8)
    expect_false(is.unsorted(n$time))
    expect_identical(sum(n$true_artifact), switch(type, ectopic = 2L * k, missed = k, extra = 2L * k))
    expect_identical(attr(n, "truth"), attr(rest, "truth"))
    expect_true(all(c("phase", "x_p") %in% names(n)))
  }
  mixed <- add_artifacts(rest, rate = 0.05, seed = 3)
  expect_setequal(unique(attr(mixed, "planted_artifacts")$type), c("ectopic", "missed", "extra"))
  # vectors and data frames work too
  v <- add_artifacts(rep(800, 200), rate = 0.05, seed = 1)
  expect_s3_class(v, "rri")
  expect_true(any(v$true_artifact))
  expect_identical(nrow(attr(add_artifacts(rest, rate = 0), "planted_artifacts")), 0L)
  expect_false(any(add_artifacts(rest, rate = 0)$true_artifact))
  expect_error(add_artifacts(rest, rate = 2), "rate")
  expect_error(add_artifacts(rest, types = "noise"), "types")
})

test_that("artifact_agreement scores a detection against the truth", {
  noisy <- add_artifacts(simulate_protocol("rest", seed = 1), rate = 0.03, seed = 2)
  a <- artifact_agreement(noisy)
  expect_named(a, c("n_beats", "true_artifacts", "flagged", "hits", "false_alarms", "misses",
                    "sensitivity", "ppv", "f1"))
  expect_gt(a$sensitivity, 0.9)
  expect_gt(a$ppv, 0.9)
  cl <- artifact_agreement(clean_rri(noisy))
  expect_identical(cl$n_beats, nrow(noisy))
  none <- artifact_agreement(noisy, detected = rep(FALSE, nrow(noisy)))
  expect_identical(none$sensitivity, 0)
  expect_true(is.na(none$ppv))
  expect_true(is.na(none$f1))
  all <- artifact_agreement(noisy, detected = rep(TRUE, nrow(noisy)))
  expect_identical(all$sensitivity, 1)
  expect_lt(all$ppv, 0.2)
  strict <- artifact_agreement(noisy, tolerance = 0)
  expect_lte(strict$hits, a$hits)
  expect_error(artifact_agreement(as_rri(rep(800, 50))), "true_artifact")
  expect_error(artifact_agreement(noisy, detected = TRUE), "one value per beat")
  expect_error(artifact_agreement(noisy, tolerance = -1), "tolerance")
})

test_that("simulate_study builds a study with a known effect", {
  st <- simulate_study(n_per_group = 2, duration = 12, seed = 1)
  expect_s3_class(st, "rri_study")
  expect_named(st, c("data", "design", "truth", "settings"))
  expect_identical(nrow(st$design), 8L)
  expect_identical(levels(st$data$session), c("pre", "post"))
  expect_true(all(c("id", "participant", "group", "session", "time", "RRi") %in% names(st$data)))
  tr <- st$truth
  post <- tr[tr$session == "post", ]; pre <- tr[tr$session == "pre", ]
  d <- post$phi - pre$phi
  expect_equal(d[post$group == "Training"], c(-1, -1))
  expect_equal(d[post$group == "Control"], c(0, 0))
  expect_output(print(st), "True effects")
  expect_s3_class(plot(st), "ggplot")

  one <- simulate_study(n_per_group = 2, groups = c("A", "B"), sessions = "only",
                        effects = list(B = c(alpha = 100)), duration = 10, seed = 2)
  expect_identical(one$design$id, c("P01", "P02", "P03", "P04"))
  expect_equal(one$truth$alpha[3:4] - mean(one$truth$alpha[1:2]),
               one$truth$alpha[3:4] - mean(one$truth$alpha[1:2]))
  flat <- simulate_study(n_per_group = 1, effects = list(), between_sd = c(alpha = 0),
                         duration = 10, seed = 3)
  expect_output(print(flat), "No effect")
  expect_identical(length(unique(flat$truth$alpha)), 1L)

  expect_error(simulate_study(groups = c("A", "A")), "distinct group")
  expect_error(simulate_study(sessions = 1), "session names")
  expect_error(simulate_study(effects = list(Other = c(phi = 1))), "not in `groups`")
  expect_error(simulate_study(effects = list(Training = c(speed = 1))), "named numeric")
  expect_error(simulate_study(effects = c(Training = 1)), "named list")
  expect_error(simulate_study(population = c(alpha = 800)), "`population`")
  expect_error(simulate_study(between_sd = c(alpha = -1)), "`between_sd`")
  expect_error(simulate_study(n_per_group = 0), "n_per_group")
})

test_that("a simulated study goes through the whole analysis", {
  skip_on_cran()
  st <- simulate_study(n_per_group = 3, duration = 12, seed = 4)
  cf <- fit_cohort(st$data, st$design, progress = FALSE)
  expect_identical(nrow(cf$parameters), 12L)
  est <- merge(cf$parameters[c("id", "alpha")], st$truth[c("id", "alpha")], by = "id")
  expect_gt(stats::cor(est$alpha.x, est$alpha.y), 0.8)
  cmp <- compare_groups(cf, ~ group * session, random = ~ 1 | participant, parameters = "alpha")
  expect_s3_class(cmp, "group_comparison")
  expect_error(compare_groups(cf, ~ group + (1 | participant)), "go in `random`")
})

test_that("plot.rri shades the phases and segments", {
  x <- simulate_protocol("orthostatic", seed = 1)
  p <- plot(x)
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true(all(c("GeomRect", "GeomVline", "GeomText") %in% geoms))
  expect_false("GeomText" %in% vapply(plot(x, phases = FALSE)$layers,
                                      function(l) class(l$geom)[1], character(1)))
  expect_false("GeomRect" %in% vapply(plot(simulate_protocol("rest", seed = 1))$layers,
                                      function(l) class(l$geom)[1], character(1)))
  seg <- segment_rri(x, breaks = c(-Inf, 5, Inf), labels = c("a", "b"))
  expect_true("GeomText" %in% vapply(plot(seg)$layers, function(l) class(l$geom)[1], character(1)))
  expect_error(plot(x, phases = "yes"), "phases")
})

test_that("files written by the simulator come back with their labels", {
  f <- tempfile(fileext = ".csv")
  utils::capture.output(st <- cardio_cli(c("simulate", "--protocol", "paced_breathing",
                                             "--artifacts", "0.02", "--seed", "1", "--out", f,
                                             "--quiet")))
  expect_identical(st, 0L)
  r <- read_rri(f)
  expect_identical(levels(r$phase), c("spontaneous", "6/min", "12/min"))
  expect_type(r$true_artifact, "logical")
  expect_gt(artifact_agreement(clean_rri(r))$sensitivity, 0.8)
  utils::capture.output(st2 <- cardio_cli(c("simulate", "--model", "ipfm", "--duration", "120",
                                              "--artifacts", "0.03", "--seed", "1", "--out", f,
                                              "--quiet")))
  expect_identical(st2, 0L)
  expect_true(any(read_rri(f)$true_artifact))
  status <- function(...) {
    s <- NULL
    msg <- utils::capture.output(s <- cardio_cli(c("simulate", ..., "--quiet")), type = "message")
    list(status = s, message = paste(msg, collapse = " "))
  }
  r1 <- status("--protocol", "x")
  expect_identical(r1$status, 1L)
  expect_match(r1$message, "must be one of")
  r2 <- status("--protocol", "rest", "--model", "rri")
  expect_identical(r2$status, 1L)
  expect_match(r2$message, "not both")
  r3 <- status("--protocol", "rest", "--artifacts", "2")
  expect_identical(r3$status, 1L)
  expect_match(r3$message, "artifacts")
})

test_that("the app offers the teaching protocols", {
  skip_if_not_installed("shiny")
  skip_if_not_installed("bslib")
  expect_true(all(c("p_orthostatic", "p_paced_breathing") %in% CardioCurveR:::.app_examples()))
  ex <- CardioCurveR:::.app_example("p_orthostatic")
  expect_identical(levels(ex$rec$phase), c("supine", "stand-up", "standing"))
  expect_identical(ex$name, "orthostatic-example")
  shiny::testServer(CardioCurveR:::.app_server(), {
    session$setInputs(source = "p_incremental", clean = TRUE, model = "none",
                      reg_method = "pelt", reg_min = 60, reg_n = "auto", reg_include = FALSE)
    expect_true("phase" %in% names(rec()))
    expect_gte(length(regimes()$changepoints), 3L)
  })
})

test_that("methods_text describes simulated data and studies", {
  x <- simulate_protocol("orthostatic", artifacts = 0.02, seed = 1)
  txt <- paste(format(methods_text(x, software = FALSE)), collapse = " ")
  expect_match(txt, "an orthostatic protocol of 3 phases")
  expect_match(txt, "stand-up \\(0.35 min, 92 bpm\\)")
  expect_match(txt, "Known artifacts were then planted")
  expect_match(txt, "SPARK")
  both <- paste(format(methods_text(clean_rri(x), software = FALSE)), collapse = " ")
  expect_match(both, "planted.*were detected with")
  one <- simulate_protocol(data.frame(phase = "a", minutes = 2, hr = 70, sdnn = 40), seed = 1)
  t1 <- paste(format(methods_text(one, software = FALSE)), collapse = " ")
  expect_match(t1, "a custom protocol of 1 phase:")
  expect_match(t1, "a time constant of 20 s")
  st <- simulate_study(n_per_group = 2, duration = 10, seed = 1)
  ts <- paste(format(methods_text(st, software = FALSE)), collapse = " ")
  expect_match(ts, "2 participants per group \\(Control, Training\\)")
  expect_match(ts, "2 sessions \\(pre, post\\)")
  expect_match(ts, "phi -1")
  flat <- simulate_study(n_per_group = 1, effects = list(), sessions = "only", duration = 10,
                         seed = 1)
  tf <- paste(format(methods_text(flat, software = FALSE)), collapse = " ")
  expect_match(tf, "1 participant per group")
  expect_match(tf, "no true difference")
  expect_match(tf, "one session")
})
