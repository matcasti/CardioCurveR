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

## Examples

``` r
clean <- clean_rri(sim_RRi$RRi_simulated)
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
attr(clean, "cleaning")
#> $detect
#> [1] "range"   "percent" "mad"    
#> 
#> $correct
#> [1] "spline"
#> 
#> $n_beats
#> [1] 2001
#> 
#> $n_flagged
#> [1] 263
#> 
#> $share_flagged
#> [1] 0.1314343
#> 
#> $by_method
#>   range percent     mad 
#>      50     262      95 
#> 
plot(clean)


# Detect with the MAD rule only and drop the flagged beats instead of
# interpolating them
clean_rri(sim_RRi$RRi_simulated, detect = "mad", correct = "remove")
#> <rri> 1906 beats over 1372.16 s
#>   RR  : mean 687.2 ms (SD 120.0), range 307-1312 ms
#>   HR  : mean 90.8 bpm
#>   Artifacts flagged: 0 (0.0%)
#>   time  RRi RRi_raw artifact
#>  1.312 1312    1312    FALSE
#>  2.100  788     788    FALSE
#>  2.978  878     878    FALSE
#>  3.782  804     804    FALSE
#>  4.588  806     806    FALSE
#>  5.474  886     886    FALSE
#>   ... 1900 more rows

# Thresholds go to detect_artifacts(): accept 30% beat-to-beat changes
clean_rri(sim_RRi$RRi_simulated, percent = 0.3)
#> Warning: 6.6% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
#> <rri> 2001 beats over 1372.16 s
#>   RR  : mean 684.4 ms (SD 119.1), range 307-920 ms
#>   HR  : mean 91.2 bpm
#>   Artifacts flagged: 132 (6.6%)
#>   time RRi RRi_raw artifact
#>  1.312 698    1312     TRUE
#>  2.100 788     788    FALSE
#>  2.978 878     878    FALSE
#>  3.782 804     804    FALSE
#>  4.588 806     806    FALSE
#>  5.474 886     886    FALSE
#>   ... 1995 more rows

# A noisy recording passes with a higher limit on artifacts (no warning)
rr <- simulate_rri(artifacts = 0.08, seed = 1)
quality_rri(clean_rri(rr, max_artifacts = 0.1))
#> Warning: 11.2% of beats were flagged as artifacts (above 10.0%); HRV indices from this recording may be unreliable.
#> <rri_quality> check the failed items
#>   ok   duration       1199 s (at least 300 s)
#>   FAIL artifacts      11.2% (at most 5.0%)
#>   ok   longest gap    1.71 s (at most 3.0 s)
#>        beats          1673 (0 missing), mean HR 90.3 bpm
```
