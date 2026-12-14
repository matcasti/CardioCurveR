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

```
