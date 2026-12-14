# Select or label time windows of an RR series

`window_rri()` keeps the beats between two times. `segment_rri()` labels
every beat with the protocol phase it belongs to (for instance rest,
exercise and recovery), which can then be used to compute HRV indices
per phase with
[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md).

## Usage

``` r
window_rri(x, from = -Inf, to = Inf)

segment_rri(x, breaks, labels = NULL)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals.

- from, to:

  Start and end of the window, in the time unit of `x`.

- breaks:

  Increasing numeric vector of phase boundaries (time unit of `x`),
  including the start of the first and the end of the last phase, or the
  result of
  [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)
  to cut at the changes it found (the segments then keep their names,
  `S1`, `S2`, ...).

- labels:

  Phase names, one fewer than `breaks`.

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object: the selected beats for `window_rri()`, or all beats with an
extra factor column `segment` for `segment_rri()` (beats outside
`breaks` get `NA`).

## See also

`segment_rri()`,
[`resample_rri()`](https://matcasti.github.io/CardioCurveR/reference/resample_rri.md).

## Examples

``` r
rr <- as_rri(sim_RRi$RRi_simulated, time = sim_RRi$time, time_unit = "min")
window_rri(rr, from = 0, to = 5)
#> <rri> 364 beats over 4.99 min
#>   RR  : mean 825.0 ms (SD 108.7), range 458-1777 ms
#>   HR  : mean 73.7 bpm
#>        time   RRi
#>  0.00000000 848.3
#>  0.01413878 869.1
#>  0.02862318 835.1
#>  0.04254165 785.5
#>  0.05563299 758.0
#>  0.06826688 757.6
#>   ... 358 more rows
seg <- segment_rri(rr, breaks = c(0, 5, 10, 20),
                   labels = c("rest", "exercise", "recovery"))
table(seg$segment)
#> 
#>     rest exercise recovery 
#>      364      559      837 

# Use -Inf and Inf so no beat is left without a phase
seg <- segment_rri(clean_rri(rr), breaks = c(-Inf, 5, 10, Inf),
                   labels = c("rest", "exercise", "recovery"))

# HRV of each phase
hrv_metrics(seg, domains = "time", by = "segment")[, c("segment", "mean_rr", "rmssd")]
#>    segment  mean_rr    rmssd
#> 1     rest 816.2973 38.02305
#> 2 exercise 532.2911 16.52490
#> 3 recovery 708.9366 30.72147

# Colour the phases on the plot
plot(seg) + ggplot2::aes(colour = segment)
```
