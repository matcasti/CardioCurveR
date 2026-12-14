# Clean an RR series in one step

Detects and corrects artifacts with sensible defaults, then reports what
was changed. Equivalent to
`correct_artifacts(x, detect_artifacts(x, ...))`. The cleaning settings
and counts are stored in the attribute `"cleaning"`, so the
preprocessing of every recording can be reported.

## Usage

``` r
clean_rri(
  x,
  detect = c("range", "percent", "mad"),
  correct = c("spline", "linear", "median", "remove"),
  max_artifacts = 0.05,
  ...
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals.

- detect:

  Detection rules passed to `methods` in
  [`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md).

- correct:

  Correction method passed to `method` in
  [`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md).

- max_artifacts:

  Proportion of flagged beats above which a warning is issued, because
  heavy correction changes HRV indices (default 0.05).

- ...:

  Further arguments for
  [`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md)
  (e.g. `range`, `percent`).

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object with an `artifact` column.

## See also

[`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md),
[`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md),
[`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md),
and
[`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md)
to practise on known errors.

## Examples

``` r
clean <- clean_rri(sim_RRi$RRi_simulated)
attr(clean, "cleaning")
#> $detect
#> [1] "range"   "percent" "mad"    
#> 
#> $correct
#> [1] "spline"
#> 
#> $n_beats
#> [1] 1760
#> 
#> $n_flagged
#> [1] 54
#> 
#> $share_flagged
#> [1] 0.03068182
#> 
#> $by_method
#>   range percent     mad 
#>       4      53      53 
#> 
plot(clean)


# Detect with the MAD rule only and drop the flagged beats instead of
# interpolating them
clean_rri(sim_RRi$RRi_simulated, detect = "mad", correct = "remove")
#> <rri> 1707 beats over 1198.48 s
#>   RR  : mean 675.4 ms (SD 126.2), range 398-994 ms
#>   HR  : mean 92.7 bpm
#>   Artifacts flagged: 0 (0.0%)
#>    time   RRi RRi_raw artifact
#>  0.8483 848.3   848.3    FALSE
#>  1.7174 869.1   869.1    FALSE
#>  2.5525 835.1   835.1    FALSE
#>  3.3380 785.5   785.5    FALSE
#>  4.0960 758.0   758.0    FALSE
#>  4.8536 757.6   757.6    FALSE
#>   ... 1701 more rows

# Thresholds go to detect_artifacts(): accept 30% beat-to-beat changes
clean_rri(sim_RRi$RRi_simulated, percent = 0.3)
#> <rri> 1760 beats over 1198.48 s
#>   RR  : mean 675.0 ms (SD 126.5), range 398-931 ms
#>   HR  : mean 92.8 bpm
#>   Artifacts flagged: 54 (3.1%)
#>    time   RRi RRi_raw artifact
#>  0.8483 848.3   848.3    FALSE
#>  1.7174 869.1   869.1    FALSE
#>  2.5525 835.1   835.1    FALSE
#>  3.3380 785.5   785.5    FALSE
#>  4.0960 758.0   758.0    FALSE
#>  4.8536 757.6   757.6    FALSE
#>   ... 1754 more rows

# A noisy recording passes with a higher limit on artifacts (no warning)
rr <- simulate_rri(artifacts = 0.08, seed = 1)
quality_rri(clean_rri(rr, max_artifacts = 0.1))
#> Warning: 10.7% of beats were flagged as artifacts (above 10.0%); HRV indices from this recording may be unreliable.
#> <rri_quality> check the failed items
#>   ok   duration       1199 s (at least 300 s)
#>   FAIL artifacts      10.7% (at most 5.0%)
#>   ok   longest gap    1.69 s (at most 3.0 s)
#>        beats          1679 (0 missing), mean HR 90.4 bpm
```
