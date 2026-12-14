# STATE: leaving and returning to rest

STATE (Systems Theory of cardiac-Autonomic Trajectories and Equilibria)
looks at a recording as a trajectory that leaves its resting regime
during a challenge and may, or may not, come back. Instead of asking
*how much* a signal changed, it asks:

- **How far** did it go? The largest distance from the resting mean,
  $`D_{max}`$.
- **Did it come back?** Recovery is the first entry after the challenge
  into a tolerance band $`\delta`$ around rest that is held for at least
  $`\tau`$ seconds.
- **How long** did that take? $`T_{rec}`$, in seconds after the
  challenge ends. If the signal never settles within the horizon,
  recovery is right-censored instead of being forced to a number.

## Recovery descriptors from a recording

[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)
gives a 20-minute recording with a challenge from minute 5 to minute 9.
We clean it and describe its recovery. Times are in seconds.

``` r

x <- clean_rri(simulate_rri(seed = 4))
rec <- state_recovery(x, rest_end = 300, challenge_end = 540)
rec
#>   rest_mean  rest_sd    delta    D_max returned    T_rec  horizon censored
#> 1  796.9414 38.51442 126.7327 404.6376     TRUE 51.90925 659.3347    FALSE
```

``` r

plot(rec)
```

![](state_files/figure-html/state-recovery-1.svg)

The shaded area is the challenge, the dashed line is the tolerance
$`\delta`$ and the vertical line marks recovery. By default $`\delta`$
is the 99.9% quantile of the distance under a Gaussian fitted to rest,
because a few minutes of rest cannot support an extreme empirical
quantile.

Choose `delta`, `tau`, `horizon` and `q` before looking at the outcome.
Their effect is easy to show:

``` r

grid <- expand.grid(tau = c(2, 5, 15), q = c(0.99, 0.999))
grid$T_rec <- mapply(function(tau, q)
  state_recovery(x, rest_end = 300, challenge_end = 540, tau = tau, q = q)$T_rec,
  grid$tau, grid$q)
grid
#>   tau     q     T_rec
#> 1   2 0.990  44.24337
#> 2   5 0.990  71.63945
#> 3  15 0.990 139.52883
#> 4   2 0.999  28.09221
#> 5   5 0.999  51.90925
#> 6  15 0.999 119.41386
```

[`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md)
also takes a numeric vector with `time`, a data frame, or a `spark_fit`.
With a SPARK fit, the signal is the distance of the reconstructed drives
from their origin, so recovery is judged on the latent state rather than
on the RR intervals.

## The stability landscape

The latent model has a resting coordinate $`S`$ with a cubic drift

``` math
\frac{dS}{dt} = -k_S\, S\,(S - a)\,(S - b) + u(t) + \sigma\,\xi(t)
```

with roots at rest ($`S = 0`$), at a saddle ($`S = a`$) and at a stress
state ($`S = b`$). This is **System B**, which is bistable. **System A**
keeps only the linear part, $`-\lambda S`$ with $`\lambda = k_S\,a\,b`$,
so it has a single resting state. The potential $`U(S)`$ is the
landscape the state rolls on:

``` r

p <- state_params()
ls <- state_landscape(p)
forcing <- c(0, 0.03, 0.06)
land <- do.call(rbind, lapply(forcing, function(u)
  data.frame(S = ls$S, U = ls$potential - u * ls$S, forcing = u)))

ggplot(land, aes(S, U, colour = factor(forcing))) +
  geom_line(linewidth = 0.9) +
  geom_vline(xintercept = c(0, p$a, p$b), linetype = 3, colour = "grey55") +
  annotate("text", x = c(0, p$a, p$b), y = 0.072, label = c("rest", "saddle", "stress"),
           size = 3.4, colour = "grey30") +
  scale_colour_manual(values = unname(cardio_colors()[c("fit", "lf", "sympathetic")]),
                      name = "Constant forcing") +
  coord_cartesian(ylim = c(-0.08, 0.075)) +
  labs(title = "Stability landscape of System B", x = "Resting coordinate S",
       y = "Potential U(S)") +
  theme_cardio()
```

![](state_files/figure-html/landscape-1.svg)

A constant push tilts the landscape. Past a critical value the resting
valley disappears and the state slides to the stress state.
[`state_exact()`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md)
gives that value and other closed-form results:

``` r

ex <- state_exact(p)
str(ex[c("lambda_rest", "critical_forcing", "mfpt", "delta")])
#> List of 4
#>  $ lambda_rest     : num 0.274
#>  $ critical_forcing: num 0.0316
#>  $ mfpt            : num 217
#>  $ delta           : num 151
```

- `lambda_rest`: the rate at which rest pulls the state back.
- `critical_forcing`: the constant push that removes the resting valley
  (about 0.032 here, between the orange and the red curve above).
- `mfpt`: mean time to reach the saddle by noise alone, starting at
  rest.
- `delta`: the a priori tolerance, in reporting units.

## Two systems, the same challenge

[`simulate_state()`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md)
gives both systems the same pulse and the same noise.

``` r

sim <- simulate_state(n = 200, seed = 1)
plot(sim)
```

![](state_files/figure-html/state-sim-1.svg)

Both leave rest in the same way. After the pulse, System A returns and
System B stays in the stress state. The per-replicate descriptors make
the difference explicit:

``` r

s <- summary(sim)
head(s)
#>   system replicate    bl_sd    bl_ac1    D_max returned T_rec transitioned
#> 1      A         1 23.58473 0.9843636 719.2283     TRUE  5.00        FALSE
#> 2      A         2 18.88390 0.9754421 658.4760     TRUE  5.02        FALSE
#> 3      A         3 19.19452 0.9755065 688.1015     TRUE  6.24        FALSE
#> 4      A         4 19.30112 0.9760204 734.7527     TRUE  5.36        FALSE
#> 5      A         5 23.13253 0.9838747 752.3837     TRUE  6.78        FALSE
#> 6      A         6 19.51718 0.9771268 728.5726     TRUE  6.58        FALSE
aggregate(cbind(returned, transitioned, T_rec) ~ system, data = s,
          FUN = function(v) mean(v, na.rm = TRUE), na.action = na.pass)
#>   system returned transitioned   T_rec
#> 1      A    1.000         0.00  6.3601
#> 2      B    0.065         0.91 53.6837
```

The resting statistics (`bl_sd`, `bl_ac1`) differ far less between the
systems than their outcomes do, so rest alone says little about which
system you are looking at; the response to a challenge says much more.

## Reference

Castillo-Aguilar, M., Mabe-Castro, D., & Núñez-Espinosa, C. (2026). A
systems theory of cardiac-autonomic trajectories and equilibria.
*bioRxiv* (preprint). <https://doi.org/10.64898/2026.11.02.763675>
