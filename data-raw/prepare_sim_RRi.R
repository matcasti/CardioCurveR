# Example datasets, generated with the SPARK engine of simulate_rri():
# beat times come from an integrate-and-fire pacemaker driven by a vagal-like
# and a sympathetic-like drive, so the series behave like real recordings.
devtools::load_all()

# One recording: rest, a bout of exercise and recovery ---------------------
rr <- simulate_rri(
  duration = 20,
  params = c(alpha = 800, beta = -400, c = 0.75, lambda = -3, phi = -2, tau = 6, delta = 3),
  sd_params = c(alpha_s = 40, f_s = -0.6, c_s = 0.8),
  artifacts = 0.02, seed = 123
)
sim_RRi <- data.frame(time = rr$time, RRi_simulated = round(rr$RRi, 1))
usethis::use_data(sim_RRi, overwrite = TRUE, compress = "xz")

# A small study: 10 participants, two groups, before and after training ---
set.seed(2027)
participants <- data.frame(
  participant = sprintf("P%02d", 1:10),
  group = rep(c("Control", "Training"), each = 5),
  age = round(stats::runif(10, 20, 35))
)
recs <- list()
for (i in seq_len(nrow(participants))) {
  p <- participants[i, ]
  base <- c(alpha = stats::rnorm(1, 820, 40), beta = stats::rnorm(1, -380, 30),
            c = stats::rnorm(1, 0.8, 0.04), lambda = stats::rnorm(1, -3, 0.3),
            phi = stats::rnorm(1, -1.6, 0.15), tau = stats::rnorm(1, 5, 0.2),
            delta = stats::rnorm(1, 3, 0.2))
  vagal <- stats::runif(1, 0.3, 0.45)
  for (session in c("pre", "post")) {
    pr <- base
    v <- vagal
    if (session == "post" && p$group == "Training") {
      # Training: slower resting heart rate, faster and fuller recovery
      pr[["alpha"]] <- pr[["alpha"]] + 40
      pr[["phi"]] <- pr[["phi"]] - 1
      pr[["c"]] <- min(pr[["c"]] + 0.1, 1)
      v <- v + 0.1
    }
    sim <- simulate_rri(duration = 15, params = pr,
                        sd_params = c(alpha_s = stats::rnorm(1, 40, 6), f_s = -0.6, c_s = 0.8),
                        artifacts = 0.01, spark = list(vagal = v))
    recs[[length(recs) + 1L]] <- data.frame(
      id = paste(p$participant, session, sep = "_"), participant = p$participant,
      group = p$group, session = session, age = p$age,
      time = round(sim$time * 60, 3), RRi = round(sim$RRi, 1)
    )
  }
}
sim_cohort <- do.call(rbind, recs)
sim_cohort$group <- factor(sim_cohort$group, c("Control", "Training"))
sim_cohort$session <- factor(sim_cohort$session, c("pre", "post"))
rownames(sim_cohort) <- NULL
usethis::use_data(sim_cohort, overwrite = TRUE, compress = "xz")
