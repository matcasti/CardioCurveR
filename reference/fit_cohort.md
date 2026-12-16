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

# S3 method for class 'cohort_fit'
tidy_fit(x, conf_level = 0.95, ...)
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

- conf_level:

  Not used; kept for the shape of
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md).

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
# Four post-training recordings of the example study (one row per beat)
post <- subset(sim_cohort, session == "post" &
                 participant %in% c("P01", "P02", "P06", "P07"))
design <- unique(post[c("id", "participant", "group", "age")])

cf <- fit_cohort(post, design, progress = FALSE)
cf
#> <cohort_fit> dual-logistic model on 4 recordings (4 fitted)
#>   design:    participant, group, age
#>   mean (SD): alpha 856 (28.9), beta -387 (31.4), c 0.847 (0.0856), lambda -3.50 (0.392), phi -2.06 (0.549), tau 4.90 (0.403), delta 3.02 (0.218)
head(as.data.frame(cf))
#>         id participant    group age    alpha      beta         c    lambda
#> 1 P01_post         P01  Control  23 854.1344 -430.4162 0.7855049 -3.246122
#> 2 P02_post         P02  Control  26 849.9557 -371.4525 0.7609096 -3.262898
#> 3 P06_post         P06 Training  25 894.0699 -358.1252 0.9136065 -3.404407
#> 4 P07_post         P07 Training  32 824.0816 -388.9622 0.9265815 -4.075176
#>         phi      tau    delta
#> 1 -1.422381 4.738185 2.741013
#> 2 -1.844815 5.502530 3.211482
#> 3 -2.271572 4.637082 2.966355
#> 4 -2.697231 4.727504 3.179361
plot_parameters(cf, group = "group", parameters = c("c", "phi"))


# \donttest{
# A named list of recordings works too
recs <- list(a = simulate_rri(duration = 15, seed = 1),
             b = simulate_rri(duration = 15, seed = 2))
as.data.frame(fit_cohort(recs, progress = FALSE))
#>   id    alpha      beta         c    lambda       phi      tau    delta
#> 1  a 782.4615 -377.3928 0.8935640 -2.726723 -1.962367 5.943973 2.930333
#> 2  b 801.4680 -373.4408 0.7985915 -2.964821 -2.405979 5.985068 2.881692

# The whole study: 10 participants before and after training
design <- unique(sim_cohort[c("id", "participant", "group", "session", "age")])
study <- fit_cohort(sim_cohort, design, progress = FALSE)
compare_groups(study, ~ group * session, random = ~ 1 | participant,
               parameters = c("alpha", "c", "phi"))
#> <group_comparison> linear mixed model: value ~group * session, random ~1 | participant
#>  parameter term                      estimate 95% CI           p      p (holm)
#>  alpha     groupTraining             -7.73    [-69.4, 54.0]    0.780  0.780   
#>  alpha     sessionpost               11.5     [-5.85, 28.9]    0.165  0.438   
#>  alpha     groupTraining:sessionpost 18.3     [-6.30, 42.9]    0.125  0.249   
#>  c         groupTraining             0.0397   [-0.0547, 0.134] 0.360  0.721   
#>  c         sessionpost               0.00653  [-0.0871, 0.100] 0.876  0.876   
#>  c         groupTraining:sessionpost 0.0790   [-0.0534, 0.211] 0.206  0.249   
#>  phi       groupTraining             0.508    [0.0305, 0.986]  0.040  0.119   
#>  phi       sessionpost               0.306    [-0.132, 0.745]  0.146  0.438   
#>  phi       groupTraining:sessionpost -1.66    [-2.28, -1.04]   <0.001 <0.001  
# }
```
