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

## See also

[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md),
and
[`artifact_agreement()`](https://matcasti.github.io/CardioCurveR/reference/artifact_agreement.md)
for artifact detection.

## Examples

``` r
e <- simulate_ecg(seed = 2, noise = 0.05)
rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"))
#>   n_reference n_detected tp fp fn sensitivity ppv f1 mean_abs_error_ms
#> 1          70         70 70  0  0           1   1  1           1.13026

# A stricter tolerance (20 ms)
rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"), tolerance = 0.02)
#>   n_reference n_detected tp fp fn sensitivity ppv f1 mean_abs_error_ms
#> 1          70         70 70  0  0           1   1  1           1.13026

# Plain vectors of peak times in seconds work too
rpeak_agreement(c(0.5, 1.3, 2.1, 3.5), c(0.5, 1.3, 2.1, 2.9, 3.5))
#>   n_reference n_detected tp fp fn sensitivity ppv        f1 mean_abs_error_ms
#> 1           5          4  4  0  1         0.8   1 0.8888889                 0

# How the detector copes with more noise
sapply(c(0.05, 0.2, 0.4), function(n) {
  e <- simulate_ecg(noise = n, seed = 1)
  rpeak_agreement(detect_rpeaks(e), attr(e, "r_peaks"))$f1
})
#> [1] 1.0000000 1.0000000 0.9230769
```
