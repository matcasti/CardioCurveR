# Fit one model to every recording of a study

Fits the same model to each recording and gathers the parameters in one
table, with one row per recording next to its design variables (group,
participant, session, age, ...). This is the first stage of a two-stage
analysis: the table goes to
[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
for the group comparison, and the fits to
[`plot_cohort()`](https://matcasti.github.io/CardioCurveR/reference/cohort_summary.md)
for the group curves. A recording that fails is kept with its error
message and does not stop the others.

## Usage

``` r
fit_cohort(
  x,
  design = NULL,
  model = "dual-logistic",
  ...,
  id = "id",
  pattern = "\\.(txt|csv|tsv|dat|rr|hrm|xlsx?|gz|fit|edf|bdf)$",
  recursive = FALSE,
  read_args = list(),
  clean = TRUE,
  clean_args = list(),
  workers = 1L,
  progress = interactive()
)

# S3 method for class 'cohort_fit'
plot(x, y, group = NULL, ...)
```

## Arguments

- x:

  A directory (or several), a character vector of file paths, a named
  list of recordings
  ([rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  objects, data frames or numeric vectors), or a long data frame with
  one row per beat and an `id` column.

- design:

  A data frame with one row per recording: an `id` column whose values
  match the recording names (file names without extension) and any
  design variables. `NULL` keeps only the id.

- model:

  `"dual-logistic"`
  ([`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
  default), `"band"`
  ([`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)),
  `"hrr"`
  ([`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md)),
  or a function that takes an `rri` object and returns a fit that
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
  understands.

- ...:

  Further arguments passed to the model function.

- id:

  Name of the id column in `design` (and in `x` when it is a long data
  frame).

- pattern, recursive, read_args, clean, clean_args, workers, progress:

  As in
  [`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md).

- y:

  Ignored.

- group:

  Name of a design column that defines the groups.

## Value

An object of class `cohort_fit`: a list with `parameters` (one row per
fitted recording: id, design variables and parameters), `status` (one
row per recording: id, source, `"ok"` or `"error"`, message, beats and
share of corrected beats), `fits` (the fitted models, named by id),
`model`, `design_vars` and `id`.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) returns
`parameters`, and
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the group
curves of the fits.

## See also

[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
to test the parameters,
[`plot_parameters()`](https://matcasti.github.io/CardioCurveR/reference/plot_parameters.md)
to see them,
[`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
for a one-stage mixed model.

## Examples

``` r
set.seed(1)
grp <- rep(c("Control", "Training"), each = 4)
recs <- lapply(grp, function(g) simulate_rri(duration = 15, artifacts = 0,
  params = c(alpha = rnorm(1, 820, 30), beta = rnorm(1, -330, 25), c = 0.85,
             lambda = -3, phi = if (g == "Training") -3 else -1.5, tau = 6, delta = 3)))
names(recs) <- paste0("P", 1:8)
design <- data.frame(id = names(recs), group = grp)

cf <- fit_cohort(recs, design, progress = FALSE)
cf
#> <cohort_fit> dual-logistic model on 8 recordings (8 fitted)
#>   design:    group
#>   mean (SD): alpha 825 (30.0), beta -321 (21.7), c 0.848 (0.00696), lambda -2.98 (0.0673), phi -2.24 (0.820), tau 6.00 (0.00859), delta 3.01 (0.0201)
head(as.data.frame(cf))
#>   id    group    alpha      beta         c    lambda       phi      tau
#> 1 P1  Control 800.5121 -325.2919 0.8541533 -2.986237 -1.521839 5.993336
#> 2 P2  Control 842.8903 -343.3737 0.8512724 -2.862804 -1.450981 5.988360
#> 3 P3  Control 810.0310 -308.0791 0.8511175 -2.994060 -1.479078 6.006337
#> 4 P4  Control 823.0354 -282.6384 0.8577470 -2.941741 -1.467492 6.001741
#> 5 P5 Training 832.7554 -314.3160 0.8380616 -3.050508 -3.162070 5.999804
#> 6 P6 Training 824.7109 -340.8983 0.8420709 -3.020794 -2.910693 5.990169
#>      delta
#> 1 2.987252
#> 2 2.994636
#> 3 2.987377
#> 4 3.018397
#> 5 3.021793
#> 6 3.001261
plot_parameters(cf, group = "group", parameters = c("lambda", "phi"))
```
