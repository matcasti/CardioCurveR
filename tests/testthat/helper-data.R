# Shared fixtures for the tests
sim_rr <- function(n = 600, mean = 800, sd = 30, seed = 1) {
  set.seed(seed)
  round(mean + sd * stats::rnorm(n))
}
dl_truth <- c(alpha = 800, beta = -380, c = 0.85, lambda = -3, phi = -2, tau = 6, delta = 3)
