# Create an RR interval (`rri`) object

`as_rri()` turns a numeric vector of RR intervals (or a data frame
holding them) into a tidy `rri` object: a data frame with one row per
beat and the columns `time` and `RRi`. Every preprocessing, HRV and
modeling function in CardioCurveR accepts an `rri` object, so creating
one first gives a single, predictable starting point for any workflow.

## Usage

``` r
as_rri(
  x,
  time = NULL,
  unit = c("auto", "ms", "s", "bpm"),
  time_unit = c("s", "min"),
  column = NULL
)

is_rri(x)
```

## Arguments

- x:

  A numeric vector of RR intervals, or a data frame containing them. For
  a data frame the RR column is taken from `column`, or detected by name
  (`RRi`, `RR`, `rr`, `rri`, `rr_ms`, `ibi`, `nn`), or else the last
  numeric column is used.

- time:

  Optional numeric vector of beat times, in `time_unit`. If `NULL` (the
  default) times are the cumulative sum of the RR intervals. For a data
  frame a column named `time` or `t` is used when present.

- unit:

  Unit of the values: `"auto"` (default), `"ms"`, `"s"` or `"bpm"`
  (beat-to-beat heart rate, converted with \\60000/HR\\). With `"auto"`
  a median below 10 is read as seconds, a median between 25 and 250 as
  beat-to-beat heart rate (with a message) and anything else as
  milliseconds. Intervals are always stored in milliseconds.

- time_unit:

  Unit of the `time` column: `"s"` (default) or `"min"`.

- column:

  Name of the RR column when `x` is a data frame.

## Value

An object of class `c("rri", "data.frame")` with columns:

- time:

  Beat time, in `time_unit`.

- RRi:

  RR interval in milliseconds.

Extra columns of a data frame input (for instance an `artifact` flag)
are kept. The attribute `time_unit` records the time unit.

`is_rri()` returns `TRUE` for `rri` objects.

## See also

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
to read a file,
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
to correct artifacts and
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
for standard HRV indices.

## Examples

``` r
rr <- as_rri(c(800, 810, 790, 805, 795))
rr
#> <rri> 5 beats over 3.20 s
#>   RR  : mean 800.0 ms (SD 7.9), range 790-810 ms
#>   HR  : mean 75.0 bpm
#>   time RRi
#>  0.800 800
#>  1.610 810
#>  2.400 790
#>  3.205 805
#>  4.000 795

# Intervals in seconds are detected and converted to milliseconds
as_rri(c(0.80, 0.81, 0.79))
#> <rri> 3 beats over 1.60 s
#>   RR  : mean 800.0 ms (SD 10.0), range 790-810 ms
#>   HR  : mean 75.0 bpm
#>  time RRi
#>  0.80 800
#>  1.61 810
#>  2.40 790

# Heart rate in bpm, said explicitly
as_rri(c(75, 74, 76, 75), unit = "bpm")
#> <rri> 4 beats over 2.40 s
#>   RR  : mean 800.1 ms (SD 8.7), range 789-811 ms
#>   HR  : mean 75.0 bpm
#>      time      RRi
#>  0.800000 800.0000
#>  1.610811 810.8108
#>  2.400284 789.4737
#>  3.200284 800.0000

# From a data frame
as_rri(sim_RRi, time = sim_RRi$time, time_unit = "min")
#> <rri> 1760 beats over 19.98 min
#>   RR  : mean 681.4 ms (SD 150.0), range 243-1777 ms
#>   HR  : mean 92.8 bpm
#>        time   RRi
#>  0.00000000 848.3
#>  0.01413878 869.1
#>  0.02862318 835.1
#>  0.04254165 785.5
#>  0.05563299 758.0
#>  0.06826688 757.6
#>   ... 1754 more rows

# Name the column when it is not obvious
d <- data.frame(beat = 1:4, ibi_ms = c(812, 798, 805, 820))
as_rri(d, column = "ibi_ms")
#> <rri> 4 beats over 2.42 s
#>   RR  : mean 808.8 ms (SD 9.4), range 798-820 ms
#>   HR  : mean 74.2 bpm
#>   time RRi beat
#>  0.812 812    1
#>  1.610 798    2
#>  2.415 805    3
#>  3.235 820    4
is_rri(as_rri(d, column = "ibi_ms"))
#> [1] TRUE
```
