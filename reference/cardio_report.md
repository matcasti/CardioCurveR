# Write an HTML report of one recording

Produces a single, self-contained HTML file that documents a recording
from raw data to results: where the data came from, the quality checks,
the cleaning, the tachogram, HRV indices, the spectrum and Poincaré
plot, an optional model fit with its parameter table, optional changes
of regime
([`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)),
a draft methods paragraph with references, and the R and package
versions used. Send it to a colleague, attach it to a lab notebook or
keep one per participant.

## Usage

``` r
cardio_report(
  x,
  file,
  model = c("none", "dual-logistic", "hrr"),
  regimes = c("none", "pelt", "binseg", "hmm"),
  clean = TRUE,
  clean_args = list(),
  title = NULL,
  read_args = list(),
  quality_args = list(),
  quiet = TRUE
)
```

## Arguments

- x:

  A file path (read with
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)),
  an [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame with RR intervals or a numeric vector of RR
  intervals in ms.

- file:

  Path of the HTML file to write. There is no default, so nothing is
  written unless you name a file.

- model:

  Model to fit and report: `"none"` (default), `"dual-logistic"`
  ([`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md))
  or `"hrr"`
  ([`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md)).

- regimes:

  Add a section on changes of regime found by
  [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)
  with this method: `"none"` (default), `"pelt"`, `"binseg"` or `"hmm"`.

- clean:

  Clean the recording with
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
  first (default `TRUE`).

- clean_args:

  List of arguments for
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md),
  such as `list(detect = "mad", correct = "linear")`; the report states
  them.

- title:

  Report title; defaults to the file name.

- read_args:

  List of arguments for
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
  when `x` is a path.

- quality_args:

  List of limits for
  [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md).

- quiet:

  Suppress rendering messages (default `TRUE`).

## Value

The path of the report, invisibly.

## Details

Rendering needs the rmarkdown and knitr packages and pandoc (bundled
with RStudio). Sections that cannot be computed for a recording, for
example a spectrum of a very short series, say why instead of stopping
the report.

## See also

[`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md),
[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md),
[`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md);
the `report` command of
[`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md)
writes the same report from a terminal.

## Examples

``` r
# \donttest{
if (rmarkdown::pandoc_available()) {
  rr <- simulate_rri(seed = 1)
  out <- cardio_report(rr, file = file.path(tempdir(), "report.html"),
                       model = "dual-logistic", regimes = "hmm",
                       title = "Participant 01")
  file.exists(out)
}
#> [1] TRUE
# }
```
