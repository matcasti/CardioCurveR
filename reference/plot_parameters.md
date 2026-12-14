# See the parameters of every recording by group

Draws one panel per parameter with one point per recording over a box
plot of each group, so outliers, overlap and the direction of a group
difference can be seen before any test.

## Usage

``` r
plot_parameters(x, group = NULL, parameters = NULL, ncol = NULL)
```

## Arguments

- x:

  A
  [cohort_fit](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
  object, or a data frame with one row per recording.

- group:

  Name of the column that defines the groups (`NULL` for none).

- parameters:

  Parameters to draw (default: all of them).

- ncol:

  Number of panel columns.

## Value

A `ggplot` object.

## See also

[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md),
[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md).

## Examples

``` r
d <- data.frame(group = rep(c("A", "B"), each = 6),
                phi = c(rnorm(6, -1.5, 0.3), rnorm(6, -3, 0.3)),
                tau = rnorm(12, 6, 0.4))
plot_parameters(d, group = "group", parameters = c("phi", "tau"))


# Every numeric column, without groups
plot_parameters(d[, -1])


# Straight from a cohort fit
# \donttest{
recs <- setNames(lapply(1:4, function(s) simulate_rri(seed = s)), paste0("p", 1:4))
cohort <- fit_cohort(recs, design = data.frame(id = names(recs), group = c("A", "A", "B", "B")))
plot_parameters(cohort, group = "group", parameters = c("beta", "phi"))

# }
```
