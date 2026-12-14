# Plot an RR series

Tachogram of an
[rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object. Beats corrected by
[`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md)
or
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
are marked: the original value as a cross and the corrected value as a
dot.

## Usage

``` r
# S3 method for class 'rri'
plot(x, y = c("rr", "hr"), ...)
```

## Arguments

- x:

  An `rri` object.

- y:

  Plot RR intervals (`"rr"`, ms) or heart rate (`"hr"`, bpm).

- ...:

  Unused.

## Value

A `ggplot` object, drawn when printed, so it can be modified (see
[`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md)).

## Examples

``` r
rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"), max_artifacts = 1)
plot(rr)

plot(rr, y = "hr")
```
