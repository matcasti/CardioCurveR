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
  including the start of the first and the end of the last phase.

- labels:

  Phase names, one fewer than `breaks`.

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object: the selected beats for `window_rri()`, or all beats with an
extra factor column `segment` for `segment_rri()` (beats outside
`breaks` get `NA`).

## Examples

``` r
rr <- as_rri(sim_RRi$RRi_simulated, time = sim_RRi$time, time_unit = "min")
window_rri(rr, from = 0, to = 5)
#> <rri> 501 beats over 5.00 min
#>   RR  : mean 800.1 ms (SD 122.2), range 224-1500 ms
#>   HR  : mean 78.0 bpm
#>  time  RRi
#>  0.00 1312
#>  0.01  788
#>  0.02  878
#>  0.03  804
#>  0.04  806
#>  0.05  886
#>   ... 495 more rows
seg <- segment_rri(rr, breaks = c(0, 5, 10, 20),
                   labels = c("rest", "exercise", "recovery"))
table(seg$segment)
#> 
#>     rest exercise recovery 
#>      500      500     1001 

# Use -Inf and Inf so no beat is left without a phase
seg <- segment_rri(clean_rri(rr), breaks = c(-Inf, 5, 10, Inf),
                   labels = c("rest", "exercise", "recovery"))
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.

# HRV of each phase
hrv_metrics(seg, domains = "time", by = "segment")[, c("segment", "mean_rr", "rmssd")]
#>    segment  mean_rr    rmssd
#> 1     rest 798.2956 61.40000
#> 2 exercise 539.2336 46.52449
#> 3 recovery 694.6887 56.21789

# Colour the phases on the plot
plot(seg) + ggplot2::aes(colour = segment)
```
