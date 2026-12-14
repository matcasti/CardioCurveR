# Check the quality of a recording

Summarises what decides whether a recording can be analysed: its length,
missing beats, the share of artifacts and the longest gap between beats,
and checks each against limits you set. Use it before HRV analysis, and
with
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
to screen a whole study (`rri_batch(dir, fun = quality_rri)`).

## Usage

``` r
quality_rri(x, min_duration = 300, max_artifacts = 0.05, max_gap = 3)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame with RR intervals or a numeric vector of RR
  intervals in ms.

- min_duration:

  Shortest acceptable recording, in seconds (default 300, the 5 minutes
  of short-term HRV in the Task Force standard).

- max_artifacts:

  Largest acceptable share of artifacts (default 0.05).

- max_gap:

  Longest acceptable time between two beats, in seconds (default 3).

## Value

A one-row data frame of class `rri_quality` with `duration_s`,
`n_beats`, `n_missing`, `artifact_pct`, `longest_gap_s`, `mean_hr`, the
checks `ok_duration`, `ok_artifacts` and `ok_gap`, and `ok` (all three
passed). Printing it explains any failed check.

## Details

The artifact share is taken from the `artifact` column that
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
and
[`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md)
add, and otherwise from
[`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md)
with its default rules (nothing is corrected).

## References

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
[doi:10.1161/01.CIR.93.5.1043](https://doi.org/10.1161/01.CIR.93.5.1043)

## See also

[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md),
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md),
[`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md).

## Examples

``` r
rr <- simulate_rri(artifacts = 0.03, seed = 1)
quality_rri(rr)
#> <rri_quality> passed all checks
#>   ok   duration       1199 s (at least 300 s)
#>   ok   artifacts      4.4% (at most 5.0%)
#>   ok   longest gap    1.62 s (at most 3.0 s)
#>        beats          1710 (0 missing), mean HR 90.1 bpm
quality_rri(clean_rri(rr))
#> <rri_quality> passed all checks
#>   ok   duration       1199 s (at least 300 s)
#>   ok   artifacts      4.4% (at most 5.0%)
#>   ok   longest gap    1.62 s (at most 3.0 s)
#>        beats          1710 (0 missing), mean HR 90.2 bpm

# a stricter limit on artifacts
quality_rri(rr, max_artifacts = 0.01)
#> <rri_quality> check the failed items
#>   ok   duration       1199 s (at least 300 s)
#>   FAIL artifacts      4.4% (at most 1.0%)
#>   ok   longest gap    1.62 s (at most 3.0 s)
#>        beats          1710 (0 missing), mean HR 90.1 bpm

# Short-term (5 min) recordings: accept 4 min and gaps up to 2 s
quality_rri(window_rri(rr, to = 5), min_duration = 240, max_gap = 2)
#> <rri_quality> passed all checks
#>   ok   duration       299 s (at least 240 s)
#>   ok   artifacts      4.0% (at most 5.0%)
#>   ok   longest gap    1.62 s (at most 2.0 s)
#>        beats          371 (0 missing), mean HR 75.2 bpm

# Screen many recordings at once
recs <- lapply(1:3, function(s) simulate_rri(artifacts = 0.02 * s, seed = s))
do.call(rbind, lapply(recs, function(r) as.data.frame(quality_rri(r))))
#>   duration_s n_beats n_missing artifact_pct longest_gap_s  mean_hr ok_duration
#> 1   1199.463    1718         0     3.026775      1.747084 90.15610        TRUE
#> 2   1199.213    1702         0     6.051704      1.647903 90.05793        TRUE
#> 3   1199.324    1690         0     8.047337      1.623124 89.94809        TRUE
#>   ok_artifacts ok_gap    ok
#> 1         TRUE   TRUE  TRUE
#> 2        FALSE   TRUE FALSE
#> 3        FALSE   TRUE FALSE
```
