# Compare model parameters between groups or sessions

The second stage of a two-stage analysis. Each parameter of
[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
(or each numeric column you name) is regressed on the design with a
linear model, or with a linear mixed model when recordings are repeated
within participants (pre and post, several sessions). P-values are
adjusted across parameters for each term (Holm by default), because the
parameters are tested together.

## Usage

``` r
compare_groups(
  x,
  formula = ~group,
  random = NULL,
  parameters = NULL,
  conf_level = 0.95,
  p_adjust = "holm"
)

# S3 method for class 'group_comparison'
plot(x, y, ..., intercept = FALSE)
```

## Arguments

- x:

  A
  [cohort_fit](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
  object, or a data frame with one row per recording.

- formula:

  One-sided formula with the design, e.g. `~ group`, `~ group * session`
  or `~ group + age`.

- random:

  `NULL` for independent recordings (linear model), or a random effects
  formula for repeated measures, e.g. `~ 1 | participant` (fitted with
  [`nlme::lme()`](https://rdrr.io/pkg/nlme/man/lme.html) by REML).

- parameters:

  Parameters to compare (default: all of them).

- conf_level:

  Confidence level of the intervals.

- p_adjust:

  Adjustment method passed to
  [`stats::p.adjust()`](https://rdrr.io/r/stats/p.adjust.html) (`"none"`
  to skip).

- y:

  Ignored.

- ...:

  Ignored.

- intercept:

  Also draw the intercepts.

## Value

A data frame of class `group_comparison` with one row per parameter and
term: `parameter`, `term`, `estimate`, `std_error`, `conf_low`,
`conf_high`, `df`, `statistic`, `p_value`, `p_adjusted` and `n`. The
fitted models are in `attr(, "models")`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
estimates with their intervals.

## References

Holm, S. (1979). A simple sequentially rejective multiple test
procedure. *Scandinavian Journal of Statistics*, 6(2), 65–70.
<https://www.jstor.org/stable/4615733>

Pinheiro, J. C., & Bates, D. M. (2000). *Mixed-effects models in S and
S-PLUS*. Springer. [doi:10.1007/b98882](https://doi.org/10.1007/b98882)

## See also

[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md),
[`plot_parameters()`](https://matcasti.github.io/CardioCurveR/reference/plot_parameters.md),
[`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md).

## Examples

``` r
set.seed(1)
d <- data.frame(group = rep(c("Control", "Training"), each = 8),
                phi = c(rnorm(8, -1.5, 0.4), rnorm(8, -3, 0.4)),
                tau = rnorm(16, 6, 0.4))
cmp <- compare_groups(d, ~ group, parameters = c("phi", "tau"))
cmp
#> <group_comparison> linear model: value ~group
#>  parameter term          estimate 95% CI          p      p (holm)
#>  phi       groupTraining -1.53    [-1.97, -1.10]  <0.001 <0.001  
#>  tau       groupTraining -0.0998  [-0.490, 0.291] 0.592  0.592   
plot(cmp)
#> `height` was translated to `width`.


# Repeated measures: two sessions per participant
d2 <- data.frame(participant = rep(1:8, 2), session = rep(c("pre", "post"), each = 8),
                 phi = c(rnorm(8, -1.5, 0.4), rnorm(8, -2.2, 0.4)))
compare_groups(d2, ~ session, random = ~ 1 | participant, parameters = "phi")
#> <group_comparison> linear mixed model: value ~session, random ~1 | participant
#>  parameter term       estimate 95% CI         p     p (holm)
#>  phi       sessionpre 0.669    [0.344, 0.993] 0.002 0.002   
```
