# Remove slow trends from an RR series

Removes very slow, non-stationary trends before frequency-domain or
nonlinear HRV analysis. The default smoothness-priors method (Tarvainen
et al., 2002) acts as a time-varying high-pass filter and is the
detrending used by most HRV software.

## Usage

``` r
detrend_rri(
  x,
  method = c("smoothness_priors", "polynomial", "loess"),
  lambda = 500,
  degree = 2L,
  span = 0.3
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals.

- method:

  `"smoothness_priors"` (default), `"polynomial"` or `"loess"`.

- lambda:

  Regularization parameter of the smoothness-priors method. The cut-off
  frequency is about `0.189 * fs / sqrt(lambda)`; `lambda = 500`
  corresponds to about 0.035 Hz at 4 Hz (Tarvainen et al., 2002).

- degree:

  Polynomial degree for `method = "polynomial"`.

- span:

  Span for `method = "loess"`.

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object in which `RRi` holds the detrended series with the mean of the
original series added back (so values stay in ms), and a new column
`trend` holds the removed trend.

## Details

The smoothness-priors trend is \\z\_{trend} = (I + \lambda^2 D_2^T
D_2)^{-1} z\\, where \\D_2\\ is the second-order difference matrix. The
system is banded and is solved exactly with a sparse Cholesky
factorization.

## References

Tarvainen, M. P., Ranta-aho, P. O., & Karjalainen, P. A. (2002). An
advanced detrending method with application to HRV analysis. *IEEE
Transactions on Biomedical Engineering*, 49(2), 172-175.
[doi:10.1109/10.979357](https://doi.org/10.1109/10.979357)

## See also

[`resample_rri()`](https://matcasti.github.io/CardioCurveR/reference/resample_rri.md),
[`filter_signal()`](https://matcasti.github.io/CardioCurveR/reference/filter_signal.md),
[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md).

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
dt <- detrend_rri(rr, lambda = 500)
head(dt)
#> <rri> 6 beats over 4.01 s
#>   RR  : mean 667.8 ms (SD 48.6), range 616-728 ms
#>   HR  : mean 90.2 bpm
#>   Artifacts flagged: 0 (0.0%)
#>    time      RRi RRi_raw artifact    trend
#>  0.8483 707.7184   848.3    FALSE 815.6173
#>  1.7174 728.3179   869.1    FALSE 815.8179
#>  2.5525 694.1172   835.1    FALSE 816.0185
#>  3.3380 644.3161   785.5    FALSE 816.2197
#>  4.0960 616.6140   758.0    FALSE 816.4217
#>  4.8536 616.0108   757.6    FALSE 816.6249

# A smaller lambda removes more of the slow trend
plot(detrend_rri(rr, lambda = 50))


# Polynomial and loess trends
head(detrend_rri(rr, method = "polynomial", degree = 3))
#> <rri> 6 beats over 4.01 s
#>   RR  : mean 500.6 ms (SD 45.6), range 452-559 ms
#>   HR  : mean 120.7 bpm
#>   Artifacts flagged: 0 (0.0%)
#>    time      RRi RRi_raw artifact    trend
#>  0.8483 536.2019   848.3    FALSE 987.1338
#>  1.7174 558.5191   869.1    FALSE 985.6167
#>  2.5525 526.0329   835.1    FALSE 984.1028
#>  3.3380 477.9434   785.5    FALSE 982.5923
#>  4.0960 451.9506   758.0    FALSE 981.0851
#>  4.8536 453.0545   757.6    FALSE 979.5812
head(detrend_rri(rr, method = "loess", span = 0.2))
#> <rri> 6 beats over 4.01 s
#>   RR  : mean 659.2 ms (SD 48.0), range 608-719 ms
#>   HR  : mean 91.4 bpm
#>   Artifacts flagged: 0 (0.0%)
#>    time      RRi RRi_raw artifact    trend
#>  0.8483 698.3008   848.3    FALSE 825.0349
#>  1.7174 719.2121   869.1    FALSE 824.9236
#>  2.5525 685.3228   835.1    FALSE 824.8130
#>  3.3380 635.8329   785.5    FALSE 824.7029
#>  4.0960 608.4424   758.0    FALSE 824.5934
#>  4.8536 608.1513   757.6    FALSE 824.4845
```
