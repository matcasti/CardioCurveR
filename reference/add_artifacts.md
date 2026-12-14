# Add artifacts with a known position to a recording

Plants the three classic errors of beat detection in an RR series, so
that cleaning can be practised and scored against the truth:

- `"ectopic"`:

  A premature beat followed by a compensatory pause: one interval is
  shortened to 60% and the next lengthened by the same amount.

- `"missed"`:

  A beat that was not detected: two intervals merge into one.

- `"extra"`:

  A false detection (a T wave or noise): one interval is split in two.

The beats involved are marked in the logical column `true_artifact`.

## Usage

``` r
add_artifacts(
  x,
  rate = 0.02,
  types = c("ectopic", "missed", "extra"),
  seed = NULL
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame with time and RR columns or a numeric vector of
  RR intervals.

- rate:

  Share of beats to corrupt (default 0.02).

- types:

  Kinds of artifact to plant, used in turn: any of `"ectopic"`,
  `"missed"` and `"extra"`.

- seed:

  Optional random seed.

## Value

`x` as an
[rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object with the artifacts added, the other columns carried along, and
`true_artifact` marking the beats changed (and any marked before). The
positions and kinds are in `attr(x, "planted_artifacts")`.

## See also

[`artifact_agreement()`](https://matcasti.github.io/CardioCurveR/reference/artifact_agreement.md)
to score a cleaning,
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md),
[`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md).

## Examples

``` r
rest <- simulate_protocol("rest", seed = 1)
noisy <- add_artifacts(rest, rate = 0.03, seed = 2)
plot(noisy)

head(attr(noisy, "planted_artifacts"))
#>       time    type
#> 1 2.209042 ectopic
#> 2 3.124035  missed
#> 3 3.540657 ectopic
#> 4 4.196552   extra
#> 5 4.443235   extra
#> 6 4.565195   extra

# Only missed beats
table(attr(add_artifacts(rest, types = "missed", seed = 3), "planted_artifacts")$type)
#> 
#> missed 
#>     12 
```
