# Interactive app

Not everyone in a lab writes R.
[`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md)
opens the main steps of CardioCurveR in a browser window: load a
recording, choose how to clean it, look at the results and download
everything, including the full HTML report. The app runs on your own
computer, so the data never leave it.

``` r

install.packages(c("CardioCurveR", "shiny", "bslib"))
CardioCurveR::cardio_app()
```

The figures and tables in the app are the ones the package draws in R.
For the example exercise test, the **Recording** tab shows this
tachogram, with crosses on the original values of the corrected beats,
next to the quality checks:

![](interactive-app_files/figure-html/unnamed-chunk-3-1.svg)

    <rri_quality> passed all checks
      ok   duration       1199 s (at least 300 s)
      ok   artifacts      1.5% (at most 5.0%)
      ok   longest gap    1.68 s (at most 3.0 s)
           beats          1730 (0 missing), mean HR 90.4 bpm

## What you can do

| Tab | What it shows | Downloads |
|----|----|----|
| **Recording** | Beats, duration, mean heart rate, share of corrected beats; the tachogram; the quality checks of [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md) |  |
| **HRV** | Power spectrum, Poincaré plot and every index of [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md) | HRV table (CSV) |
| **Model** | The dual-logistic curve or the heart rate recovery indices, with their parameters | Parameters (CSV) |
| **ECG** | The ECG with its R peaks and RR intervals, for a window you choose |  |
| **Methods and downloads** | A draft methods paragraph with references | Methods text, cleaned RR (CSV), HTML report |

The sidebar holds the choices: the data, the cleaning (which detectors,
and whether flagged beats are interpolated or removed) and the model.
Every tab updates when a choice changes, and the HTML report uses the
same choices.

The **HRV** tab puts the spectrum and the Poincaré plot side by side:

![](interactive-app_files/figure-html/unnamed-chunk-5-1.svg)

## Your data

Choose **Upload a file** and pick any file that
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads: text and CSV exports from Polar, Garmin, Suunto, Kubios or Elite
HRV, Excel files, Garmin `.fit` files, or an ECG in EDF or BDF. For an
ECG saved as text, tick **an ECG** and give the sampling rate if the
file has no time column. Examples are ready to try: a simulated exercise
test, a Garmin file, an ECG, and five teaching protocols (rest, active
standing, paced breathing, an incremental test and mental stress) whose
phases are shaded in the plots, for classes without a single file to
prepare.

You can also open the app with a recording you already have in R:

``` r

library(CardioCurveR)
rr <- read_rri("participant_07.csv")
cardio_app(rr)
cardio_app(read_ecg("holter.edf"))
```

## Running it for others

[`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md)
returns a Shiny app, so it can run on a lab server for colleagues who do
not have R installed:

``` r

shiny::runApp(CardioCurveR::cardio_app(), host = "0.0.0.0", port = 3838)
```

For many recordings at once, use
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
and
[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
in R, or the `cardiocurver` command line; the app is meant for looking
at one recording closely.
