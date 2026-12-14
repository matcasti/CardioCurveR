# Plot an RR series

Tachogram of an
[rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object. Beats corrected by
[`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md)
or
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
are marked: the original value as a cross and the corrected value as a
dot. When the recording has a `phase` column (from
[`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md))
or a `segment` column (from
[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)),
the phases are shaded and named.

## Usage

``` r
# S3 method for class 'rri'
plot(x, y = c("rr", "hr"), phases = TRUE, ...)
```

## Arguments

- x:

  An `rri` object.

- y:

  Plot RR intervals (`"rr"`, ms) or heart rate (`"hr"`, bpm).

- phases:

  Shade and name the phases or segments when the recording has them
  (default `TRUE`).

- ...:

  Not used; a misspelled argument gives a warning.

## Value

A `ggplot` object, drawn when printed, so it can be modified (see
[`theme_cardio()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md)).

## Examples

``` r
rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"), max_artifacts = 1)
plot(rr)

plot(rr, y = "hr")


# Phases of a simulated protocol, or segments cut by segment_rri()
plot(simulate_protocol("orthostatic", seed = 1))

plot(segment_rri(rr, breaks = c(-Inf, 5, 10, Inf),
                 labels = c("rest", "exercise", "recovery")))
```
