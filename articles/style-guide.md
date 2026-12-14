# Style guide for contributors

CardioCurveR follows one rule above the others: **a result is not
finished until it can be seen, reported and trusted**. Every function is
documented with examples, every result can be printed, plotted, turned
into a table and described in a methods paragraph, and every one of
those paths is tested. This page says how, and which checks enforce it.
It is meant for anyone who adds to the package, and it also tells users
what they can count on.

## The promise to users

| Every… | …has | Checked by |
|----|----|----|
| exported function | a help page with a description of its value, runnable examples and links to related functions | `test-conventions.R`, `R CMD check` |
| exported function | at least one test that calls it | `test-conventions.R` |
| exported function and article | a place on the website | `test-conventions.R`, `pkgdown` |
| result | [`print()`](https://rdrr.io/r/base/print.html), [`plot()`](https://rdrr.io/r/graphics/plot.default.html), a table ([`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md) or a data frame) and a sentence from [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md) | `test-conventions.R` (the result contract) |
| plot | the package theme and colours, which users can replace | `test-conventions.R` |
| method | a warning when an argument is misspelled | `test-conventions.R` |
| analysis used in practice | a way in from the report, the command line or the app | `test-*-integration.R` |

## Names

- Functions are `snake_case` verbs or nouns that say what they return:
  [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md),
  [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md),
  [`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md),
  [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md).
  Three names from version 1 keep their capitals
  ([`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
  [`boot_RRi_parameters()`](https://matcasti.github.io/CardioCurveR/reference/boot_RRi_parameters.md),
  [`import_RRi_txt()`](https://matcasti.github.io/CardioCurveR/reference/import_RRi_txt.md))
  so that old scripts still run.
- A family shares its first word: `fit_*()` fits a model, `simulate_*()`
  makes data, `hrv_*()` computes indices, `plot_*()` draws what has no
  class of its own.
- Result classes start with the family: `rri_*` for series and their
  derivatives (`rri_hrv`, `rri_regimes`, `rri_study`), `*_fit` for
  models (`band_fit`, `spark_fit`).
- Column names are `snake_case` too, with units in the documentation
  rather than in the name: `mean_hr`, `rmssd`, `lf_power`.

## Arguments and messages

- The data come first (`x`), then what changes the result, then the
  details. Defaults are the values most studies would use, and the help
  page says where each comes from.
- Inputs are checked at the door with the internal helpers
  `.check_scalar()`, `.check_flag()` and `.as_rri_input()`. A message
  names the argument in backticks, says what it must be and, when it
  helps, what to do instead:

``` r

simulate_protocol("rest", artifacts = 0.9)
#> Error:
#> ! `artifacts` must be a single finite number in [0, 0.5].
```

- Methods catch misspelled arguments instead of swallowing them, and
  suggest the closest name:

``` r

fit <- estimate_RRi_curve(clean_rri(simulate_rri(seed = 1)))
p <- plot(fit, whcih = "fit")
#> Warning: `plot()` ignored unknown argument(s): `whcih` (did you mean `which`?).
```

- Warnings are for results that may mislead (a poor fit, a short
  recording, many artifacts); messages are for what the function did on
  its own (the time unit it guessed, the windows it chose). Neither
  appears when nothing needs saying.
- Code is ASCII only. Text with accents or symbols is written with `\u`
  escapes, such as `"Poincaré"`.

## Documentation

Every exported function has a roxygen block with:

1.  a title and a first paragraph that say what it is for, in words a
    physiologist would use;
2.  `@param` for every argument, with its unit and default;
3.  `@returns` that names the class and its columns or elements, and the
    methods it has;
4.  `@seealso` with the functions people use before or after it;
5.  `@references` with a DOI link for every method it implements;
6.  `@examples` that run in under five seconds each and show more than
    one use. Slow examples go in `\donttest{}`, never in `\dontrun{}`.

Articles are task-centred (“Changes of regime”, “Teaching with simulated
data”), start with what the reader will be able to do, show figures
early and end with references. A new article goes in the *Articles* menu
of `_pkgdown.yml`, and its functions in a section of the reference
index.

## The result contract

A function that returns something users will look at returns an object
of its own class, and that class meets the contract:

| Method | What it gives | Notes |
|----|----|----|
| [`print()`](https://rdrr.io/r/base/print.html) | A short summary: what it is, its size, the headline numbers | Ends with a hint of what to call next when that helps |
| [`plot()`](https://rdrr.io/r/graphics/plot.default.html) | A ggplot (or patchwork) in the package style | Uses `.cardio_theme()` and [`cardio_colors()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md), returns the plot |
| [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md) | A data frame with one row per estimate or per time point | Not needed when the result already is a data frame |
| [`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md) | A sentence or two for a methods section, with references | Raw data are exempt: the steps applied to them are described |
| [`summary()`](https://rdrr.io/r/base/summary.html) | Longer tables, when the result has more to say | Optional |

The test `every result prints, plots, tabulates and is described` builds
one object of every class and runs all four. A class can be excused from
a check only with a written reason, kept next to the test. Today the
exemptions are: raw recordings (`rri`, `ecg`), whose processing steps
are described instead; the STATE landscape, a property of the model; and
the tables made for papers
([`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md),
[`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md)),
which are the report.

``` r

w <- hrv_windowed(clean_rri(sim_RRi$RRi_simulated), window = 120, step = 60)
class(w)
#> [1] "rri_hrv_windowed" "rri_hrv"          "data.frame"
methods_text(w, software = FALSE)
#> HRV was followed over time in sliding windows of 120 s moved by 60 s.
#> Time-domain indices (SDNN, RMSSD, pNN50 and the HRV triangular index)
#> followed published standards (Task Force, 1996).
#> 
#> References
#> Task Force of the European Society of Cardiology and the North American
#>     Society of Pacing and Electrophysiology (1996). Heart rate variability:
#>     standards of measurement, physiological interpretation and clinical use.
#>     Circulation, 93(5), 1043-1065. https://doi.org/10.1161/01.CIR.93.5.1043
```

## Plots

- Plots return a ggplot object and draw nothing on their own, so users
  can add layers, change the theme or save them with
  [`ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html).
- They use `.cardio_theme()` and
  [`cardio_colors()`](https://matcasti.github.io/CardioCurveR/reference/theme_cardio.md),
  so the options `CardioCurveR.theme` and `CardioCurveR.colors` restyle
  every figure at once (see *Figures for publication*).
- Axis titles carry units: “RR interval (ms)”, “Time (min)”.
- A title says what is shown; a subtitle says how it was made when that
  matters (“after cleaning”, “windows of 120 s every 60 s”).
- Phases and segments are shaded the same way everywhere (see
  [`plot.rri()`](https://matcasti.github.io/CardioCurveR/reference/plot.rri.md)).

## Reports, the command line and the app

An analysis that people use on real data is reachable without writing R:

- [`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md)
  gains an argument for it when it belongs in a report of one recording
  (as `model` and `regimes` do);
- the command line gains a command or an option (`cardiocurver regimes`,
  `cardiocurver simulate --protocol`), listed in `cardiocurver help`;
- the app gains a tab or an option when it is interactive by nature.

Each of these paths has an integration test that runs it end to end,
from a file on disk to the table, figure or HTML page.

## Tests

Tests live in `tests/testthat/`, one file per topic, and come in layers:

| Layer | What it checks | Example |
|----|----|----|
| Unit | One function on small, known inputs, including every error message | `test-hrv.R` |
| Truth | A simulated input with a known answer is recovered | changes of regime found within seconds; planted artifacts found |
| Edge cases | Empty, short, constant, missing and badly scaled inputs | `test-edge-cases.R` |
| Integration | A whole path: file, cleaning, analysis, report, command line, app | `test-regimes-integration.R` |
| Conventions | The rules on this page | `test-conventions.R` |

Slow tests (Stan, long simulations) use `skip_on_cran()`. Random inputs
use a fixed `seed`. A test that compares numbers says why the tolerance
is what it is.

## Before a pull request

``` r

devtools::document()
devtools::test()          # includes the conventions
devtools::check()         # no errors or warnings, examples under 5 s
pkgdown::build_site()     # the new article and reference entries render
```

Add a line to `NEWS.md` for anything a user would notice.
