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
#> <rri> 70 beats over 58.61 s
#>   RR  : mean 849.4 ms (SD 40.9), range 760-928 ms
#>   HR  : mean 70.8 bpm
#>   time RRi
#>  1.352 852
#>  2.220 868
#>  3.148 928
#>  4.076 928
#>  4.944 868
#>  5.764 820
#>   ... 64 more rows

# From an EDF file, ready for HRV
f <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
rr <- ecg_to_rri(read_ecg(f))
hrv_time(rr)[, c("mean_rr", "sdnn", "rmssd")]
#>   mean_rr     sdnn    rmssd
#> 1 898.375 40.15273 42.59941

# Times in minutes, as the curve models expect
head(ecg_to_rri(simulate_ecg(seed = 1), time_unit = "min"))
#> <rri> 6 beats over 0.07 min
#>   RR  : mean 877.3 ms (SD 43.0), range 820-928 ms
#>   HR  : mean 68.5 bpm
#>        time RRi
#>  0.02253333 852
#>  0.03700000 868
#>  0.05246667 928
#>  0.06793333 928
#>  0.08240000 868
#>  0.09606667 820

# Arguments of detect_rpeaks() pass through
ecg_to_rri(simulate_ecg(seed = 1)$ecg, fs = 250, min_rr = 0.3)
#> <rri> 70 beats over 58.61 s
#>   RR  : mean 849.4 ms (SD 40.9), range 760-928 ms
#>   HR  : mean 70.8 bpm
#>   time RRi
#>  1.352 852
#>  2.220 868
#>  3.148 928
#>  4.076 928
#>  4.944 868
#>  5.764 820
#>   ... 64 more rows
```
