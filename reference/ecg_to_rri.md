# RR intervals from an ECG

Detects the R peaks of an ECG with
[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
(or takes peaks already detected) and returns the RR intervals as an
[rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object, ready for
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
and the rest of the package.

## Usage

``` r
ecg_to_rri(x, fs = NULL, ..., time_unit = c("s", "min"))
```

## Arguments

- x:

  An ECG (`ecg` object, numeric vector with `fs`, or data frame) or an
  `rpeaks` object.

- fs:

  Sampling rate in Hz (for a numeric vector).

- ...:

  Arguments passed to
  [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md).

- time_unit:

  Unit of the `time` column of the result.

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object, with the R peaks in the attribute `rpeaks`.

## See also

[`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md),
[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md).
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
does the same in one step for EDF files.

## Examples

``` r
rr <- ecg_to_rri(simulate_ecg(seed = 1))
rr
#> <rri> 71 beats over 57.53 s
#>   RR  : mean 821.7 ms (SD 34.8), range 752-904 ms
#>   HR  : mean 73.1 bpm
#>   time RRi
#>  1.316 816
#>  2.092 776
#>  2.884 792
#>  3.732 848
#>  4.568 836
#>  5.352 784
#>   ... 65 more rows

# From an EDF file, ready for HRV
f <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
rr <- ecg_to_rri(read_ecg(f))
hrv_time(rr)[, c("mean_rr", "sdnn", "rmssd")]
#>   mean_rr     sdnn    rmssd
#> 1 898.375 40.15273 42.59941

# Times in minutes, as the curve models expect
head(ecg_to_rri(simulate_ecg(seed = 1), time_unit = "min"))
#> <rri> 6 beats over 0.07 min
#>   RR  : mean 808.7 ms (SD 29.3), range 776-848 ms
#>   HR  : mean 74.3 bpm
#>        time RRi
#>  0.02193333 816
#>  0.03486667 776
#>  0.04806667 792
#>  0.06220000 848
#>  0.07613333 836
#>  0.08920000 784

# Arguments of detect_rpeaks() pass through
ecg_to_rri(simulate_ecg(seed = 1)$ecg, fs = 250, min_rr = 0.3)
#> <rri> 71 beats over 57.53 s
#>   RR  : mean 821.7 ms (SD 34.8), range 752-904 ms
#>   HR  : mean 73.1 bpm
#>   time RRi
#>  1.316 816
#>  2.092 776
#>  2.884 792
#>  3.732 848
#>  4.568 836
#>  5.352 784
#>   ... 65 more rows
```
