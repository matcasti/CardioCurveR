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
#>                                   rri, psd, ar, fit, hrr, point-process, ecg
#>   report <inputs> --out <html|folder>
#>                                   HTML report (--model none|dual-logistic|hrr)
#>   simulate --model rri|ipfm       Simulated recording (--duration, --seed)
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

### What is in each file

``` r

cardiocurver("info", "rest.csv", "exercise.csv", "--digits", "4", "--quiet")
#> "id","source","status","message","n_total","artifact_pct","beats","duration_s","mean_rr","sd_rr","mean_hr"
#> "rest","rest.csv","ok","",374,0,374,298.5,800.3,31.6,75.09
#> "exercise","exercise.csv","ok","",1727,1.506,1727,1199,691.7,122.4,90.24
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
#> | exercise | ./exercise.csv | ok |  | 1727 | 1200 | 1727 | 0 | 1.51 | 1.64 | 90.2 | TRUE | TRUE | TRUE | TRUE |
#> | rest | ./rest.csv | ok |  | 374 | 299 | 374 | 0 | 0 | 0.881 | 75.1 | FALSE | TRUE | TRUE | FALSE |
```

### Heart rate variability

Every recording in a folder, one row each, time domain only, as a
Markdown table:

``` r

cardiocurver("hrv", ".", "--domains", "time", "--digits", "3", "--format", "md", "--quiet")
#> | id | source | status | message | n_total | artifact_pct | n_beats | mean_rr | median_rr | sdnn | rmssd | sdsd | nn50 | pnn50 | nn20 | pnn20 | cvnn | mean_hr | sd_hr | min_hr | max_hr | hti |
#> |---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
#> | exercise | ./exercise.csv | ok |  | 1727 | 1.51 | 1727 | 692 | 731 | 122 | 31.7 | 31.8 | 198 | 11.5 | 965 | 55.9 | 17.7 | 90.2 | 20.1 | 65.2 | 147 | 21.9 |
#> | rest | ./rest.csv | ok |  | 374 | 0 | 374 | 800 | 799 | 31.6 | 29.6 | 29.7 | 35 | 9.38 | 210 | 56.3 | 3.95 | 75.1 | 2.96 | 68.1 | 82.3 | 9.35 |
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
#> "exercise","exercise.csv","ok","",1727,1.506,"alpha",800.9,2.436,796.1,805.7
#> "exercise","exercise.csv","ok","",1727,1.506,"beta",-380.8,5.354,-391.3,-370.3
#> "exercise","exercise.csv","ok","",1727,1.506,"c",0.847,0.006889,0.8335,0.8605
#> "exercise","exercise.csv","ok","",1727,1.506,"lambda",-2.969,0.1429,-3.249,-2.689
#> "exercise","exercise.csv","ok","",1727,1.506,"phi",-1.998,0.08495,-2.164,-1.831
#> "exercise","exercise.csv","ok","",1727,1.506,"tau",6.008,0.01706,5.975,6.041
#> "exercise","exercise.csv","ok","",1727,1.506,"delta",2.995,0.03371,2.929,3.062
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
#> "exercise","./exercise.csv","ok","",1727,1.5055,1727,1199.21,691.729,122.45,90.2435
#> "rest","./rest.csv","ok","",374,0,374,298.541,800.296,31.604,75.0888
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
