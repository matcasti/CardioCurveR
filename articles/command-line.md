# Command line

Large studies are often run from a terminal or a pipeline (Make,
Snakemake, Nextflow, Slurm job arrays) rather than from an R session.
CardioCurveR ships a `cardiocurver` command for this: it reads files or
whole folders in every format
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
understands, cleans them, runs the analysis and writes a table that
other tools can read.

## Installing the command

Run once in R, choosing a folder that is on your `PATH`:

``` r

CardioCurveR::install_cli("~/.local/bin")   # Linux and macOS
CardioCurveR::install_cli("C:/Users/me/bin") # Windows (writes cardiocurver.cmd)
```

Then, in a terminal:

``` bash
cardiocurver help
```

Without installing anything you can call the same interface through
`Rscript`:

``` bash
Rscript -e "CardioCurveR::cardio_cli()" --args hrv recordings/
```

In this article each command is run from R with
[`cardio_cli()`](https://matcasti.github.io/CardioCurveR/reference/cardio_cli.md),
which takes the same words you would type after `cardiocurver`, and
shows what the terminal would print.

## Commands

``` r

cardiocurver("help")
#> Usage: cardiocurver <command> [inputs] [options]
#> 
#> Commands:
#>   info <inputs>                   Beats, duration, mean RR and HR, artifacts
#>   quality <inputs>                Quality checks (--min-duration, --max-gap)
#>   hrv <inputs>                    HRV metrics (--domains, --window, --step)
#>   fit <inputs> --model <name>     Parameters of dual-logistic, hrr,
#>                                   point-process or ar (--order, --end)
#>   ecg <input>                     R peaks of an ECG file (--channel, --fs)
#>   clean <input>                   Cleaned series (time, RRi)
#>   plot <input> --what <name> --out fig.png
#>                                   rri, psd, ar, fit, hrr, point-process,
#>                                   regimes, ecg
#>   regimes <inputs>                Changes of regime, one row per segment
#>                                   (--method pelt|binseg|hmm, --min-length)
#>   report <inputs> --out <html|folder>
#>                                   HTML report (--model, --regimes)
#>   simulate --model rri|ipfm       Simulated recording (--duration, --seed,
#>            --protocol <name>       --artifacts); a teaching protocol with phases
#>   help [command] | version
#> 
#> Inputs are files or folders. Main options:
#>   --out <file>       .csv, .tsv or .md (default: CSV to the screen)
#>   --format <fmt>     csv, tsv or md, when writing to the screen
#>   --unit <u>         auto, ms, s or bpm     --type auto|rr|peaks
#>   --column <name>    column with the data   --time-unit s|min
#>   --no-clean         skip artifact cleaning --max-artifacts <share>
#>   --recursive        search subfolders      --pattern <regex>
#>   --workers <n>      parallel recordings    --digits <n>
#>   --quiet            no progress messages
#> 
#> Exit status: 0 ok, 1 usage error, 3 some recordings failed.
#> More: https://matcasti.github.io/CardioCurveR/articles/command-line.html
```

Each command has its own help, with its options, defaults and examples.
Type `cardiocurver help hrv` or `cardiocurver hrv --help`:

``` r

cardiocurver(c("help", "hrv"))
#> Usage: cardiocurver hrv <inputs>
#> 
#> Time, frequency and nonlinear HRV, whole or in sliding windows.
#> 
#> Options:
#>   --domains <list>     time,frequency,nonlinear (all)
#>   --window <s>         window length in seconds, for sliding windows
#>   --step <s>           step between windows in seconds (= window)
#> 
#> Also: --out, --format, --unit, --column, --recursive, --workers and --quiet
#> (see `cardiocurver help`).
#> 
#> Examples:
#>   cardiocurver hrv participant_01.txt
#>   cardiocurver hrv data/ --domains time --workers 4 --out hrv.csv
#>   cardiocurver hrv exercise.csv --window 60 --step 30 --out windows.csv
```

### Simulated recordings to try it

``` r

cardiocurver("simulate", "--model", "ipfm", "--duration", "300", "--seed", "1",
             "--out", "rest.csv", "--quiet")
cardiocurver("simulate", "--seed", "2", "--out", "exercise.csv", "--quiet")
```

``` bash
cardiocurver simulate --model ipfm --duration 300 --seed 1 --out rest.csv
cardiocurver simulate --seed 2 --out exercise.csv
```

A teaching protocol gives a recording in phases, and `--artifacts`
plants errors that are marked in a `true_artifact` column, so students
can check their cleaning:

``` r

cardiocurver("simulate", "--protocol", "orthostatic", "--artifacts", "0.02", "--seed", "3",
             "--out", "standing.csv", "--quiet")
head(read.csv("standing.csv"), 3)
#>       time     RRi  phase true_artifact
#> 1 0.000000 908.985 supine         FALSE
#> 2 0.908985 432.289 supine          TRUE
#> 3 1.341270 550.866 supine          TRUE
```

``` bash
cardiocurver simulate --protocol orthostatic --artifacts 0.02 --seed 3 --out standing.csv
```

The protocols are `rest`, `orthostatic`, `paced_breathing`, `exercise`,
`incremental` and `mental_stress`; see [Teaching with simulated
data](https://matcasti.github.io/CardioCurveR/articles/teaching.md).

### What is in each file

``` r

cardiocurver("info", "rest.csv", "exercise.csv", "--digits", "4", "--quiet")
#> "id","source","status","message","n_total","artifact_pct","beats","duration_s","mean_rr","sd_rr","mean_hr"
#> "rest","rest.csv","ok","",374,0,374,298.5,800.3,31.6,75.09
#> "exercise","exercise.csv","ok","",1746,1.718,1746,1199,683.5,117.4,91.12
```

### Quality checks

Screen recordings before analysing them: duration, share of artifacts
and the longest gap between beats, each with a pass/fail column
(`--min-duration`, `--max-gap` in seconds, `--max-artifacts` as a
share):

``` r

cardiocurver("quality", ".", "--min-duration", "300", "--digits", "3", "--format", "md", "--quiet")
#> | id | source | status | message | n_total | duration_s | n_beats | n_missing | artifact_pct | longest_gap_s | mean_hr | ok_duration | ok_artifacts | ok_gap | ok |
#> |---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
#> | exercise | ./exercise.csv | ok |  | 1746 | 1200 | 1746 | 0 | 1.72 | 1.55 | 91.1 | TRUE | TRUE | TRUE | TRUE |
#> | rest | ./rest.csv | ok |  | 374 | 299 | 374 | 0 | 0 | 0.881 | 75.1 | FALSE | TRUE | TRUE | FALSE |
#> | standing | ./standing.csv | ok |  | 748 | 620 | 748 | 0 | 3.07 | 1.48 | 73.8 | TRUE | TRUE | TRUE | TRUE |
```

### Heart rate variability

Every recording in a folder, one row each, time domain only, as a
Markdown table:

``` r

cardiocurver("hrv", ".", "--domains", "time", "--digits", "3", "--format", "md", "--quiet")
#> | id | source | status | message | n_total | artifact_pct | n_beats | mean_rr | median_rr | sdnn | rmssd | sdsd | nn50 | pnn50 | nn20 | pnn20 | cvnn | mean_hr | sd_hr | min_hr | max_hr | hti |
#> |---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
#> | exercise | ./exercise.csv | ok |  | 1746 | 1.72 | 1746 | 684 | 726 | 117 | 29.5 | 29.5 | 162 | 9.28 | 925 | 53 | 17.2 | 91.1 | 19.7 | 68.4 | 146 | 17.3 |
#> | rest | ./rest.csv | ok |  | 374 | 0 | 374 | 800 | 799 | 31.6 | 29.6 | 29.7 | 35 | 9.38 | 210 | 56.3 | 3.95 | 75.1 | 2.96 | 68.1 | 82.3 | 9.35 |
#> | standing | ./standing.csv | ok |  | 748 | 3.07 | 748 | 830 | 783 | 117 | 38.6 | 38.6 | 159 | 21.3 | 461 | 61.7 | 14.1 | 73.8 | 10.2 | 55.4 | 101 | 15 |
```

With `--window` and `--step` (seconds) the metrics are computed over
sliding windows, one row per window:

``` bash
cardiocurver hrv exercise.csv --window 60 --step 30 --out hrv_windows.csv
```

### Model parameters

`fit` returns one row per parameter with its 95% confidence interval,
for `dual-logistic`, `hrr`, `point-process` or `ar`:

``` r

cardiocurver("fit", "exercise.csv", "--model", "dual-logistic", "--digits", "4", "--quiet")
#> "id","source","status","message","n_total","artifact_pct","term","estimate","std_error","conf_low","conf_high"
#> "exercise","exercise.csv","ok","",1746,1.718,"alpha",778.7,1.902,774.9,782.4
#> "exercise","exercise.csv","ok","",1746,1.718,"beta",-361.9,4.747,-371.2,-352.6
#> "exercise","exercise.csv","ok","",1746,1.718,"c",0.8833,0.006127,0.8713,0.8953
#> "exercise","exercise.csv","ok","",1746,1.718,"lambda",-2.86,0.108,-3.072,-2.648
#> "exercise","exercise.csv","ok","",1746,1.718,"phi",-1.995,0.08963,-2.171,-1.819
#> "exercise","exercise.csv","ok","",1746,1.718,"tau",5.988,0.01336,5.961,6.014
#> "exercise","exercise.csv","ok","",1746,1.718,"delta",2.974,0.02818,2.919,3.029
cardiocurver("fit", "rest.csv", "--model", "ar", "--digits", "3", "--quiet")
#> "id","source","status","message","n_total","artifact_pct","term","estimate"
#> "rest","rest.csv","ok","",374,0,"vlf_power",3.48
#> "rest","rest.csv","ok","",374,0,"lf_power",512
#> "rest","rest.csv","ok","",374,0,"hf_power",413
#> "rest","rest.csv","ok","",374,0,"vlf_peak",0.0391
#> "rest","rest.csv","ok","",374,0,"lf_peak",0.0988
#> "rest","rest.csv","ok","",374,0,"hf_peak",0.251
#> "rest","rest.csv","ok","",374,0,"lf_hf",1.24
#> "rest","rest.csv","ok","",374,0,"order",19
```

### Changes of regime

`regimes` finds where the rhythm changes and writes one row per segment,
with its regime, start, end, beats, mean RR and RMSSD (see [Changes of
regime](https://matcasti.github.io/CardioCurveR/articles/regimes.md)).
`--method` is `pelt` (default), `binseg` or `hmm`; `--min-length` is the
shortest segment in seconds and `--n-regimes` groups the segments.

``` r

cardiocurver("regimes", "exercise.csv", "--method", "hmm", "--digits", "1", "--quiet")
#> "id","source","status","message","n_total","artifact_pct","segment","regime","start","end","duration_s","n_beats","mean_rr","sd_rr","rmssd","mean_hr"
#> "exercise","exercise.csv","ok","",1746,2,"S1","R1",0.8,300,300,381,800,30,30,80
#> "exercise","exercise.csv","ok","",1746,2,"S2","R2",300,400,50,76,700,50,30,90
#> "exercise","exercise.csv","ok","",1746,2,"S3","R4",400,500,200,324,500,50,10,100
#> "exercise","exercise.csv","ok","",1746,2,"S4","R3",500,600,50,89,600,40,20,100
#> "exercise","exercise.csv","ok","",1746,2,"S5","R2",600,1000,600,876,700,40,30,80
```

``` bash
cardiocurver regimes data/ --recursive --method hmm --n-regimes 3 --out regimes.csv
cardiocurver plot exercise.csv --what regimes --out regimes.png
cardiocurver report exercise.csv --regimes hmm --out exercise_report.html
```

### From an ECG

`ecg` finds the R peaks of an ECG file (EDF, EDF+, BDF or text) with the
Pan-Tompkins detector and writes the time and RR interval of each beat
(see [From ECG to RR
intervals](https://matcasti.github.io/CardioCurveR/articles/ecg.md)).
`--channel` picks the lead by name or number; `--fs` gives the sampling
rate of a text file without a time column.

``` r

edf <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
cardiocurver("ecg", edf, "--out", "beats.csv")
head(read.csv("beats.csv"), 4)
#>    time RRi
#> 1 0.500  NA
#> 2 1.372 872
#> 3 2.280 908
#> 4 3.216 936
```

``` bash
cardiocurver ecg holter.edf --channel "ECG II" --out beats.csv
cardiocurver plot holter.edf --what ecg --from 60 --to 75 --out ecg.png
```

Every other command also accepts EDF, BDF and Garmin `.fit` files, so a
folder that mixes ECGs and RR exports goes through `hrv`, `fit` or
`report` as one batch.

### Figures

``` r

cardiocurver("plot", "exercise.csv", "--what", "fit", "--out", "fit.png",
             "--width", "8", "--height", "5")
```

``` bash
cardiocurver plot exercise.csv --what fit --out fit.png --width 8 --height 5
cardiocurver plot rest.csv --what point-process --order 8 --out pp.pdf
```

### Reports

One HTML report per recording, with the quality checks, plots, HRV
tables, an optional model fit and a draft methods paragraph (see
[Reports and
reproducibility](https://matcasti.github.io/CardioCurveR/articles/reports.md)).
With several inputs `--out` is a folder:

``` bash
cardiocurver report exercise.csv --model dual-logistic --title "Participant 01" --out p01.html
cardiocurver report recordings/ --out reports/
```

### The cleaned series

``` bash
cardiocurver clean raw_export.txt --unit s --out clean.csv
```

## Working with many files

When a recording cannot be read or analysed, the others still run; the
failed one gets `status = "error"` and the reason in `message`, and the
exit status is 3 so that scripts notice:

``` r

writeLines("not,a,recording", "broken.csv")
status <- cardio_cli(c("info", ".", "--quiet"))
#> "id","source","status","message","n_total","artifact_pct","beats","duration_s","mean_rr","sd_rr","mean_hr"
#> "beats","./beats.csv","ok","",32,3.125,32,27.876,897.625,38.5393,66.9621
#> "broken","./broken.csv","error","The file holds no data.",,,,,,,
#> "exercise","./exercise.csv","ok","",1746,1.71821,1746,1199.19,683.536,117.403,91.1249
#> "rest","./rest.csv","ok","",374,0,374,298.541,800.296,31.604,75.0888
#> "standing","./standing.csv","ok","",748,3.07487,748,619.858,829.636,117.194,73.7573
status
#> [1] 3
```

| Exit status | Meaning                                                |
|-------------|--------------------------------------------------------|
| 0           | everything worked                                      |
| 1           | the command could not run (wrong option, missing file) |
| 3           | some recordings failed, the others are in the table    |

Tables go to standard output and messages to standard error, so results
can be piped into other tools:

``` bash
cardiocurver hrv data/ --recursive --domains time --quiet | csvlook
cardiocurver hrv data/ --recursive --workers 8 --out hrv.csv
```

A Slurm job array, one recording per task:

``` bash
#SBATCH --array=1-200
f=$(ls data/*.txt | sed -n "${SLURM_ARRAY_TASK_ID}p")
cardiocurver fit "$f" --model dual-logistic --out "results/$(basename "$f" .txt).csv"
```

## Options

| Option | Use |
|----|----|
| `--out <file>` | write to `.csv`, `.tsv` or `.md` (default: CSV to the screen) |
| `--format csv\|tsv\|md` | format when writing to the screen |
| `--unit auto\|ms\|s\|bpm` | unit of the values in the files |
| `--type auto\|rr\|peaks` | RR intervals or R-peak times |
| `--column <name>` | which column holds the data |
| `--time-unit s\|min` | unit of a time column |
| `--no-clean` | skip artifact cleaning |
| `--max-artifacts <share>` | largest share of beats cleaning may correct |
| `--recursive`, `--pattern <regex>` | search subfolders, which files to take |
| `--workers <n>` | recordings processed in parallel |
| `--digits <n>` | significant digits |
| `--channel <name or number>`, `--fs <Hz>` | ECG lead, and sampling rate of a text ECG |
| `--from <s>`, `--to <s>` | time window of `plot --what ecg` |
| `--quiet` | no progress messages |

Options also accept an equals sign: `--window=60`.
