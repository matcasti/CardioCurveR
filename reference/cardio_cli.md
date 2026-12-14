# Use CardioCurveR from the command line

`cardio_cli()` runs CardioCurveR from a terminal, a shell script, a
Makefile or a workflow manager (Snakemake, Nextflow, Slurm job arrays),
without writing R code. It reads one or more recordings (files or whole
folders, in every format
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads), cleans them, runs the chosen analysis and writes a table to the
screen or to a file. Errors in one recording never stop the others: each
row says whether it worked.

## Usage

``` r
cardio_cli(args = commandArgs(trailingOnly = TRUE))
```

## Arguments

- args:

  Character vector of arguments, as typed after the command name. By
  default those given on the command line.

## Value

The exit status (an integer), invisibly. The launcher passes it to the
shell.

## Details

Call it from a terminal with the launcher that
[`install_cli()`](https://matcasti.github.io/CardioCurveR/reference/install_cli.md)
puts on your path,

    cardiocurver hrv recordings/ --out hrv.csv

or, with no installation, through `Rscript`:

    Rscript -e "CardioCurveR::cardio_cli()" --args hrv recordings/

## Commands

- `info <inputs>`:

  Beats, duration, mean RR and heart rate, and the share of artifacts of
  each recording.

- `quality <inputs>`:

  Quality checks of each recording
  ([`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md)):
  duration, artifacts and the longest gap, with pass/fail columns.
  Options `--min-duration` and `--max-gap` (seconds) and
  `--max-artifacts`.

- `hrv <inputs>`:

  Heart rate variability
  ([`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md));
  with `--window` and `--step` (seconds), over sliding windows
  ([`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)).
  `--domains time,frequency,nonlinear` picks the domains.

- `fit <inputs> --model <name>`:

  Fits a model and returns its parameters with confidence intervals
  ([`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)).
  Models: `dual-logistic`
  ([`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)),
  `hrr`
  ([`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md),
  option `--end`), `point-process`
  ([`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md),
  options `--order`, `--window`), `ar`
  ([`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md),
  band powers; option `--order`).

- `regimes <inputs>`:

  Changes of regime
  ([`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)),
  one row per segment with its regime, start, end, beats, mean RR and
  RMSSD. Options `--method pelt|binseg|hmm`, `--min-length` (seconds),
  `--n-regimes`, `--penalty mbic|bic|aic|<number>`,
  `--change-in meanvar|mean` and `--signal rr|hr`.

- `ecg <input>`:

  Detects the R peaks of an ECG file (EDF, EDF+, BDF or text;
  [`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md),
  [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md))
  and writes each beat time with its RR interval. Options `--channel`
  (EDF channel), `--fs` (sampling rate of a text file without time) and
  `--column`.

- `clean <input>`:

  Writes the cleaned series (time, RRi) of one recording
  ([`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)).

- `plot <input> --what <name> --out <file>`:

  Saves a figure (`.png`, `.pdf` or `.svg`) of `rri` (the series), `psd`
  (Welch spectrum), `ar`, `fit` (dual-logistic), `hrr`, `point-process`,
  `regimes` (with the options of `regimes`) or `ecg` (the ECG with its R
  peaks and RR intervals; options `--from`, `--to` in seconds). Options
  `--width`, `--height` (inches) and `--dpi`.

- `report <inputs> --out <file.html | folder>`:

  Writes an HTML report of each recording
  ([`cardio_report()`](https://matcasti.github.io/CardioCurveR/reference/cardio_report.md));
  with several inputs `--out` is a folder and each report takes the name
  of its file. Options `--model none|dual-logistic|hrr`,
  `--regimes none|pelt|binseg|hmm` and `--title`.

- `simulate --model rri|ipfm`:

  Writes a simulated recording
  ([`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md),
  [`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md));
  options `--duration`, `--seed`. With `--protocol <name>` the recording
  follows one of the
  [`rri_protocols()`](https://matcasti.github.io/CardioCurveR/reference/rri_protocols.md)
  and has a `phase` column
  ([`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md));
  `--artifacts <share>` plants artifacts
  ([`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md))
  marked in `true_artifact`.

- `help`, `version`:

  Usage, and the package version.

## Common options

- `--out <file>`:

  Where to write the result; the format follows the extension (`.csv`,
  `.tsv`, `.md`). Without it the table goes to the screen (standard
  output) as CSV, ready to pipe.

- `--format csv|tsv|md`:

  Format when writing to the screen.

- `--unit auto|ms|s|bpm`, `--type auto|rr|peaks`, `--column <name>`,
  `--time-unit s|min`:

  How to read the files (see
  [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)).

- `--no-clean`:

  Skip artifact cleaning
  ([`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
  is applied by default).

- `--max-artifacts <share>`:

  Largest share of beats that cleaning may correct (default 0.05).

- `--recursive`, `--pattern <regex>`, `--workers <n>`:

  For folders: look in subfolders, which files to take, and how many
  recordings to process in parallel.

- `--digits <n>`:

  Significant digits in the output.

- `--quiet`:

  No progress messages.

Options take their value after a space or an equals sign (`--window 300`
or `--window=300`).

## Exit status

0 when everything worked, 1 when the command could not run (for instance
a wrong option), and 3 when some recordings failed and others worked
(the failed ones are listed with their error in the `status` and
`message` columns). Tables go to standard output and messages to
standard error, so the output can be piped safely.

## See also

[`install_cli()`](https://matcasti.github.io/CardioCurveR/reference/install_cli.md)
to put the `cardiocurver` command on your path,
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
for the same batch processing from R.

## Examples

``` r
f <- tempfile(fileext = ".csv")
cardio_cli(c("simulate", "--model", "ipfm", "--duration", "300",
             "--seed", "1", "--out", f, "--quiet"))
cardio_cli(c("info", f))
#> cardiocurver: info on 1 input(s)
#> "id","source","status","message","n_total","artifact_pct","beats","duration_s","mean_rr","sd_rr","mean_hr"
#> "file1c4126f2e32b","/tmp/RtmpjQb040/file1c4126f2e32b.csv","ok","",374,0,374,298.541,800.296,31.604,75.0888
#> cardiocurver: done, 1 recording(s)
cardio_cli(c("hrv", f, "--domains", "time", "--format", "md"))
#> cardiocurver: hrv on 1 input(s)
#> | id | source | status | message | n_total | artifact_pct | n_beats | mean_rr | median_rr | sdnn | rmssd | sdsd | nn50 | pnn50 | nn20 | pnn20 | cvnn | mean_hr | sd_hr | min_hr | max_hr | hti |
#> |---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
#> | file1c4126f2e32b | /tmp/RtmpjQb040/file1c4126f2e32b.csv | ok |  | 374 | 0 | 374 | 800.296 | 798.959 | 31.604 | 29.6428 | 29.6818 | 35 | 9.38338 | 210 | 56.3003 | 3.94904 | 75.0888 | 2.96267 | 68.0882 | 82.3265 | 9.35 |
#> cardiocurver: done, 1 recording(s)
cardio_cli(c("fit", f, "--model", "point-process", "--order", "4"))
#> cardiocurver: fit on 1 input(s)
#> "id","source","status","message","n_total","artifact_pct","term","estimate","std_error","conf_low","conf_high"
#> "file1c4126f2e32b","/tmp/RtmpjQb040/file1c4126f2e32b.csv","ok","",374,0,"theta0",0.389423,0.049286,0.292824,0.486022
#> "file1c4126f2e32b","/tmp/RtmpjQb040/file1c4126f2e32b.csv","ok","",374,0,"theta1",0.902614,0.0513638,0.801943,1.00329
#> "file1c4126f2e32b","/tmp/RtmpjQb040/file1c4126f2e32b.csv","ok","",374,0,"theta2",-0.527361,0.0689691,-0.662538,-0.392184
#> "file1c4126f2e32b","/tmp/RtmpjQb040/file1c4126f2e32b.csv","ok","",374,0,"theta3",-0.039064,0.0689835,-0.174269,0.0961412
#> "file1c4126f2e32b","/tmp/RtmpjQb040/file1c4126f2e32b.csv","ok","",374,0,"theta4",0.177415,0.051154,0.077155,0.277675
#> "file1c4126f2e32b","/tmp/RtmpjQb040/file1c4126f2e32b.csv","ok","",374,0,"lambda",1102.95,81.0902,944.012,1261.88
#> cardiocurver: done, 1 recording(s)
```
