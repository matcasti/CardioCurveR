# Agreement between detected and reference R peaks

Matches detected peaks to reference annotations (for example the beats
annotated by a cardiologist or another program) within a tolerance and
reports the usual detector metrics: sensitivity, positive predictive
value, F1 and the timing error of the matched peaks.

## Usage

``` r
rpeak_agreement(detected, reference, tolerance = 0.05)
```

## Arguments

- detected:

  Detected peak times in seconds, or an `rpeaks` object.

- reference:

  Reference peak times in seconds, or an `rpeaks` object.

- tolerance:

  Largest distance, in seconds, for a match (default 0.05 s, as in the
  usual evaluations of QRS detectors).

## Value

A one-row data frame with `n_reference`, `n_detected`, `tp`, `fp`, `fn`,
`sensitivity`, `ppv`, `f1` and `mean_abs_error_ms`.

## Examples

``` r
e <- simulate_ecg(seed = 2, noise = 0.05)
rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"))
#>   n_reference n_detected tp fp fn sensitivity ppv f1 mean_abs_error_ms
#> 1          71         71 71  0  0           1   1  1          1.085662
```
