# Heart rate recovery after exercise

Classic indices and the mono-exponential model of the fall in heart rate
after exercise:

## Usage

``` r
fit_hrr(x, end = NULL, window = 300, t30 = c(0, 30))
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals covering the
  end of exercise and the recovery.

- end:

  Time at which exercise ends, in the time unit of `x`. Give it when it
  is known (for example from the test protocol). Otherwise it is
  estimated as the breakpoint of a two-slope regression of RR on time
  within 60 s of the shortest RR, which finds where heart rate stops
  rising (or stays at a plateau) and starts to fall.

- window:

  Length of the recovery used for the exponential fit, in seconds.

- t30:

  Window of the log-linear fit for T30, in seconds after `end`.

## Value

An object of class `hrr_fit` with `indices` (one-row data frame:
`hr_end`, `hrr30`, `hrr60`, `hrr120`, `t30`, `tau`, `hr_inf`,
`r_squared`), `parameters` (estimates of `hr_inf`, `hr_amp` = \\HR_0 -
HR\_\infty\\ and `tau` with standard errors), `data` (time since `end`
in s, heart rate, fitted values) and `end`. Methods: `print`, `summary`,
`coef`, `predict` and `plot`.

## Details

- **HRR30, HRR60 and HRR120**: heart rate at the end of exercise minus
  heart rate 30, 60 and 120 s later (bpm). HRR60 is the index of Cole et
  al. (1999); in their cohort a fall of 12 bpm or less in the first
  minute of an upright recovery predicted mortality.

- **T30**: the negative reciprocal of the slope of the regression of log
  heart rate on time over the first 30 s of recovery (s), the index of
  fast, vagally mediated recovery of Imai et al. (1994).

- **Mono-exponential model**: \$\$HR(t) = HR\_\infty + (HR_0 -
  HR\_\infty) e^{-t/\tau}\$\$ fitted by least squares over the recovery
  window, with time constant \\\tau\\ (s), also from Imai et al. (1994).

Heart rate at a given time is the mean of the beats within 2.5 s of it,
so single beats do not drive the indices. Clean the recording first with
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md).

## References

Imai, K., Sato, H., Hori, M., Kusuoka, H., Ozaki, H., Yokoyama, H.,
Takeda, H., Inoue, M., & Kamada, T. (1994). Vagally mediated heart rate
recovery after exercise is accelerated in athletes but blunted in
patients with chronic heart failure. *Journal of the American College of
Cardiology*, 24(6), 1529-1535.
[doi:10.1016/0735-1097(94)90150-3](https://doi.org/10.1016/0735-1097%2894%2990150-3)

Cole, C. R., Blackstone, E. H., Pashkow, F. J., Snader, C. E., & Lauer,
M. S. (1999). Heart-rate recovery immediately after exercise as a
predictor of mortality. *New England Journal of Medicine*, 341(18),
1351-1357.
[doi:10.1056/NEJM199910283411804](https://doi.org/10.1056/NEJM199910283411804)

## See also

[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
for the whole rest-exercise-recovery curve.

## Examples

``` r
rr <- clean_rri(simulate_rri(seed = 1), max_artifacts = 1)
rec <- fit_hrr(rr, end = 7.5)   # exercise ended at minute 7.5
rec
#> Heart rate recovery
#>   End of exercise : 7.5 min, heart rate 136.5 bpm
#>   HRR30 / HRR60 / HRR120 : 2.6 / 17.3 / 43.6 bpm
#>   T30 (Imai)      : 649.5 s
#>   Exponential fit : tau 100.5 s, asymptote 72.8 bpm, R-squared 0.926
plot(rec)

fit_hrr(rr)$end                 # or let it find the end of exercise
#> [1] 7.169525
```
