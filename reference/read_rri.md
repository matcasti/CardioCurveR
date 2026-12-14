# Read RR intervals from a file

Reads RR intervals from the export formats of chest straps, watches, ECG
software and spreadsheets, and returns an
[rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object. Nothing is removed or corrected on reading; use
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
afterwards so every step stays explicit. To read and process many files
at once, see
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md).

## Usage

``` r
read_rri(
  file,
  column = NULL,
  time_column = NULL,
  unit = c("auto", "ms", "s", "bpm"),
  type = c("auto", "rr", "peaks"),
  time_unit = c("s", "min"),
  sheet = 1,
  ...
)
```

## Arguments

- file:

  Path to the file.

- column:

  Name or position of the RR column. Detected when `NULL`.

- time_column:

  Name or position of a column with beat times or timestamps (numbers in
  seconds, or date-times). When `NULL` a column named `time` or `t`, or
  whose name contains "time" or "stamp", is used if present; otherwise
  times are the cumulative sum of the intervals.

- unit:

  Unit of the values: `"auto"`, `"ms"`, `"s"` or `"bpm"`.

- type:

  `"rr"` for intervals, `"peaks"` for R-peak times, or `"auto"` (a
  strictly increasing series of at least 10 values is read as peak
  times).

- time_unit:

  Unit of the `time` column of the result: `"s"` or `"min"`.

- sheet:

  Sheet of an Excel file.

- ...:

  Further arguments passed to
  [`data.table::fread()`](https://rdrr.io/pkg/data.table/man/fread.html).

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object. The attribute `source` holds the file path and, when the file
had date-time stamps, `start_time` holds the first one. Columns named
`phase`, `segment`, `regime` or `true_artifact` (as written by
[`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md),
[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
or
[`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md))
are kept.

## Details

Supported layouts, detected automatically:

- one value per line, with or without a header (the plain RR export of
  most chest straps and HRV apps);

- all values on one line separated by commas, semicolons or spaces;

- delimited tables (comma, semicolon, tab or space) with several
  columns; the RR column is found by name (`RR`, `RRi`, `IBI`, `NN`,
  `RR-interval [ms]`, ...) or given in `column`;

- Polar `.hrm` files (the `[HRData]` section) and the RR export of Polar
  Sensor Logger;

- Garmin `.fit` files with HRV (beat-to-beat) logging turned on;

- ECG in EDF, EDF+ or BDF files: the R peaks are detected with
  [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
  and turned into RR intervals
  ([`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md)),
  with `column` naming the ECG channel if needed;

- decimal commas (`0,812`), as written by spreadsheets in many locales;

- gzip-compressed files (`.gz`) and, if the `readxl` package is
  installed, Excel files (`.xlsx`, `.xls`).

Values can be RR intervals in milliseconds or seconds, beat-to-beat
heart rate (bpm) or R-peak times (an increasing series of beat times, as
written by ECG peak detectors), see `unit` and `type`. A unit written in
the column header (`[ms]`, `(s)`, `bpm`) is used when `unit = "auto"`.

## See also

[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
for many files,
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
to correct artifacts.

## Examples

``` r
path <- tempfile(fileext = ".txt")
writeLines(as.character(round(sim_RRi$RRi_simulated[1:200])), path)
read_rri(path)
#> <rri> 200 beats over 163.05 s
#>   RR  : mean 819.5 ms (SD 79.8), range 476-1522 ms
#>   HR  : mean 73.8 bpm
#>   time RRi
#>  0.848 848
#>  1.717 869
#>  2.552 835
#>  3.338 786
#>  4.096 758
#>  4.854 758
#>   ... 194 more rows

# Semicolon table with a header unit and decimal commas
path2 <- tempfile(fileext = ".csv")
writeLines(c("beat;RR-interval [s]", "1;0,812", "2;0,798", "3;0,805"), path2)
read_rri(path2)
#> <rri> 3 beats over 1.60 s
#>   RR  : mean 805.0 ms (SD 7.0), range 798-812 ms
#>   HR  : mean 74.5 bpm
#>   time RRi
#>  0.812 812
#>  1.610 798
#>  2.415 805
```
