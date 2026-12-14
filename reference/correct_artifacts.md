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

# Flags from your own rule: anything under 400 ms
flags <- rr$RRi < 400
sum(flags)
#> [1] 6
correct_artifacts(rr, flags = flags, method = "linear")
#> <rri> 1760 beats over 1198.48 s
#>   RR  : mean 682.3 ms (SD 148.6), range 402-1777 ms
#>   HR  : mean 92.4 bpm
#>   Artifacts flagged: 6 (0.3%)
#>    time   RRi RRi_raw artifact
#>  0.8483 848.3   848.3    FALSE
#>  1.7174 869.1   869.1    FALSE
#>  2.5525 835.1   835.1    FALSE
#>  3.3380 785.5   785.5    FALSE
#>  4.0960 758.0   758.0    FALSE
#>  4.8536 757.6   757.6    FALSE
#>   ... 1754 more rows

# Compare the methods on the same flags
f <- detect_artifacts(rr)
sapply(c("spline", "linear", "median"), function(m)
  mean(correct_artifacts(rr, flags = f, method = m)$RRi))
#>   spline   linear   median 
#> 675.0357 675.0847 675.1641 
```
