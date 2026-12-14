# One-stage mixed model of the dual-logistic curve

Fits the dual-logistic model to all recordings at once as a nonlinear
mixed-effects model (Lindstrom and Bates, 1990). Every parameter can
depend on the design (`fixed`), and recordings differ from the group
curve through random effects that are shrunk towards it (partial
pooling). This borrows strength across participants, so short or noisy
recordings do not pull the group estimates as much as in a two-stage
analysis.

## Usage

``` r
fit_mixed_curve(
  x,
  design = NULL,
  fixed = ~1,
  random = c("alpha", "beta", "c", "lambda", "phi", "tau", "delta"),
  cluster = "id",
  bin = 5,
  id = "id",
  pattern = "\\.(txt|csv|tsv|dat|rr|hrm|xlsx?|gz|fit|edf|bdf)$",
  recursive = FALSE,
  read_args = list(),
  clean = TRUE,
  clean_args = list(),
  control = list(),
  workers = 1L,
  progress = interactive()
)

# S3 method for class 'mixed_curve'
tidy_fit(x, conf_level = 0.95, ...)

# S3 method for class 'mixed_curve'
coef(object, ...)

# S3 method for class 'mixed_curve'
logLik(object, ...)

# S3 method for class 'mixed_curve'
predict(object, newdata = NULL, level = 0, ...)

# S3 method for class 'mixed_curve'
plot(x, y, ..., points = TRUE)
```

## Arguments

- design:

  A data frame with one row per recording: an `id` column whose values
  match the recording names (file names without extension) and any
  design variables. `NULL` keeps only the id.

- fixed:

  One-sided formula for the fixed effects of every parameter, e.g.
  `~ group` (`~ 1` for one curve for everyone).

- random:

  Parameters with random effects (default: all seven).

- cluster:

  Design column that identifies the units that share random effects: the
  recording (`id`, default) or the participant when each participant has
  several recordings.

- bin:

  Width of the averaging bins in seconds (`0` uses every beat).

- id:

  Name of the id column in `design` (and in `x` when it is a long data
  frame).

- pattern, recursive, read_args, clean, clean_args, workers, progress:

  As in
  [`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md).

- control:

  List passed to
  [`nlme::nlmeControl()`](https://rdrr.io/pkg/nlme/man/nlmeControl.html).

- conf_level:

  Confidence level.

- ...:

  Further arguments passed to the model function.

- object, x:

  A `mixed_curve` object.

- newdata:

  Data frame with `time` (minutes) and the design variables. `NULL`
  returns the fitted values.

- level:

  `0` for the population (group) curve, `1` for each cluster's own
  curve.

- y:

  Ignored.

- points:

  Draw the binned data of each recording.

## Value

An object of class `mixed_curve`: a list with `model` (the
[`nlme::nlme()`](https://rdrr.io/pkg/nlme/man/nlme.html) fit), `data`
(the binned data, time in minutes), `design`, `fixed`, `random` (the
random effects used), `cluster`, `n_clusters` and `starts` (the
per-recording fit). It has methods for
[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md),
[`coef()`](https://rdrr.io/r/stats/coef.html),
[`predict()`](https://rdrr.io/r/stats/predict.html),
[`logLik()`](https://rdrr.io/r/stats/logLik.html),
[`print()`](https://rdrr.io/r/base/print.html) and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html).

## Details

Beats are averaged in bins of `bin` seconds, which keeps the fit fast
and reduces the serial correlation of beat-to-beat data. Starting values
come from per-recording fits
([`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)).
If the full random-effects structure does not converge, simpler ones are
tried in turn (random effects on `alpha`, `beta`, `c` and `tau`, then on
`alpha` and `beta`), and the one used is reported.

Confidence intervals and p-values of the fixed effects use a t
distribution with the number of clusters minus the number of fixed
effects per parameter as degrees of freedom, a conservative choice for
terms that vary between participants.

## References

Lindstrom, M. J., & Bates, D. M. (1990). Nonlinear mixed effects models
for repeated measures data. *Biometrics*, 46(3), 673–687.
[doi:10.2307/2532087](https://doi.org/10.2307/2532087)

Castillo-Aguilar, M., et al. (2025). Enhancing cardiovascular
monitoring: a non-linear model for characterizing RR interval
fluctuations in exercise and recovery. *Scientific Reports*, 15, 8628.
[doi:10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)

## See also

[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
and
[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
for the two-stage analysis.

## Examples

``` r
# \donttest{
# Post-training recordings of the example study
post <- subset(sim_cohort, session == "post")
mm <- fit_mixed_curve(post, unique(post[c("id", "group")]), ~ group,
                      progress = FALSE)
mm
#> <mixed_curve> dual-logistic mixed model, 10 recordings, fixed ~group
#>   random effects on: alpha, beta, c, lambda, phi, tau, delta
#>   1800 bins of 5 s, residual SD 15.0 ms
#>  term                 estimate 95% CI          p     
#>  alpha.(Intercept)    862      [828, 897]      <0.001
#>  alpha.groupTraining  10.4     [-38.3, 59.1]   0.635 
#>  beta.(Intercept)     -405     [-445, -364]    <0.001
#>  beta.groupTraining   32.1     [-22.9, 87.0]   0.215 
#>  c.(Intercept)        0.792    [0.770, 0.814]  <0.001
#>  c.groupTraining      0.125    [0.0951, 0.154] <0.001
#>  lambda.(Intercept)   -2.64    [-3.10, -2.18]  <0.001
#>  lambda.groupTraining -0.855   [-1.52, -0.194] 0.017 
#>  phi.(Intercept)      -1.43    [-1.64, -1.22]  <0.001
#>  phi.groupTraining    -1.14    [-1.45, -0.820] <0.001
#>  tau.(Intercept)      5.01     [4.75, 5.26]    <0.001
#>  tau.groupTraining    -0.240   [-0.599, 0.118] 0.161 
#>  delta.(Intercept)    2.79     [2.55, 3.03]    <0.001
#>  delta.groupTraining  0.136    [-0.183, 0.455] 0.355 
plot(mm)

# }
```
