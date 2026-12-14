# Figures for the gallery on the home page of the website.
# Run from the package root: Rscript data-raw/gallery.R
devtools::load_all(quiet = TRUE)
out <- "pkgdown/assets/gallery"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
save <- function(p, name, w = 6, h = 3.6)
  ggplot2::ggsave(file.path(out, paste0(name, ".svg")), p, width = w, height = h)

rr <- clean_rri(simulate_rri(seed = 1))
save(plot(rr) + ggplot2::labs(subtitle = "Artifacts found and corrected"), "clean")

fit <- estimate_RRi_curve(rr)
save(plot(fit, which = "fit"), "dual-logistic")

save(plot(psd_rri(rr[rr$time < 5, ])), "spectrum")

ecg <- simulate_ecg(seed = 3, fs = 250, noise = 0.03, baseline = 0.15)
save(plot_ecg(ecg, from = 2, to = 8), "ecg")

set.seed(1)
group <- rep(c("Control", "Training"), each = 6)
recs <- lapply(seq_along(group), function(i) simulate_rri(
  duration = 15, seed = i, artifacts = 0.005,
  params = c(alpha = rnorm(1, 820, 30), beta = rnorm(1, -330, 25), c = 0.85, lambda = -3,
             phi = if (group[i] == "Training") -3 else -1.6, tau = 6, delta = 3)))
names(recs) <- sprintf("P%02d", seq_along(recs))
design <- data.frame(id = names(recs), group = group, age = round(runif(12, 55, 75)))
cf <- fit_cohort(recs, design, progress = FALSE)
save(plot(cf, group = "group"), "groups")
save(plot(compare_groups(cf, ~ group, parameters = c("alpha", "beta", "phi", "tau"))) +
       ggplot2::labs(subtitle = "Training minus control, 95% CI"), "forest")

reg <- detect_regimes(clean_rri(as_rri(sim_RRi, time_unit = "min")), method = "hmm", n_regimes = 3)
save(plot(reg) + ggplot2::labs(subtitle = "Three regimes found without protocol times"), "regimes")
