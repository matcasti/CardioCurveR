# Analyse a recording in an interactive app

Opens a point-and-click app for colleagues who do not write R code. Load
a recording (any file
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads, an ECG in EDF, BDF or text, or one of the examples), choose how
to clean it, and look at the quality checks, the tachogram, HRV indices,
the spectrum, the Poincaré plot and a model fit. Everything shown can be
downloaded: the cleaned series, the HRV table, the model parameters, a
draft methods paragraph and the full HTML report of
[`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md).

## Usage

``` r
cardio_app(x = NULL, ...)
```

## Arguments

- x:

  Optional recording to open with: a file path, an
  [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, an
  [ecg](https://matcasti.github.io/CardioCurveR/reference/as_ecg.md)
  object, a data frame with RR intervals or a numeric vector of RR
  intervals in ms.

- ...:

  Further arguments passed to
  [`shiny::shinyApp()`](https://rdrr.io/pkg/shiny/man/shinyApp.html),
  such as `options = list(port = 4321)`.

## Value

A Shiny app object. It opens when printed, which is what happens when
you call `cardio_app()` at the console; pass it to
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html) to run it
from a script.

## Details

The app runs on your own computer; files are never uploaded anywhere. It
needs the shiny and bslib packages, and the HTML report also needs
rmarkdown and pandoc.

## See also

[`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
writes the same report without the app;
[`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md)
runs the analysis from a terminal.

## Examples

``` r
if (interactive() && requireNamespace("shiny", quietly = TRUE) &&
    requireNamespace("bslib", quietly = TRUE)) {
  cardio_app()
  # open it with your own data
  cardio_app(simulate_rri(seed = 2))
}
```
