# Simulate a beat-by-beat RR recording around exercise

Generates a realistic RR-interval series for teaching, examples and
power analyses. The mean follows the dual-logistic model
([`dual_logistic()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic.md))
and the beat-to-beat variability follows the BAND standard-deviation
model, so a recording can be fitted with
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
or
[`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md)
and the estimates compared with the truth. A share of beats can be
replaced by ectopic or missed beats to practise cleaning.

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
  seed = NULL,
  engine = c("spark", "gaussian"),
  spark = list()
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
  rest is carried by the slower rhythms (LF and below). One value keeps
  it constant; two values, `c(rest, exercise)` (default `c(0.6, 0.3)`),
  let it change with the BAND coupling \\C(t) = D_1(t)\\1 - D_2(t)\\\\,
  which is 0 at rest and after full recovery and close to 1 during
  exercise.

- artifacts:

  Share of beats replaced by artifacts (default 0.01): half are
  premature beats followed by a compensatory pause and half are missed
  beats (two intervals merged).

- seed:

  Optional random seed.

- engine:

  `"spark"` (default) to generate the beats with the SPARK model, or
  `"gaussian"` for the earlier generator.

- spark:

  Settings of the SPARK engine: a list with any of `vagal` (resting
  vagal brake on the rate, Hz, default 0.4), `kp` and `ks` (clearance
  rates of the vagal-like and sympathetic-like noise, 1/s, defaults 1/4
  and 1/150), `lR` (threshold jitter, default 0.02) and `h` (integration
  step in seconds, default 0.02).

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object with time in minutes, the true mean and SDNN (`RRi_mean`,
`RRi_sd`), a logical `true_artifact` column marking the planted
artifacts and, with the SPARK engine, the vagal-like and
sympathetic-like drives at each beat (`x_p`, `x_s`, Hz). The true
parameters are in `attr(x, "truth")`.

## Details

By default (`engine = "spark"`) the beats come from the SPARK generative
model
([`simulate_spark()`](https://matcasti.github.io/CardioCurveR/reference/simulate_spark.md)):
a pacemaker integrates its rate \\\nu_0 - x_p(t) + x_s(t)\\ and fires
each time the accumulated phase reaches 1 (integral pulse frequency
modulation). The vagal-like drive \\x_p\\ carries the resting vagal
brake, its withdrawal during exercise and the respiratory sinus
arrhythmia, with a breathing rate that drifts slowly; the
sympathetic-like drive \\x_s\\ carries the rise in rate once vagal
withdrawal is spent and a slower rhythm around `lf_freq` (like Mayer
waves). Each drive also has its own Ornstein-Uhlenbeck noise. The beat
times are produced by this mechanism rather than added to a smooth
curve, so the series behaves like a real recording. The drives at each
beat are returned (`x_p`, `x_s`, in Hz). `engine = "gaussian"` keeps the
earlier generator, which adds a respiratory sine and an AR(2) rhythm
directly to the RR intervals.

## See also

[`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md),
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md),
[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md),
[`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md),
[`simulate_spark()`](https://matcasti.github.io/CardioCurveR/reference/simulate_spark.md)
for resting SPARK recordings, and
[sim_RRi](https://matcasti.github.io/CardioCurveR/reference/sim_RRi.md)
and
[sim_cohort](https://matcasti.github.io/CardioCurveR/reference/sim_cohort.md)
for ready-made datasets.

## Examples

``` r
rr <- simulate_rri(seed = 1)
rr
#> <rri> 1730 beats over 19.98 min
#>   RR  : mean 693.2 ms (SD 134.7), range 258-1683 ms
#>   HR  : mean 90.4 bpm
#>        time      RRi RRi_mean RRi_sd true_artifact       x_p          x_s
#>  0.00000000 825.6383      800     40         FALSE 0.4328445  0.019640831
#>  0.01376064 813.0405      800     40         FALSE 0.4411992  0.004321906
#>  0.02731131 767.2658      800     40         FALSE 0.3736520 -0.002057555
#>  0.04009908 759.6140      800     40         FALSE 0.3277480 -0.002532190
#>  0.05275931 788.9517      800     40         FALSE 0.3557160  0.003013275
#>  0.06590851 822.9774      800     40         FALSE 0.4381278  0.011615752
#>   ... 1724 more rows
plot(rr)


# Clean it and recover the curve
fit <- estimate_RRi_curve(clean_rri(rr))
rbind(truth = attr(rr, "truth")$params, estimate = coef(fit))
#>             alpha      beta         c    lambda       phi      tau    delta
#> truth    800.0000 -380.0000 0.8500000 -3.000000 -2.000000 6.000000 3.000000
#> estimate 789.5485 -364.0033 0.8752946 -2.943249 -2.262964 5.945884 3.052286

# The two autonomic drives that produced the beats
library(ggplot2)
ggplot(rr, aes(time)) +
  geom_line(aes(y = x_p, colour = "vagal-like")) +
  geom_line(aes(y = x_s, colour = "sympathetic-like")) +
  labs(x = "Time (min)", y = "Drive (Hz)", colour = NULL) + theme_cardio()


# A fitter participant: more vagal tone, a larger drop and a faster recovery
fitter <- simulate_rri(params = c(alpha = 950, beta = -500, c = 0.95, lambda = -3,
                                  phi = -3, tau = 6, delta = 3),
                       spark = list(vagal = 0.6), seed = 2)
plot(fitter)

```
