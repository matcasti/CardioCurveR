# Correct flagged beats in an RR series

Replaces (or removes) the beats flagged by
[`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md).
Beat times are kept as recorded, so corrections never shift the time
axis.

## Usage

``` r
correct_artifacts(
  x,
  flags = NULL,
  method = c("spline", "linear", "median", "remove"),
  window = 11L
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals.

- flags:

  Logical vector of the same length as the series, `TRUE` for beats to
  correct. Defaults to `detect_artifacts(x)`.

- method:

  How to correct flagged beats:

  `"spline"`

  :   Monotone cubic interpolation from the neighbouring valid beats
      (the default, as in most HRV software).

  `"linear"`

  :   Linear interpolation.

  `"median"`

  :   Running median of the valid beats (`window` beats).

  `"remove"`

  :   Drop the flagged beats.

- window:

  Window (beats) of the running median for `method = "median"`.

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object with the corrected intervals and a logical column `artifact`
marking the corrected beats and `RRi_raw` with the original values.

## See also

[`detect_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/detect_artifacts.md),
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md).

## Examples

``` r
rr <- as_rri(sim_RRi$RRi_simulated)
fixed <- correct_artifacts(rr, method = "spline")
fixed
#> <rri> 2001 beats over 1372.16 s
#>   RR  : mean 681.7 ms (SD 118.3), range 320-920 ms
#>   HR  : mean 91.5 bpm
#>   Artifacts flagged: 263 (13.1%)
#>   time RRi RRi_raw artifact
#>  1.312 698    1312     TRUE
#>  2.100 788     788    FALSE
#>  2.978 878     878    FALSE
#>  3.782 804     804    FALSE
#>  4.588 806     806    FALSE
#>  5.474 886     886    FALSE
#>   ... 1995 more rows

# Flags from your own rule: anything under 400 ms
flags <- rr$RRi < 400
sum(flags)
#> [1] 93
correct_artifacts(rr, flags = flags, method = "linear")
#> <rri> 2001 beats over 1372.16 s
#>   RR  : mean 700.6 ms (SD 137.8), range 402-1500 ms
#>   HR  : mean 89.1 bpm
#>   Artifacts flagged: 93 (4.6%)
#>   time  RRi RRi_raw artifact
#>  1.312 1312    1312    FALSE
#>  2.100  788     788    FALSE
#>  2.978  878     878    FALSE
#>  3.782  804     804    FALSE
#>  4.588  806     806    FALSE
#>  5.474  886     886    FALSE
#>   ... 1995 more rows

# Compare the methods on the same flags
f <- detect_artifacts(rr)
sapply(c("spline", "linear", "median"), function(m)
  mean(correct_artifacts(rr, flags = f, method = m)$RRi))
#>   spline   linear   median 
#> 681.7331 682.3493 683.7761 
```
