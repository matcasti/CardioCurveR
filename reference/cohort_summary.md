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

# S3 method for class 'cohort_summary'
print(x, ...)

# S3 method for class 'cohort_summary'
plot(x, ...)

# S3 method for class 'cohort_summary'
tidy_fit(x, conf_level = 0.95, ...)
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

  Passed on by [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
  to `plot_cohort()`; not used otherwise.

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
# The example study after training: the trained group recovers faster
post <- subset(sim_cohort, session == "post")
plot_cohort(post, group = "group")

plot_cohort(post, group = "group", y = "hr", individual = FALSE)


s <- cohort_summary(post, group = "group")
head(s$summary)
#>     group      time n     mean       sd    lower    upper
#> 1 Control  0.000000 5 866.5200 41.32713 815.2056 917.8344
#> 2 Control  5.994687 5 868.7595 49.10354 807.7894 929.7296
#> 3 Control 11.989373 5 866.0386 38.54269 818.1815 913.8956
#> 4 Control 17.984060 5 882.8586 59.09713 809.4798 956.2374
#> 5 Control 23.978747 5 894.7638 67.83118 810.5403 978.9873
#> 6 Control 29.973433 5 870.1757 49.76386 808.3857 931.9657

# A list of recordings and a vector of groups
recs <- lapply(1:4, function(s) simulate_rri(duration = 15, seed = s))
names(recs) <- paste0("S", 1:4)
plot_cohort(recs, group = c("A", "A", "B", "B"))

```
