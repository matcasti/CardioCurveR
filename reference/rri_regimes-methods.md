# Methods for regime detection results

Methods for regime detection results

## Usage

``` r
# S3 method for class 'rri_regimes'
print(x, ...)

# S3 method for class 'rri_regimes'
summary(object, ...)

# S3 method for class 'rri_regimes'
plot(x, y = c("rr", "hr"), ...)
```

## Arguments

- x, object:

  An `rri_regimes` object from
  [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md).

- ...:

  Not used; a misspelled argument gives a warning.

- y:

  Plot RR intervals (`"rr"`, ms) or heart rate (`"hr"`, bpm).

## Value

[`print()`](https://rdrr.io/r/base/print.html) returns `x` invisibly;
[`summary()`](https://rdrr.io/r/base/summary.html) returns a list with
the settings, segments and regimes;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) returns a
`ggplot` object with the signal, a shaded band per segment coloured by
regime, the level of each segment and dashed lines at the changes.

## Examples

``` r
reg <- detect_regimes(clean_rri(as_rri(sim_RRi, time_unit = "min")), n_regimes = 3)
print(reg)
#> <rri_regimes> PELT, changes in level and variability of RR intervals
#>   8 segment(s), 3 regime(s); 7 change(s) at 5.04, 5.96, 6.54, 8.10, 8.66, 9.16, 9.95 min
#>   Shortest segment 30 s; penalty 106.9 per change (autocorrelation factor 3.57)
#>  segment regime start   end duration_s n_beats mean_rr sd_rr rmssd mean_hr
#>       S1     R1  0.00  5.04      302.7     367   816.1  38.5  37.9    73.7
#>       S2     R2  5.04  5.96       55.2      75   725.2  50.0  29.0    83.1
#>       S3     R3  5.96  6.54       34.7      65   534.6  44.7  13.2   113.0
#>       S4     R3  6.54  8.10       93.6     213   431.8  14.4   7.6   139.1
#>       S5     R3  8.10  8.66       33.3      70   476.2  18.0   9.5   126.2
#>       S6     R3  8.66  9.16       30.0      55   545.8  30.2  14.4   110.3
#>       S7     R2  9.16  9.95       47.3      73   647.6  34.0  23.2    92.9
#>       S8     R2  9.95 19.98      602.4     842   708.8  34.9  30.7    84.9
summary(reg)
#> Regimes: PELT, changes in level and variability of RR intervals
#> 
#> Segments
#>  segment regime start    end duration_s n_beats mean_rr sd_rr  rmssd mean_hr
#>       S1     R1 0.000  5.045     302.69     367   816.1 38.53 37.925   73.68
#>       S2     R2 5.045  5.965      55.21      75   725.2 50.04 29.040   83.13
#>       S3     R3 5.965  6.544      34.75      65   534.6 44.66 13.189  113.00
#>       S4     R3 6.544  8.105      93.62     213   431.8 14.42  7.619  139.11
#>       S5     R3 8.105  8.660      33.33      70   476.2 18.04  9.462  126.19
#>       S6     R3 8.660  9.160      30.02      55   545.8 30.22 14.402  110.25
#>       S7     R2 9.160  9.948      47.27      73   647.6 33.99 23.204   92.90
#>       S8     R2 9.948 19.976     602.43     842   708.8 34.89 30.706   84.85
#> 
#> Regimes
#>  regime n_segments duration_s  share mean_rr sd_rr
#>      R1          1      302.7 0.2524   816.1 38.53
#>      R2          3      704.9 0.5878   705.5 39.91
#>      R3          4      191.7 0.1599   471.6 53.33
plot(reg)

plot(reg, y = "hr") + ggplot2::labs(title = "Exercise test")
```
