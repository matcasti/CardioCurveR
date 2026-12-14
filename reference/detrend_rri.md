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

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
dt <- detrend_rri(rr, lambda = 500)
head(dt)
#> <rri> 6 beats over 4.16 s
#>   RR  : mean 692.4 ms (SD 68.5), range 580-768 ms
#>   HR  : mean 87.4 bpm
#>   Artifacts flagged: 1 (16.7%)
#>   time      RRi RRi_raw artifact    trend
#>  1.312 580.4118    1312     TRUE 799.3213
#>  2.100 670.4080     788    FALSE 799.3251
#>  2.978 760.4045     878    FALSE 799.3286
#>  3.782 686.4019     804    FALSE 799.3312
#>  4.588 688.4003     806    FALSE 799.3328
#>  5.474 768.3998     886    FALSE 799.3333
```
