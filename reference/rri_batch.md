# Process many RR recordings in one call

Reads, cleans and analyses a folder of files, a vector of file paths or
a list of recordings already in memory, and binds every result into one
data frame with one block of rows per recording. A recording that fails
does not stop the batch: its row carries `status = "error"` and the
error message, so large studies can be processed unattended and the
problems reviewed later.

## Usage

``` r
rri_batch(
  x,
  fun = hrv_metrics,
  ...,
  pattern = "\\.(txt|csv|tsv|dat|rr|hrm|xlsx?|gz|fit|edf|bdf)$",
  recursive = FALSE,
  read_args = list(),
  clean = TRUE,
  clean_args = list(),
  workers = 1L,
  progress = interactive()
)
```

## Arguments

- x:

  A directory (or several), a character vector of file paths, or a named
  list of `rri` objects, data frames or numeric vectors.

- fun:

  Function applied to each recording, or `NULL`.

- ...:

  Further arguments passed to `fun`.

- pattern:

  Regular expression selecting files when `x` is a directory.

- recursive:

  Search sub-directories.

- read_args:

  List of arguments for
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  (e.g. `list(unit = "s", column = "RR")`).

- clean:

  Clean each recording with
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
  before `fun`.

- clean_args:

  List of arguments for
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md).

- workers:

  Number of parallel workers. On Windows a socket cluster is used, which
  needs CardioCurveR to be installed.

- progress:

  Show a progress bar (sequential runs only).

## Value

A data frame with `id`, `source` (file path, or `NA` for objects in
memory), `status` (`"ok"` or `"error"`), `message` (error or warnings),
`n_total` (beats in the recording), `artifact_pct` (when cleaning) and
the columns returned by `fun`. Write it to disk with
[`data.table::fwrite()`](https://rdrr.io/pkg/data.table/man/fwrite.html)
or [`write.csv()`](https://rdrr.io/r/utils/write.table.html).

## Details

`fun` receives each recording as an
[rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object (cleaned when `clean = TRUE`) and may return a one-row data frame
(e.g.
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)),
a data frame with several rows (e.g.
[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)),
a named vector (e.g. [`coef()`](https://rdrr.io/r/stats/coef.html) of a
fitted model) or a list of scalars. With `fun = NULL` the cleaned beats
of every recording are returned in long format.

## See also

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
for the formats that can be read.

## Examples

``` r
# Three recordings written to a temporary folder
dir <- file.path(tempdir(), "rr_batch")
dir.create(dir, showWarnings = FALSE)
set.seed(1)
for (i in 1:3) writeLines(as.character(round(800 + 40 * rnorm(400))),
                          file.path(dir, sprintf("subject_%02d.txt", i)))

# Standard HRV indices for every file
rri_batch(dir, hrv_metrics, domains = "time")
#>           id                                  source status message n_total
#> 1 subject_01 /tmp/RtmpiadO8m/rr_batch/subject_01.txt     ok             400
#> 2 subject_02 /tmp/RtmpiadO8m/rr_batch/subject_02.txt     ok             400
#> 3 subject_03 /tmp/RtmpiadO8m/rr_batch/subject_03.txt     ok             400
#>   artifact_pct n_beats  mean_rr median_rr     sdnn    rmssd     sdsd nn50
#> 1         0.50     400 800.8484     798.5 38.65326 54.70055 54.76902  143
#> 2         1.25     400 796.3097     795.0 43.20244 59.24429 59.31726  174
#> 3         1.00     400 797.1737     798.0 40.99341 56.48535 56.55625  162
#>      pnn50 nn20    pnn20     cvnn  mean_hr    sd_hr   min_hr   max_hr      hti
#> 1 35.83960  302 75.68922 4.826538 75.09668 3.666977 66.22517 87.71930 10.00000
#> 2 43.60902  310 77.69424 5.425331 75.57013 4.124416 63.02521 88.23529 10.52632
#> 3 40.60150  291 72.93233 5.142343 75.46696 3.930159 66.96429 89.41878 11.11111

# Any custom summary
rri_batch(dir, function(r) c(mean_hr = mean(60000 / r$RRi), n = nrow(r)))
#>           id                                  source status message n_total
#> 1 subject_01 /tmp/RtmpiadO8m/rr_batch/subject_01.txt     ok             400
#> 2 subject_02 /tmp/RtmpiadO8m/rr_batch/subject_02.txt     ok             400
#> 3 subject_03 /tmp/RtmpiadO8m/rr_batch/subject_03.txt     ok             400
#>   artifact_pct  mean_hr   n
#> 1         0.50 75.09668 400
#> 2         1.25 75.57013 400
#> 3         1.00 75.46696 400

# Recordings already in memory, e.g. split by subject
recs <- split(sim_RRi$RRi_simulated, rep(1:2, length.out = nrow(sim_RRi)))
rri_batch(recs, hrv_metrics, domains = "time", clean = FALSE)
#>   id source status message n_total n_beats mean_rr median_rr     sdnn    rmssd
#> 1  1   <NA>     ok            1001    1001 687.986     706.0 163.5810 173.3272
#> 2  2   <NA>     ok            1000    1000 684.798     708.5 156.7889 163.2173
#>       sdsd nn50    pnn50 nn20    pnn20     cvnn  mean_hr    sd_hr   min_hr
#> 1 173.4128  531 53.10000  795 79.50000 23.77678 95.55336 44.32403 40.00000
#> 2 163.2990  546 54.65465  809 80.98098 22.89564 94.71159 36.38751 41.60888
#>     max_hr      hti
#> 1 588.2353 23.27907
#> 2 419.5804 23.80952
```
