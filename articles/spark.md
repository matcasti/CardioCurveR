# SPARK: fast and slow drives from RR intervals

SPARK treats the sinus node as an integrate-and-fire pacemaker whose
rate is pushed by two hidden drives:

``` math
\nu(t) = \nu_0 - x_p(t) + x_s(t)
```

- $`x_p`$ is **fast** (time constant of seconds) and lowers the rate: a
  *vagal-like* drive;
- $`x_s`$ is **slow** (time constant of minutes) and raises it: a
  *sympathetic-like* drive.

Each drive is an Ornstein-Uhlenbeck process. A beat fires when the
integrated rate reaches 1, so every RR interval is a noisy observation
of the integral of both drives.
[`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md)
reconstructs them with an exact Kalman filter, profiles $`\nu_0`$ and
the variance exactly, and estimates the time constants by maximum a
posteriori.

> The drives are model-based reconstructions from RR intervals alone.
> Report them as *vagal-like* and *sympathetic-like* states, not as
> measurements of vagal or sympathetic activity or tone.

## A recording with known drives

[`simulate_spark()`](https://matcasti.github.io/CardioCurveR/reference/simulate_spark.md)
generates RR intervals from the model itself, so we can compare the
reconstruction with the truth.

``` r

sp <- simulate_spark(600, seed = 1)    # 10 minutes, true tau_p = 4 s, tau_s = 150 s
sp
#> <rri> 726 beats over 597.97 s
#>   RR  : mean 824.8 ms (SD 32.2), range 733-929 ms
#>   HR  : mean 72.9 bpm
#>      time      RRi        x_p         x_s
#>  1.701801 855.1894 0.02190500 0.003369759
#>  2.551034 849.2333 0.02306206 0.006238914
#>  3.404207 853.1723 0.04658174 0.006505521
#>  4.256061 851.8544 0.04428686 0.006496187
#>  5.095496 839.4351 0.01168712 0.005920252
#>  5.925261 829.7651 0.01210199 0.011160233
#>   ... 720 more rows
```

## Fitting

``` r

fit <- fit_spark(sp)
fit
#> <spark_fit> 726 beats, 598.8 s
#>   tau_p (vagal-like)       : 3.76 s
#>   tau_s (sympathetic-like) : 170.8 s
#>   nu0                      : 1.218 Hz (73.1 bpm)
#>   V_p/V_s                  : 1.782
#>   RR jitter                : 2.79 ms
#>   log-likelihood (profiled): 2896.96; start 'default'
summary(fit)
#> SPARK fit (reconstructed vagal-like and sympathetic-like drives)
#> 
#>     parameter  estimate       se    lower     upper             status
#>           nu0   1.21763       NA       NA        NA     profiled (GLS)
#>          sig2   0.00115       NA       NA        NA     profiled (GLS)
#>       kappa_s   0.00586  0.00160  0.00272   0.00900                MAP
#>       kappa_p   0.26584  0.03216  0.20280   0.32888                MAP
#>         tau_s 170.75115 46.73039 79.15959 262.34271            derived
#>         tau_p   3.76163  0.45510  2.86963   4.65362            derived
#>       sigma_s   0.00367       NA       NA        NA           profiled
#>       sigma_p   0.03297       NA       NA        NA derived (spectral)
#>      lambda_P   1.78224       NA       NA        NA    fixed (wavelet)
#>      lambda_R   0.01219  0.00977 -0.00696   0.03134                MAP
#>  jitter_rr_ms   2.78525       NA       NA        NA            derived
#> 
#> Profiled log-likelihood: 2896.96
#> Profiled and fixed parameters are solved exactly and carry no standard error.
```

The compiled filter makes a fit take well under a second for a 10-minute
recording. `engine = "r"` runs the reference R implementation, which
gives the same result and is useful for checking.

## The reconstructed drives

``` r

plot(fit)
```

![](spark_files/figure-html/unnamed-chunk-4-1.svg)

- **Top**: observed RR and the filtered RR with its 95% band.
- **Middle**: the two drives with 95% bands.
- **Bottom**: the trajectory of the state over the stationary energy
  landscape of the model.

Because the data were simulated, we can lay the truth over the estimate:

``` r

st <- spark_states(fit)
truth <- sp[match(round(st$time, 6), round(sp$time, 6)), ]
both <- rbind(
  data.frame(time = st$time, drive = "vagal-like (x_p)", estimate = st$x_p,
             lower = st$x_p_lower, upper = st$x_p_upper, truth = truth$x_p),
  data.frame(time = st$time, drive = "sympathetic-like (x_s)", estimate = st$x_s,
             lower = st$x_s_lower, upper = st$x_s_upper, truth = truth$x_s)
)
ggplot(both, aes(time)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = cardio_colors()[["band"]], alpha = 0.6) +
  geom_line(aes(y = truth), colour = "black", linewidth = 0.4) +
  geom_line(aes(y = estimate), colour = cardio_colors()[["fit"]], linewidth = 0.7) +
  facet_wrap(~drive, ncol = 1, scales = "free_y") +
  labs(x = "Time (s)", y = "Drive (Hz)", title = "Reconstructed (blue, 95% band) and true (black) drives") +
  theme_cardio()
```

![](spark_files/figure-html/unnamed-chunk-5-1.svg)

## Checking the fit

If the model describes the data, the standardized innovations are
independent standard normal.
[`spark_diagnostics()`](https://matcasti.github.io/CardioCurveR/reference/spark_diagnostics.md)
checks this with a Kolmogorov-Smirnov test on the probability-integral
transform and with the partial autocorrelation.

``` r

dg <- spark_diagnostics(fit)
dg$ks
#> 
#>  Asymptotic one-sample Kolmogorov-Smirnov test
#> 
#> data:  U
#> D = 0.02351, p-value = 0.8171
#> alternative hypothesis: two-sided
plot(dg)
```

![](spark_files/figure-html/unnamed-chunk-6-1.svg)

## Exercise and other perturbations

Deterministic profiles can be added to each drive in the simulation, for
example a vagal withdrawal and a slow sympathetic-like rise during
exercise:

``` r

withdrawal <- function(t) -0.25 * (t > 240 & t < 480)
rise <- function(t) 0.2 * pmax(0, pmin(1, (t - 240) / 120)) * (t < 540)
ex <- simulate_spark(780, m_p = withdrawal, m_s = rise, seed = 3)
fit_ex <- fit_spark(ex)
plot(fit_ex, which = c("fit", "drives"))
```

![](spark_files/figure-html/unnamed-chunk-7-1.svg)

## Settings

Priors and filter settings have their own constructors, so they can be
printed, checked and reported:

``` r

spark_priors()
#> SPARK priors
#>   tau_p (vagal-like)       : 3-6 s (log-normal, 95% central)
#>   tau_s (sympathetic-like) : 100-300 s
#>   RR jitter                : 0.5-20 ms
#>   Separation kp/ks         : mode 20 (Beta weight 10)
#>   Spectral partition       : 0.04-0.15-0.4 Hz, crossover 0.1 Hz
```

Narrow or widen the prior on a time constant when your protocol says
something about it, for example with paced breathing:

``` r

fit_spark(x, priors = spark_priors(tau_p_bounds = c(2, 6)))
```

Clean your recording first
([`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)).
Remaining large jumps are down-weighted by the artifact gate in
[`spark_control()`](https://matcasti.github.io/CardioCurveR/reference/spark_control.md).

To try SPARK without installing anything, including live input from a
chest strap, use the [SPARK web
app](https://matcasti.github.io/SPARK-app/).

## References

Castillo-Aguilar, M., Beelders, N., & Núñez-Espinosa, C. (2026). SPARK:
physiology-informed inference of latent cardiac autonomic dynamics from
RR intervals. *bioRxiv* (preprint).
<https://doi.org/10.64898/2026.11.06.764976>

Torrence, C., & Compo, G. P. (1998). A practical guide to wavelet
analysis. *Bulletin of the American Meteorological Society*, 79(1),
61-78.
<https://doi.org/10.1175/1520-0477(1998)079%3C0061:APGTWA%3E2.0.CO;2>
