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
```
