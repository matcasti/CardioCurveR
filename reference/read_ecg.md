# Read an ECG from a file

Reads the ECG of EDF and EDF+ files (Kemp et al., 1992; Kemp and Olivan,
2003), BioSemi BDF files and delimited text files, such as the ECG
export of the Polar H10 (Polar Sensor Logger) or of other devices, and
returns an `ecg` object for
[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
and
[`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md).

## Usage

``` r
read_ecg(file, channel = NULL, fs = NULL, column = NULL, ...)
```

## Arguments

- file:

  Path to the file.

- channel:

  Channel name or number of an EDF/BDF file.

- fs:

  Sampling rate in Hz, for text files without a time column.

- column:

  Signal column of a text file.

- ...:

  Further arguments passed to
  [`data.table::fread()`](https://rdrr.io/pkg/data.table/man/fread.html)
  for text files.

## Value

An `ecg` object with the attribute `source`; EDF and BDF files also give
`channels` (the labels of every signal) and `start_time`.

## Details

For EDF and BDF files the channel is chosen by `channel` (name or
number); by default the first one whose label contains "ECG" or "EKG",
else the first signal. Digital values are converted to physical units
with the calibration of the header, and the result is in mV when the
file says uV or V. Annotation channels of EDF+ are skipped. For text
files, the sampling rate comes from `fs` or from a time column (`[ns]`,
`[ms]` or seconds, read from its name).

## References

Kemp, B., Varri, A., Rosa, A. C., Nielsen, K. D., & Gade, J. (1992). A
simple format for exchange of digitized polygraphic recordings.
*Electroencephalography and Clinical Neurophysiology*, 82(5), 391–393.
[doi:10.1016/0013-4694(92)90009-7](https://doi.org/10.1016/0013-4694%2892%2990009-7)

Kemp, B., & Olivan, J. (2003). European data format 'plus' (EDF+), an
EDF alike standard format for the exchange of physiological data.
*Clinical Neurophysiology*, 114(9), 1755–1761.
[doi:10.1016/S1388-2457(03)00123-8](https://doi.org/10.1016/S1388-2457%2803%2900123-8)

## See also

[`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md);
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads EDF files straight into RR intervals.

## Examples

``` r
f <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
e <- read_ecg(f)
e
#> <ecg> 7500 samples at 250 Hz (30 s), ECG I
#>   source: example_ecg.edf
#>   time        ecg
#>  0.000 0.04940855
#>  0.004 0.08175873
#>  0.008 0.19827930
#>  0.012 0.13069247
#>  0.016 0.11233891
#>  0.020 0.14245617
plot_ecg(e, to = 10)


# Pick a channel by name
attr(e, "channels")
#> [1] "ECG I" "Resp" 
read_ecg(f, channel = "ECG I")
#> <ecg> 7500 samples at 250 Hz (30 s), ECG I
#>   source: example_ecg.edf
#>   time        ecg
#>  0.000 0.04940855
#>  0.004 0.08175873
#>  0.008 0.19827930
#>  0.012 0.13069247
#>  0.016 0.11233891
#>  0.020 0.14245617

# A text export: one column and a sampling rate
txt <- tempfile(fileext = ".txt")
writeLines(format(simulate_ecg(seed = 1)$ecg), txt)
read_ecg(txt, fs = 250)
#> <ecg> 15205 samples at 250 Hz (60.8 s), V1
#>   source: file1c5967dd4820.txt
#>   time         ecg
#>  0.000 -0.09126196
#>  0.004 -0.06501174
#>  0.008 -0.09244037
#>  0.012 -0.10486910
#>  0.016 -0.07985244
#>  0.020 -0.13436690
```
