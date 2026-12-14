# Score an artifact detection against the truth

Compares the beats flagged by a detector with the beats marked in
`true_artifact` (by
[`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md),
[`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md)
or
[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)).
A flag within `tolerance` beats of a true artifact counts as a hit,
because an ectopic beat changes two intervals and a detector may flag
either.

## Usage

``` r
artifact_agreement(x, detected = NULL, tolerance = 1)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object with a logical `true_artifact` column, as returned by the
  simulators or after
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
  with a correction that keeps every beat.

- detected:

  Logical vector of flagged beats. By default the `artifact` column of a
  cleaned recording, or
  [`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md)
  when there is none.

- tolerance:

  Beats of slack between a flag and a true artifact (default 1).

## Value

A one-row data frame with the number of beats, of true and flagged
artifacts, hits, false alarms and misses, and the sensitivity, positive
predictive value and F1 score.

## See also

[`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md),
[`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md),
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md).

## Examples

``` r
noisy <- add_artifacts(simulate_protocol("rest", seed = 1), rate = 0.03, seed = 2)
artifact_agreement(noisy)
#>   n_beats true_artifacts flagged hits false_alarms misses sensitivity ppv f1
#> 1     640             32      32   32            0      0           1   1  1

# Compare detection rules
rbind(
  range = artifact_agreement(noisy, detect_artifacts(noisy, methods = "range")),
  all = artifact_agreement(clean_rri(noisy))
)
#>       n_beats true_artifacts flagged hits false_alarms misses sensitivity ppv
#> range     640             32       0    0            0     32           0  NA
#> all       640             32      32   32            0      0           1   1
#>       f1
#> range NA
#> all    1
```
