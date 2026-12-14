# Detect artifacts and ectopic beats in an RR series

Flags beats that are physiologically implausible or inconsistent with
their neighbours. Several established rules are available and can be
combined; a beat is flagged when any selected rule flags it.

## Usage

``` r
detect_artifacts(
  x,
  methods = c("range", "percent", "mad"),
  range = c(300, 2000),
  percent = 0.2,
  quotient = 0.2,
  mad_k = 5,
  window = 31L,
  loess_span = 0.25
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame with RR intervals, or a numeric vector of RR
  intervals (ms).

- methods:

  One or more of:

  `"range"`

  :   Absolute limits: intervals outside `range` (ms).

  `"percent"`

  :   Relative change from the last accepted beat larger than `percent`
      (Malik et al., 1996; 20% by default). Comparing with the last
      accepted beat, not simply the previous one, keeps the normal beat
      that follows an ectopic one. The reference starts at the median of
      the first five beats and moves to a new level held for five beats.

  `"quotient"`

  :   Quotient filter (Piskorski & Guzik, 2005): the ratio of an
      interval to both neighbours (to the one neighbour at the edges)
      falls outside `1 +/- quotient`.

  `"mad"`

  :   Hampel filter: deviation from a running median larger than `mad_k`
      running median absolute deviations (window `window` beats).

  `"loess"`

  :   Residual from a local regression larger than `mad_k` times the MAD
      of the residuals (the rule of
      [`clean_outlier()`](https://matcasti.github.io/CardioCurveR/reference/clean_outlier.md)).

- range:

  Length-2 numeric vector with the plausible RR range in ms.

- percent:

  Maximum relative change between consecutive beats.

- quotient:

  Maximum deviation of the neighbour ratio from 1.

- mad_k:

  Threshold, in robust standard deviations, for `"mad"` and `"loess"`.

- window:

  Odd window length (beats) of the running median for `"mad"`.

- loess_span:

  Span of the local regression for `"loess"`.

## Value

A logical vector, `TRUE` for flagged beats, the same length as the
input. Missing intervals are always flagged. The attribute `"by_method"`
holds a logical matrix with one column per rule.

## References

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
[doi:10.1161/01.CIR.93.5.1043](https://doi.org/10.1161/01.CIR.93.5.1043)

Piskorski, J., & Guzik, P. (2005). Filtering Poincare plots.
*Computational Methods in Science and Technology*, 11(1), 39-48.
[doi:10.12921/cmst.2005.11.01.39-48](https://doi.org/10.12921/cmst.2005.11.01.39-48)

Hampel, F. R. (1974). The influence curve and its role in robust
estimation. *Journal of the American Statistical Association*, 69(346),
383-393.
[doi:10.1080/01621459.1974.10482962](https://doi.org/10.1080/01621459.1974.10482962)

## See also

[`correct_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/correct_artifacts.md),
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md).

## Examples

``` r
flags <- detect_artifacts(sim_RRi$RRi_simulated)
sum(flags)
#> [1] 54
head(attr(flags, "by_method"))
#>      range percent   mad
#> [1,] FALSE   FALSE FALSE
#> [2,] FALSE   FALSE FALSE
#> [3,] FALSE   FALSE FALSE
#> [4,] FALSE   FALSE FALSE
#> [5,] FALSE   FALSE FALSE
#> [6,] FALSE   FALSE FALSE

# Which rule caught what
colSums(attr(flags, "by_method"))
#>   range percent     mad 
#>       4      53      53 

# Stricter rules for a recording at rest
strict <- detect_artifacts(sim_RRi$RRi_simulated, methods = c("range", "percent"),
                           range = c(400, 1600), percent = 0.15)
sum(strict)
#> [1] 54

# The flagged beats themselves
rr <- as_rri(sim_RRi$RRi_simulated)
head(rr[flags, ])
#> <rri> 6 beats over 127.47 s
#>   RR  : mean 1075.3 ms (SD 498.9), range 476-1636 ms
#>   HR  : mean 71.6 bpm
#>      time    RRi
#>   38.0681  480.5
#>   39.2540 1185.9
#>   95.9700 1521.5
#>  136.0848  476.1
#>  137.2369 1152.1
#>  165.5339 1635.9
```
