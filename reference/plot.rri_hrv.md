# Plot HRV metrics

Draws the result of
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
or
[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md).
A table from
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
is drawn as one panel per metric, with one point per row (per phase or
group when `by` was used). A table from
[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
is drawn as one line per metric over time.

## Usage

``` r
# S3 method for class 'rri_hrv'
plot(x, metrics = NULL, ...)

# S3 method for class 'rri_hrv_windowed'
plot(x, metrics = NULL, ...)
```

## Arguments

- x:

  A table from
  [`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
  or
  [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md).

- metrics:

  Columns to draw. By default the mean heart rate, RMSSD, SDNN, the
  LF/HF ratio and SD1, those of them that were computed.

- ...:

  Not used.

## Value

A ggplot object.

## See also

[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md),
[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md).

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
phases <- segment_rri(rr, breaks = c(0, 300, 600, Inf),
                      labels = c("rest", "exercise", "recovery"))
plot(hrv_metrics(phases, domains = "time", by = "segment"))


# Over time, in two-minute windows
w <- hrv_windowed(rr, window = 120, step = 60, domains = "time")
plot(w, metrics = c("mean_hr", "rmssd"))
```
