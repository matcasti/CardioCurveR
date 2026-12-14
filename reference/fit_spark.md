# Fit the SPARK phase-domain model of autonomic dynamics

SPARK reconstructs two latent drives of heart rate from the RR series: a
fast, vagal-like drive \\x_p\\ and a slow, sympathetic-like drive
\\x_s\\, both Ornstein-Uhlenbeck processes, observed through an integral
pulse frequency modulation (IPFM) model of the sinoatrial node. The
drives are model-conditional reconstructions from RR intervals alone,
not measurements of nerve activity.

## Usage

``` r
fit_spark(
  x,
  priors = spark_priors(),
  control = spark_control(),
  engine = c("cpp", "r"),
  verbose = FALSE
)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals (ms or s; see
  [`as_rri()`](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)).
  Clean the series first; remaining artifacts are down-weighted by the
  artifact gate (see
  [`spark_control()`](https://matcasti.github.io/CardioCurveR/reference/spark_control.md)).

- priors:

  A
  [`spark_priors()`](https://matcasti.github.io/CardioCurveR/reference/spark_priors.md)
  object.

- control:

  A
  [`spark_control()`](https://matcasti.github.io/CardioCurveR/reference/spark_control.md)
  object.

- engine:

  `"cpp"` (default) evaluates the likelihood with the compiled filter;
  `"r"` uses the R reference filter (slower, same result).

- verbose:

  Print progress.

## Value

An object of class `spark_fit` with the fitted series (`time`, `dy` in
s), the parameters (`params`), the filtered states, the implied RR, the
innovations and the settings. Methods:
[`print()`](https://rdrr.io/r/base/print.html),
[`summary()`](https://rdrr.io/r/base/summary.html) (table with
delta-method standard errors),
[`coef()`](https://rdrr.io/r/stats/coef.html),
[`plot()`](https://rdrr.io/r/graphics/plot.default.html), and
[`spark_states()`](https://matcasti.github.io/CardioCurveR/reference/spark_states.md),
[`spark_diagnostics()`](https://matcasti.github.io/CardioCurveR/reference/spark_diagnostics.md).

## Details

**Model.** The instantaneous rate of the pacemaker is \\\nu(t) = \nu_0 -
x_p(t) + x_s(t)\\, with \\dx_i = -k_i x_i\\dt + \sqrt{2 k_i V_i
\sigma^2}\\ dW_i\\ and \\V_s = 1\\. A beat fires when the integrated
rate reaches 1, so each RR interval observes the integral of the drives.
The phase observation \\H = (0, 0, -1, 1)\\ enters a Kalman filter with
exact OU transition and covariance blocks, and threshold jitter with
variance \\\lambda_R \sigma^2\\ \Delta t\\.

**Estimation.** Two Kalman recursions share one gain, so \\\nu_0\\ is
profiled exactly by generalized least squares and \\\sigma^2\\ by its
concentrated maximum likelihood estimate. The ratio \\\lambda_P = V_p /
V_s\\ is fixed beforehand from the logistic partition of the wavelet
energy of heart rate. The remaining parameters \\(k_s, k_p, \lambda_R)\\
are found by maximum a posteriori with BFGS in prior-whitened
coordinates from three starts (default, noise-free, noisy), keeping the
lowest objective. Priors: log-normal on \\\tau_p = 1/k_p\\, \\\tau_s =
1/k_s\\ and the RR timing jitter, and Beta on the separation \\U =
(k_p - k_s)/(k_p + k_s)\\. Large relative RR jumps inflate the jitter
variance (artifact gate).

**Wavelet.** The spectral anchor uses the package's own Morlet transform
([`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md),
Torrence & Compo, 1998) instead of the `biwavelet` package of the
original engine; scales and the cone of influence follow the same
definitions, so \\\lambda_P\\ can differ only slightly.

Report the drives as *vagal-like* and *sympathetic-like* reconstructed
states, not as vagal or sympathetic activity or tone.

## References

Castillo-Aguilar, M., Beelders, N., & Núñez-Espinosa, C. (2026). SPARK:
physiology-informed inference of latent cardiac autonomic dynamics from
RR intervals. *bioRxiv* (preprint).
[doi:10.64898/2026.11.06.764976](https://doi.org/10.64898/2026.11.06.764976)

Torrence, C., & Compo, G. P. (1998). A practical guide to wavelet
analysis. *Bulletin of the American Meteorological Society*, 79(1),
61-78.
[doi:10.1175/1520-0477(1998)079\<0061:APGTWA\>2.0.CO;2](https://doi.org/10.1175/1520-0477%281998%29079%3C0061%3AAPGTWA%3E2.0.CO%3B2)

## See also

[`simulate_spark()`](https://matcasti.github.io/CardioCurveR/reference/simulate_spark.md),
[`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md).

## Examples

``` r
# \donttest{
sim <- simulate_spark(300, seed = 1)
fit <- fit_spark(sim)
fit
#> <spark_fit> 347 beats, 298.4 s
#>   tau_p (vagal-like)       : 4.36 s
#>   tau_s (sympathetic-like) : 167.1 s
#>   nu0                      : 1.165 Hz (69.9 bpm)
#>   V_p/V_s                  : 1.654
#>   RR jitter                : 1.78 ms
#>   log-likelihood (profiled): 1381.48; start 'default'
summary(fit)
#> SPARK fit (reconstructed vagal-like and sympathetic-like drives)
#> 
#>     parameter  estimate       se    lower     upper             status
#>           nu0   1.16491       NA       NA        NA     profiled (GLS)
#>          sig2   0.00131       NA       NA        NA     profiled (GLS)
#>       kappa_s   0.00599  0.00165  0.00275   0.00922                MAP
#>       kappa_p   0.22959  0.03091  0.16901   0.29018                MAP
#>         tau_s 167.06727 46.05352 76.80238 257.33216            derived
#>         tau_p   4.35553  0.58639  3.20621   5.50485            derived
#>       sigma_s   0.00396       NA       NA        NA           profiled
#>       sigma_p   0.03158       NA       NA        NA derived (spectral)
#>      lambda_P   1.65375       NA       NA        NA    fixed (wavelet)
#>      lambda_R   0.00384  0.00482 -0.00561   0.01329                MAP
#>  jitter_rr_ms   1.78291       NA       NA        NA            derived
#> 
#> Profiled log-likelihood: 1381.48
#> Profiled and fixed parameters are solved exactly and carry no standard error.
plot(fit)

# }
```
