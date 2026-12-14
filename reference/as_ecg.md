# ECG signal

An `ecg` object is a data frame with `time` (seconds) and `ecg` (the
signal, usually in mV) and the attributes `fs` (sampling rate in Hz),
`unit`, `label` and, when read from a file, `source`. It is what
[`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md)
and
[`simulate_ecg()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ecg.md)
return and what
[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md),
[`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md)
and
[`plot_ecg()`](https://matcasti.github.io/CardioCurveR/reference/plot_ecg.md)
take. Any numeric vector with a sampling rate, or a data frame with a
time and a signal column, works as well.

## Usage

``` r
as_ecg(x, fs = NULL, column = NULL, unit = "mV")
```

## Arguments

- x:

  Numeric vector, or a data frame with a signal column.

- fs:

  Sampling rate in Hz. Needed for a vector; for a data frame it is taken
  from the time column when not given.

- column:

  Name of the signal column of a data frame (default: one named like
  `ecg` or `ekg`, else the first numeric column that is not time).

- unit:

  Unit of the signal, used for axis labels.

## Value

An `ecg` object.

## See also

[`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md),
[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md).

## Examples

``` r
# A numeric signal and its sampling rate (Hz)
e <- as_ecg(sin(seq(0, 20, by = 0.01)), fs = 100)
e
#> <ecg> 2001 samples at 100 Hz (20 s), ecg
#>  time         ecg
#>  0.00 0.000000000
#>  0.01 0.009999833
#>  0.02 0.019998667
#>  0.03 0.029995500
#>  0.04 0.039989334
#>  0.05 0.049979169

# A data frame with a time column (s); the rate is taken from the times
sim <- simulate_ecg(seed = 1)
d <- data.frame(t = sim$time, lead_ii = sim$ecg)
as_ecg(d, column = "lead_ii")
#> <ecg> 15205 samples at 250 Hz (60.8 s), lead_ii
#>   time         ecg
#>  0.000 -0.09126196
#>  0.004 -0.06501174
#>  0.008 -0.09244037
#>  0.012 -0.10486906
#>  0.016 -0.07985244
#>  0.020 -0.13436685

# The result goes straight to the detector
detect_rpeaks(as_ecg(d, column = "lead_ii"))
#> <rpeaks> 71 R peaks at 250 Hz, mean HR 70.6 bpm
#>   time index amplitude
#>  0.500   126  1.161127
#>  1.352   339  1.267824
#>  2.220   556  1.249767
#>  3.148   788  1.103368
#>  4.076  1020  1.100722
#>  4.944  1237  1.196781
```
