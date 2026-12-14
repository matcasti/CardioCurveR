## Submission

This is a major update (2.0.0). It adds import, preprocessing and heart rate
variability tools, three new models (BAND, SPARK and STATE), classic models
of RR intervals (heart rate recovery, autoregressive spectra, the IPFM
pacemaker and the inverse Gaussian point process), parameter tables and model
comparison, quality checks, group curves, a methods paragraph with references,
HTML reports, group comparisons with linear and nonlinear mixed models,
R-peak detection from raw ECGs (EDF, BDF, text) and Garmin FIT files, an
interactive 'shiny' app, batch processing from R and from the command line,
and new documentation. Existing functions keep their interface.

`install_cli()` copies a launcher script from `inst/bin` only into a folder
that the user names; it has no default and writes nothing on its own. Its
example is in `\dontrun{}` for that reason. `cardio_report()` likewise has
no default `file`; its example writes to `tempdir()`. `cardio_app()` only builds
the app object; its example runs only in interactive sessions.

## R CMD check results

0 errors | 0 warnings | 0 notes
