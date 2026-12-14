# Simulate RR intervals from the SPARK generative model

Simulates two Ornstein-Uhlenbeck drives exactly on a fine grid,
integrates the pacemaker rate \\\nu_0 - x_p + x_s\\ (floored at
`nu_min`) with threshold jitter, and fires a beat each time the
accumulated phase reaches 1 (IPFM). Optional deterministic profiles
`m_p(t)` and `m_s(t)` add perturbations such as exercise or tilt.

## Usage

``` r
simulate_spark(
  duration_s,
  nu0 = 1.2,
  kp = 1/4,
  ks = 1/150,
  sig2 = 9e-04,
  lp = 2.5,
  lR = 0.02,
  m_p = NULL,
  m_s = NULL,
  h = 0.01,
  seed = NULL,
  nu_min = 0.3
)
```

## Arguments

- duration_s:

  Duration (s).

- nu0:

  Intrinsic rate (Hz).

- kp, ks:

  Clearance rates of the vagal-like and sympathetic-like drives (1/s).

- sig2:

  System variance; the stationary variances are `lp * sig2` and `sig2`.

- lp:

  Stationary variance ratio \\V_p / V_s\\.

- lR:

  Threshold jitter relative to `sig2`.

- m_p, m_s:

  Optional functions of time (s) added to each drive.

- h:

  Grid step (s).

- seed:

  Optional random seed.

- nu_min:

  Floor of the rate (Hz).

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object with `time` (s, beat times), `RRi` (ms) and the true drives at
each beat (`x_p`, `x_s`, Hz). The true parameters are in
`attr(, "truth")`.

## See also

[`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md),
[`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md).

## Examples

``` r
sim <- simulate_spark(120, seed = 42)
sim
#> <rri> 140 beats over 117.57 s
#>   RR  : mean 846.1 ms (SD 31.5), range 776-919 ms
#>   HR  : mean 71.0 bpm
#>      time      RRi          x_p         x_s
#>  1.779617 885.9766  0.006647856 -0.05367207
#>  2.651172 871.5551 -0.001950483 -0.05063642
#>  3.519004 867.8323 -0.006857016 -0.05147022
#>  4.383299 864.2949 -0.019297998 -0.04924362
#>  5.242741 859.4421  0.002247104 -0.04958146
#>  6.097068 854.3262 -0.025455032 -0.04531919
#>   ... 134 more rows

# A faster vagal-like time constant and more noise
sim2 <- simulate_spark(120, kp = 1 / 2, sig2 = 0.002, seed = 1)
summary(sim2$RRi)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   756.3   829.4   857.1   863.5   885.6  1056.5 

# The two latent states behind the RR series
library(ggplot2)
ggplot(sim, aes(time)) +
  geom_line(aes(y = x_p, colour = "vagal-like")) +
  geom_line(aes(y = x_s, colour = "sympathetic-like")) +
  labs(x = "Time (s)", y = "State", colour = NULL) + theme_cardio()
```
