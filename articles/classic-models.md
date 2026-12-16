# Classic models of RR intervals

Beside the dual-logistic, BAND, SPARK and STATE models, CardioCurveR
includes four models that most of the RR literature builds on. They are
useful as references, to compare new results with older studies, and to
test methods on signals with known content.

| Model | Function | What it gives | Reference |
|----|----|----|----|
| Heart rate recovery | [`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md) | HRR30/60/120, T30, exponential time constant | Imai et al. (1994); Cole et al. (1999) |
| Autoregressive spectrum | [`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md) | Smooth spectrum, band powers, spectral poles | Pagani et al. (1986); Task Force (1996) |
| IPFM pacemaker | [`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md) | RR series with a known autonomic modulation | Mateo & Laguna (2000) |
| Inverse Gaussian point process | [`fit_pointprocess()`](https://matcasti.github.io/CardioCurveR/reference/fit_pointprocess.md) | Beat-by-beat mean and SD of RR and heart rate | Barbieri et al. (2005) |

## Heart rate recovery

How fast heart rate falls after exercise is one of the most used
autonomic markers.
[`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md)
reports the drop at 30, 60 and 120 s (HRR60 below 12 bpm predicted
mortality in Cole et al., 1999), Imai’s T30 (the negative reciprocal of
the slope of log heart rate over the first 30 s, a vagal marker) and the
time constant of a mono-exponential fit
$`HR(t) = HR_\infty + A\,e^{-t/\tau}`$.

``` r

rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
rec <- fit_hrr(rr, end = 7.5)   # the protocol stopped the load at minute 7.5
rec
#> Heart rate recovery
#>   End of exercise : 7.5 min, heart rate 134.8 bpm
#>   HRR30 / HRR60 / HRR120 : 5.7 / 16.7 / 44.6 bpm
#>   T30 (Imai)      : 814.7 s
#>   Exponential fit : tau 98.6 s, asymptote 72.8 bpm, R-squared 0.929
plot(rec)
```

![](classic-models_files/figure-html/unnamed-chunk-2-1.svg)

When the end of exercise is not known,
[`fit_hrr()`](https://matcasti.github.io/CardioCurveR/reference/fit_hrr.md)
estimates it as the breakpoint where heart rate stops rising, or leaves
its plateau, and starts to fall. The red dots mark the heart rate at the
end and 60 s later.

## Autoregressive spectrum

The parametric alternative to the Welch periodogram: an autoregressive
model of the resampled series, with the order chosen by AIC. Its
spectrum is smooth even in short windows, and each oscillation appears
as a pair of poles near the unit circle, whose angle gives the
frequency.

``` r

ipfm <- simulate_ipfm(duration = 300, seed = 1)
ar <- psd_ar(ipfm)
ar
#> <rri_ar> autoregressive spectrum, order 19 (chosen by AIC)
#>   Poles in the HRV bands:
#>  band  freq modulus
#>    LF 0.099   0.996
#>    HF 0.251   0.996
#>   LF 512 ms^2, HF 413 ms^2, LF/HF 1.24
plot(ar)
```

![](classic-models_files/figure-html/unnamed-chunk-3-1.svg)

``` r

summary(ar)
#>   band      power       peak    relative normalised
#> 1  VLF   3.484617 0.03913894 0.003750378         NA
#> 2   LF 512.423421 0.09882583 0.551504356  0.5535805
#> 3   HF 413.229540 0.25146771 0.444745266  0.4464195
```

## The IPFM pacemaker

In the integral pulse frequency modulation model a pacemaker integrates
$`1 + m(t)`$ and fires when the integral reaches the mean interval
$`T`$, where $`m(t)`$ stands for the net autonomic input.
[`simulate_ipfm()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ipfm.md)
builds $`m(t)`$ from LF and HF sine waves plus any function you give,
which makes it the natural test bench for spectral methods: here the
modulation becomes sympathetic-like after 200 s and the RR series
shortens.

``` r

shift <- simulate_ipfm(duration = 400, seed = 2,
                       modulation = function(t) ifelse(t > 200, 0.15, 0))
plot(shift)
```

![](classic-models_files/figure-html/unnamed-chunk-4-1.svg)

## The point-process model

Barbieri et al. (2005) treat each beat as the first passage time of an
integrate-and-fire pacemaker, so each RR interval follows an inverse
Gaussian distribution whose mean depends on the previous intervals. The
fit gives heart rate and its variability at every beat, and the
Kolmogorov-Smirnov plot of the rescaled times shows whether the model
describes the data: the curve should stay between the dashed bounds.

``` r

pp <- fit_pointprocess(ipfm, order = 8)
pp
#> Inverse Gaussian point-process model (order 8, whole record)
#>   Beats           : 366
#>   Mean RR         : 800.7 ms (instantaneous SD 11.9 ms)
#>   Mean heart rate : 75.1 bpm (instantaneous SD 1.11 bpm)
#>   KS statistic    : 0.023 (95% bound 0.071) -> good fit
plot(pp)
```

![](classic-models_files/figure-html/unnamed-chunk-5-1.svg)

With a sliding window the parameters are re-estimated over time, so the
instantaneous indices follow changes of state.

``` r

plot(fit_pointprocess(shift, order = 4, window = 90, step = 10))
```

![](classic-models_files/figure-html/unnamed-chunk-6-1.svg)

## Tables for papers and model comparison

Every model in the package, these four and the dual-logistic, BAND and
SPARK, returns its parameters in one format with
[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md).
[`fit_table()`](https://matcasti.github.io/CardioCurveR/reference/fit_table.md)
puts several fits side by side as “estimate \[95% CI\]”, or in Markdown
for a report.

``` r

fits <- list(`Participant 1` = estimate_RRi_curve(clean_rri(simulate_rri(seed = 1))),
             `Participant 2` = estimate_RRi_curve(clean_rri(simulate_rri(seed = 2))))
fit_table(fits)
#>     term        Participant 1        Participant 2
#> 1  alpha       790 [786, 793]       779 [775, 782]
#> 2   beta    -364 [-371, -356]    -362 [-371, -353]
#> 3      c 0.875 [0.863, 0.888] 0.883 [0.871, 0.895]
#> 4 lambda -2.95 [-3.17, -2.72] -2.86 [-3.07, -2.65]
#> 5    phi -2.26 [-2.44, -2.08]    -2 [-2.17, -1.82]
#> 6    tau    5.95 [5.92, 5.97]       5.97 [5.95, 6]
#> 7  delta        3.05 [3, 3.1]    2.97 [2.92, 3.03]
```

``` r

cat(fit_table(fits, format = "markdown", terms = c("alpha", "beta", "c", "tau")), sep = "\n")
```

| Parameter | Participant 1          | Participant 2          |
|-----------|------------------------|------------------------|
| alpha     | 790 \[786, 793\]       | 779 \[775, 782\]       |
| beta      | -364 \[-371, -356\]    | -362 \[-371, -353\]    |
| c         | 0.875 \[0.863, 0.888\] | 0.883 \[0.871, 0.895\] |
| tau       | 5.95 \[5.92, 5.97\]    | 5.97 \[5.95, 6\]       |

Values are estimate \[95% CI\].

`format = "long"` gives the unformatted numbers, one row per fit and
parameter, ready for a group comparison with your own model (for example
a mixed model with `lme4`).

[`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md)
ranks models fitted to the same data by AIC, with Akaike weights. To
compare point-process models of different order, give them the same
`burn_in`, so that they use the same beats.

``` r

compare_fits(order_2 = fit_pointprocess(ipfm, order = 2, burn_in = 8),
             order_4 = fit_pointprocess(ipfm, order = 4, burn_in = 8),
             order_8 = fit_pointprocess(ipfm, order = 8, burn_in = 8))
#>     model nobs df    logLik       AIC       BIC delta_AIC       weight     rmse
#> 1 order_8  366 10 1102.9924 -2185.985 -2146.958    0.0000 1.000000e+00 11.91777
#> 2 order_4  366  6  885.0973 -1758.195 -1734.779  427.7903 1.277989e-93 21.53072
#> 3 order_2  366  4  876.6550 -1745.310 -1729.700  440.6747 2.035642e-96 22.04279
```

## References

- Barbieri, R., Matten, E. C., Alabi, A. A., & Brown, E. N. (2005). A
  point-process model of human heartbeat intervals: new definitions of
  heart rate and heart rate variability. *American Journal of
  Physiology. Heart and Circulatory Physiology*, 288(1), H424-H435.
  [doi:10.1152/ajpheart.00482.2003](https://doi.org/10.1152/ajpheart.00482.2003)
- Burnham, K. P., & Anderson, D. R. (2004). Multimodel inference:
  understanding AIC and BIC in model selection. *Sociological Methods &
  Research*, 33(2), 261-304.
  [doi:10.1177/0049124104268644](https://doi.org/10.1177/0049124104268644)
- Cole, C. R., Blackstone, E. H., Pashkow, F. J., Snader, C. E., &
  Lauer, M. S. (1999). Heart-rate recovery immediately after exercise as
  a predictor of mortality. *New England Journal of Medicine*, 341(18),
  1351-1357.
  [doi:10.1056/NEJM199910283411804](https://doi.org/10.1056/NEJM199910283411804)
- Imai, K., Sato, H., Hori, M., Kusuoka, H., Ozaki, H., Yokoyama, H.,
  Takeda, H., Inoue, M., & Kamada, T. (1994). Vagally mediated heart
  rate recovery after exercise is accelerated in athletes but blunted in
  patients with chronic heart failure. *Journal of the American College
  of Cardiology*, 24(6), 1529-1535.
  [doi:10.1016/0735-1097(94)90150-3](https://doi.org/10.1016/0735-1097(94)90150-3)
- Mateo, J., & Laguna, P. (2000). Improved heart rate variability signal
  analysis from the beat occurrence times according to the IPFM model.
  *IEEE Transactions on Biomedical Engineering*, 47(8), 985-996.
  [doi:10.1109/10.855925](https://doi.org/10.1109/10.855925)
- Pagani, M., Lombardi, F., Guzzetti, S., et al. (1986). Power spectral
  analysis of heart rate and arterial pressure variabilities as a marker
  of sympatho-vagal interaction in man and conscious dog. *Circulation
  Research*, 59(2), 178-193.
  [doi:10.1161/01.RES.59.2.178](https://doi.org/10.1161/01.RES.59.2.178)
- Task Force of the European Society of Cardiology and the North
  American Society of Pacing and Electrophysiology (1996). Heart rate
  variability: standards of measurement, physiological interpretation
  and clinical use. *Circulation*, 93(5), 1043-1065.
  [doi:10.1161/01.CIR.93.5.1043](https://doi.org/10.1161/01.CIR.93.5.1043)
