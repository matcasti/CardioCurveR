# Simulate a study with groups and sessions

Builds a whole study of exercise tests with a known effect: participants
drawn from a population, assigned to groups, recorded in one or more
sessions, with an effect of the group on the dual-logistic parameters in
the last session. Each recording comes from
[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)
(SPARK engine), so it can go through
[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md),
[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
or
[`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md),
and the estimates can be compared with the truth. This is how the
dataset
[sim_cohort](https://matcasti.github.io/CardioCurveR/reference/sim_cohort.md)
was made, and it is meant for teaching study design, power and the
two-stage analysis.

## Usage

``` r
# S3 method for class 'rri_study'
tidy_fit(x, conf_level = 0.95, ...)

simulate_study(
  n_per_group = 5,
  groups = c("Control", "Training"),
  sessions = c("pre", "post"),
  effects = list(Training = c(alpha = 40, phi = -1, c = 0.1, vagal = 0.1)),
  population = c(alpha = 820, beta = -380, c = 0.8, lambda = -3, phi = -1.6, tau = 5,
    delta = 3, vagal = 0.38),
  between_sd = c(alpha = 40, beta = 30, c = 0.04, lambda = 0.3, phi = 0.15, tau = 0.2,
    delta = 0.2, vagal = 0.04),
  duration = 15,
  artifacts = 0.01,
  seed = NULL
)
```

## Arguments

- x:

  An `rri_study` object.

- conf_level:

  Not used; kept for the shape of
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md).

- ...:

  Not used.

- n_per_group:

  Participants in each group (default 5).

- groups:

  Group names (default `c("Control", "Training")`).

- sessions:

  Session names (default `c("pre", "post")`). With one session the
  effect is a difference between groups.

- effects:

  Named list with one entry per group that changes: a named vector of
  changes added to the parameters in the last session. Any of the
  dual-logistic parameters (`alpha`, `beta`, `c`, `lambda`, `phi`,
  `tau`, `delta`) and `vagal` (resting vagal tone of the SPARK engine,
  Hz). The default makes training slow the resting heart rate and speed
  up the recovery.

- population:

  Named vector of the population means of the dual-logistic parameters
  and `vagal`.

- between_sd:

  Named vector of the between-participant SDs of the same parameters (0
  or missing means no variation).

- duration:

  Length of each recording in minutes (default 15).

- artifacts:

  Share of beats replaced by artifacts in each recording (default 0.01).

- seed:

  Optional random seed.

## Value

An object of class `rri_study`: a list with `data` (a long data frame
with `id`, `participant`, `group`, `session`, `time` in seconds and
`RRi`, like
[sim_cohort](https://matcasti.github.io/CardioCurveR/reference/sim_cohort.md)),
`design` (one row per recording) and `truth` (the true parameters of
each recording). It has [`print()`](https://rdrr.io/r/base/print.html)
and [`plot()`](https://rdrr.io/r/graphics/plot.default.html) methods.

## See also

[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md),
[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md),
[sim_cohort](https://matcasti.github.io/CardioCurveR/reference/sim_cohort.md),
[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md).

## Examples

``` r
st <- simulate_study(n_per_group = 3, duration = 12, seed = 1)
st
#> <rri_study> 6 participants (3 per group: Control, Training), 2 session(s): pre, post
#>   12 recordings of 12 min, 12180 beats in all
#>   True effects in the last session:
#>     Training: alpha +40, phi -1, c +0.1, vagal +0.1
#>   Use $data with fit_cohort(), $design for the design and $truth for the true parameters.
plot(st)


# Fit everyone and compare the change in recovery with the truth
# \donttest{
cf <- fit_cohort(st$data, st$design, progress = FALSE)
compare_groups(cf, ~ group * session, random = ~ 1 | participant, parameters = "phi")
#> <group_comparison> linear mixed model: value ~group * session, random ~1 | participant
#>  parameter term                      estimate 95% CI          p     p (holm)
#>  phi       groupTraining             -0.245   [-0.914, 0.424] 0.367 0.367   
#>  phi       sessionpost               0.357    [-0.312, 1.03]  0.212 0.212   
#>  phi       groupTraining:sessionpost -1.39    [-2.34, -0.447] 0.015 0.015   
aggregate(phi ~ group + session, st$truth, mean)
#>      group session       phi
#> 1  Control     pre -1.449397
#> 2 Training     pre -1.852633
#> 3  Control    post -1.449397
#> 4 Training    post -2.852633
# }
```
