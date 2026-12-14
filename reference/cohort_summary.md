# Average curves across recordings and groups

Puts many recordings (or fitted curves) on a common time grid and
averages them, per group if you give one, with a confidence interval for
the mean. `plot_cohort()` draws the result; `cohort_summary()` returns
it as a table, for your own plots or statistics.

## Usage

``` r
cohort_summary(
  x,
  group = NULL,
  id = "id",
  y = c("rr", "hr"),
  step = NULL,
  conf_level = 0.95
)

plot_cohort(x, group = NULL, ..., individual = TRUE)
```

## Arguments

- x:

  One of:

  - a list of recordings
    ([rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
    objects, data frames or numeric vectors of RR intervals) and/or
    fitted models with a
    [`predict()`](https://rdrr.io/r/stats/predict.html) method (such as
    [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
    and
    [`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)
    fits); names are used as ids;

  - a data frame in long format with columns `time`, `RRi` and the
    column named by `id`.

- group:

  Groups: for a list, a vector with one value per element; for a data
  frame, the name of a column. `NULL` (default) pools everything.

- id:

  For a data frame, the name of the column that identifies each
  recording (default `"id"`).

- y:

  Summarise RR intervals (`"rr"`, ms) or heart rate (`"hr"`, bpm).

- step:

  Width of the time grid, in the time unit of the data. `NULL` (default)
  uses 1/150 of the common time range.

- conf_level:

  Confidence level of the interval for the mean (default 0.95).

- ...:

  Arguments passed from `plot_cohort()` to `cohort_summary()`.

- individual:

  Draw each recording as a thin line (default `TRUE`).

## Value

`cohort_summary()` returns a list with `curves` (one row per recording
and grid time: `id`, `group`, `time`, `value`) and `summary` (one row
per group and grid time: `n`, `mean`, `sd`, `lower`, `upper`).
`plot_cohort()` returns a `ggplot` object.

## Details

Each recording is reduced to the mean of its beats in each grid step,
which also smooths beat-to-beat variability; a fitted model contributes
its fitted curve at each grid time. Grid steps with fewer than two
recordings get no interval.

## See also

[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
to read a folder of recordings,
[`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md).

## Examples

``` r
# eight simulated participants; the trained group recovers faster
set.seed(1)
grp <- rep(c("Control", "Training"), each = 4)
recs <- lapply(grp, function(g) {
  p <- c(alpha = rnorm(1, 820, 30), beta = rnorm(1, -330, 25), c = 0.85,
         lambda = -3, phi = if (g == "Training") -3 else -1.2, tau = 6, delta = 3)
  simulate_rri(duration = 15, params = p, artifacts = 0)
})
names(recs) <- paste0("S", 1:8)

plot_cohort(recs, group = grp)

plot_cohort(recs, group = grp, y = "hr", individual = FALSE)


s <- cohort_summary(recs, group = grp)
head(s$summary)
#>     group       time n     mean        sd    lower    upper
#> 1 Control 0.00000000 4 820.1902 15.725720 795.1670 845.2133
#> 2 Control 0.09998232 4 822.6923 25.984816 781.3447 864.0400
#> 3 Control 0.19996465 4 807.3428  8.176065 794.3329 820.3528
#> 4 Control 0.29994697 4 815.2486 23.535874 777.7977 852.6994
#> 5 Control 0.39992929 4 824.0513  4.553776 816.8053 831.2974
#> 6 Control 0.49991162 4 814.0137 24.138744 775.6036 852.4238
```
