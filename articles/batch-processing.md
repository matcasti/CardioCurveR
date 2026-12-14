# Batch processing: many recordings, one table

A study rarely comes as one tidy file. Devices export different layouts,
some in milliseconds, some in seconds, some as heart rate, and one file
is always broken.
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
reads, cleans and analyses every recording and returns **one data
frame**, with one block of rows per recording.

## A study folder with mixed formats

We write seven files: two plain exports in milliseconds, two semicolon
tables in seconds with decimal commas, two tables of time and heart
rate, and one file that holds no data at all.

``` r

dir <- file.path(tempdir(), "study")
dir.create(dir, showWarnings = FALSE)
alpha <- c(760, 790, 820, 860, 880, 900)      # resting RR differs between subjects
recs <- lapply(1:6, function(i) simulate_rri(
  duration = 20, seed = i,
  params = c(alpha = alpha[i], beta = -0.45 * alpha[i], c = 0.85, lambda = -3,
             phi = -2, tau = 6, delta = 3)))

for (i in 1:2)                     # one value per line, in ms
  writeLines(as.character(round(recs[[i]]$RRi)), file.path(dir, sprintf("S%02d.txt", i)))
for (i in 3:4) {                   # seconds, decimal comma, unit in the header
  d <- data.frame(beat = seq_len(nrow(recs[[i]])),
                  rr = format(round(recs[[i]]$RRi / 1000, 3), decimal.mark = ","))
  names(d)[2] <- "RR-interval [s]"
  data.table::fwrite(d, file.path(dir, sprintf("S%02d.csv", i)), sep = ";")
}
for (i in 5:6) {                   # beat times and heart rate
  d <- data.frame(time = round(cumsum(recs[[i]]$RRi) / 1000, 3),
                  HR = round(60000 / recs[[i]]$RRi, 1))
  data.table::fwrite(d, file.path(dir, sprintf("S%02d.csv", i)))
}
writeLines(c("this is", "not data"), file.path(dir, "S07.txt"))

list.files(dir)
#> [1] "S01.txt" "S02.txt" "S03.csv" "S04.csv" "S05.csv" "S06.csv" "S07.txt"
```

Three different first lines, no configuration needed:

``` r

for (f in c("S01.txt", "S03.csv", "S05.csv"))
  cat(f, ":", readLines(file.path(dir, f), n = 2), sep = "  ", fill = TRUE)
#> S01.txt  :  784  777
#> S03.csv  :  beat;RR-interval [s]  1;0,851
#> S05.csv  :  time,HR  0.917,65.4
```

## One call, one table

``` r

res <- rri_batch(dir, hrv_metrics, domains = c("time", "nonlinear"))
res[, c("id", "status", "n_total", "artifact_pct", "mean_rr", "rmssd", "sd1")]
#>    id status n_total artifact_pct  mean_rr    rmssd      sd1
#> 1 S01     ok    1802     1.609323 662.2495 28.57184 20.20893
#> 2 S02     ok    1750     1.542857 681.9169 29.47604 20.84866
#> 3 S03     ok    1682     1.545779 709.6102 30.13975 21.31836
#> 4 S04     ok    1609     1.553760 741.9005 31.13563 22.02307
#> 5 S05     ok    1565     1.533546 762.9351 31.62152 22.36691
#> 6 S06     ok    1524     1.377953 783.3510 32.19120 22.77010
#> 7 S07  error      NA           NA       NA       NA       NA
```

Every file was read in its own format and unit and converted to
milliseconds. The broken file did not stop the run: its row says
`status = "error"` and `message` says why. In a large study, look at
those rows at the end instead of babysitting the run:

``` r

res[res$status == "error", c("id", "source", "message")]
#>    id                        source                            message
#> 7 S07 /tmp/RtmpAJFoSV/study/S07.txt No numeric RR column found in `x`.
```

The bookkeeping columns come first:

| Column | Meaning |
|----|----|
| `id` | File name without extension, or the list name |
| `source` | File path (`NA` for recordings in memory) |
| `status`, `message` | `"ok"` or `"error"`, and the error or warnings |
| `n_total` | Beats in the recording |
| `artifact_pct` | Percentage of beats corrected by [`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md) |

Everything after them is what `fun` returned.

## Joining participant data

Results are keyed by `id`, so merging them with a participants table is
one line:

``` r

participants <- data.frame(id = sprintf("S%02d", 1:6),
                           group = rep(c("control", "trained"), each = 3),
                           age = c(24, 31, 27, 29, 22, 35))
study <- merge(participants, res[res$status == "ok", ], by = "id")
aggregate(cbind(mean_rr, rmssd) ~ group, data = study, FUN = mean)
#>     group  mean_rr    rmssd
#> 1 control 684.5922 29.39587
#> 2 trained 762.7289 31.64945
```

## Every beat of every recording

With `fun = NULL` you get the cleaned beats in long format, ready for
`ggplot2`:

``` r

beats <- rri_batch(dir, fun = NULL)
beats <- subset(beats, status == "ok")
ggplot(beats, aes(time / 60, RRi)) +
  geom_line(colour = cardio_colors()[["signal"]], linewidth = 0.3) +
  geom_point(data = subset(beats, artifact), colour = cardio_colors()[["artifact"]],
             size = 0.9) +
  facet_wrap(~ id, ncol = 3) +
  labs(x = "Time (min)", y = "RR interval (ms)",
       title = "Six recordings, corrected beats in red") +
  theme_cardio()
```

![](batch-processing_files/figure-html/batch-long-1.svg)

## Windows over time

`fun` may return several rows per recording.
[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
gives one row per window, so the batch becomes a time course of every
subject:

``` r

w <- rri_batch(dir, hrv_windowed, window = 120, step = 30)
ggplot(subset(w, status == "ok"), aes(mid / 60, rmssd, colour = id)) +
  geom_line(linewidth = 0.7) +
  labs(x = "Window centre (min)", y = "RMSSD (ms)", colour = NULL,
       title = "RMSSD in 2-minute windows") +
  theme_cardio()
```

![](batch-processing_files/figure-html/batch-windows-1.svg)

## Any function

`fun` can return a one-row data frame, a data frame with several rows, a
named vector or a list of scalars. A dual-logistic fit per subject, with
its parameters and fit quality:

``` r

fits <- rri_batch(dir, fun = function(x) {
  fit <- estimate_RRi_curve(x)
  c(coef(fit), R2 = summary(fit)$R_squared)
}, read_args = list(time_unit = "min"))
fits[fits$status == "ok", c("id", "alpha", "beta", "c", "tau", "delta", "R2")]
#>    id    alpha      beta         c      tau    delta        R2
#> 1 S01 749.2433 -325.5163 0.8788041 5.952029 3.059457 0.9049445
#> 2 S02 768.8063 -337.8628 0.8852815 5.984133 2.969380 0.9122522
#> 3 S03 820.3651 -380.5480 0.8354028 5.982453 3.038916 0.9279479
#> 4 S04 856.0242 -447.7268 0.8691015 6.055561 2.772323 0.9329350
#> 5 S05 859.1417 -381.3637 0.9245860 5.995480 3.167442 0.9395960
#> 6 S06 891.0304 -409.5361 0.8825483 6.017950 3.004037 0.9369817
```

Your own summaries work the same way:

``` r

rri_batch(dir, function(x) c(minutes = diff(range(x$time)) / 60,
                             min_hr = min(60000 / x$RRi),
                             max_hr = max(60000 / x$RRi)))[1:6, -(2:4)]
#>    id n_total artifact_pct  minutes   min_hr   max_hr
#> 1 S01    1802     1.609323 19.97715 70.09346 148.5149
#> 2 S02    1750     1.542857 19.98350 69.36416 141.5094
#> 3 S03    1682     1.545779 19.98305 63.89776 141.5094
#> 4 S04    1609     1.553760 19.98295 63.15789 135.7466
#> 5 S05    1565     1.533546 19.98273 64.00000 128.7000
#> 6 S06    1524     1.377953 19.97793 59.90000 123.5000
```

## Recordings already in memory

A named list of `rri` objects, data frames or numeric vectors works like
a folder. Data that are already clean can skip cleaning:

``` r

s1 <- clean_rri(recs[[1]])
mem <- list(rest = s1[s1$time < 5, ], recovery = s1[s1$time > 12, ])
rri_batch(mem, hrv_metrics, domains = "time", clean = FALSE)[, c("id", "n_beats", "mean_rr", "rmssd")]
#>         id n_beats  mean_rr    rmssd
#> 1     rest     397 749.3333 32.09771
#> 2 recovery     670 711.5959 32.76863
```

## Controlling the run

| Argument | Use it to |
|----|----|
| `pattern`, `recursive` | Choose which files to read, also in sub-folders |
| `read_args` | Pass options to [`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md) that hold for every file, e.g. `list(column = "IBI", unit = "s")` |
| `clean`, `clean_args` | Turn cleaning off, or change its rules, e.g. `list(detect = c("range", "mad"))` |
| `workers` | Process files in parallel |
| `progress` | Show a progress bar in interactive sessions |

``` r

res <- rri_batch("data/", hrv_metrics,
                 pattern = "\\.csv$", recursive = TRUE,
                 read_args = list(column = "RR", unit = "ms"),
                 clean_args = list(detect = c("range", "percent"), percent = 0.25),
                 workers = 4)
```

## Saving the results

The result is a plain data frame. Write it with any tool, for example:

``` r

data.table::fwrite(res, "hrv_results.csv")
write.csv(res, "hrv_results.csv", row.names = FALSE)
```
