# Simulate a beat-by-beat RR recording around exercise

Generates a realistic RR-interval series for teaching, examples and
power analyses. The mean follows the dual-logistic model
([`dual_logistic()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic.md))
and the beat-to-beat variability follows the BAND standard-deviation
model, so a recording can be fitted with
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
or
[`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)
and the estimates compared with the truth. Variability mixes a
respiratory oscillation (HF) with a slower, irregular rhythm around
`lf_freq` (an AR(2) resonance in time, like Mayer waves in the LF band),
and a share of beats can be replaced by ectopic or missed beats to
practise cleaning.

## Usage

``` r
simulate_rri(
  duration = 20,
  params = c(alpha = 800, beta = -380, c = 0.85, lambda = -3, phi = -2, tau = 6, delta =
    3),
  sd_params = c(alpha_s = 40, f_s = -0.6, c_s = 1),
  resp_freq = 0.25,
  lf_freq = 0.1,
  hf_share = c(0.6, 0.3),
  artifacts = 0.01,
  seed = NULL
)
```

## Arguments

- duration:

  Length of the recording in minutes (default 20).

- params:

  Named dual-logistic parameters `alpha`, `beta`, `c`, `lambda`, `phi`,
  `tau` and `delta` (time in minutes), as in
  [`dual_logistic()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic.md).

- sd_params:

  Named BAND parameters for the SDNN: `alpha_s` (resting SDNN in ms),
  `f_s` (relative change during exercise, between -1 and 1) and `c_s`
  (share of that change recovered).

- resp_freq:

  Breathing frequency in Hz (default 0.25).

- lf_freq:

  Centre frequency in Hz of the slower rhythm (default 0.1).

- hf_share:

  Share of the variance carried by the respiratory oscillation (HF); the
  rest is carried by the slower rhythm (LF). One value keeps it
  constant; two values, `c(rest, exercise)` (default `c(0.6, 0.3)`), let
  it change with the BAND coupling \\C(t) = D_1(t)\\1 - D_2(t)\\\\,
  which is 0 at rest and after full recovery and close to 1 during
  exercise.

- artifacts:

  Share of beats replaced by artifacts (default 0.01): half are
  premature beats followed by a compensatory pause and half are missed
  beats (two intervals merged).

- seed:

  Optional random seed.

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object with time in minutes, the true mean and SDNN (`RRi_mean`,
`RRi_sd`), a logical `true_artifact` column marking the planted
artifacts, and the true parameters in `attr(x, "truth")`.

## See also

[`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md),
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md),
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
[`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md).

## Examples

``` r
rr <- simulate_rri(seed = 1)
rr
#> <rri> 1727 beats over 19.99 min
#>   RR  : mean 694.9 ms (SD 136.4), range 289-1747 ms
#>   HR  : mean 90.3 bpm
#>        time      RRi RRi_mean RRi_sd true_artifact
#>  0.00000000 803.7622      800     40         FALSE
#>  0.01339604 856.0300      800     40         FALSE
#>  0.02766320 868.8940      800     40         FALSE
#>  0.04214477 823.2111      800     40         FALSE
#>  0.05586495 779.3850      800     40         FALSE
#>  0.06885470 788.9324      800     40         FALSE
#>   ... 1721 more rows
plot(rr)


# Clean it and recover the curve
fit <- estimate_RRi_curve(clean_rri(rr))
rbind(truth = attr(rr, "truth")$params, estimate = coef(fit))
#>             alpha      beta         c    lambda       phi      tau    delta
#> truth    800.0000 -380.0000 0.8500000 -3.000000 -2.000000 6.000000 3.000000
#> estimate 799.0597 -379.7817 0.8524229 -2.995673 -2.015341 5.998274 2.985363
```
