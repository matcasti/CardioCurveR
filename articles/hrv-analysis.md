# HRV analysis

``` r

rr <- clean_rri(simulate_rri(seed = 11))
rest <- window_rri(rr, from = 0, to = 5)
```

## All indices in one call

[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md)
returns one row with the time-domain, frequency-domain and nonlinear
indices. Use `domains` to pick what you need.

``` r

m <- hrv_metrics(rest)
t(round(m, 3))
#>                  [,1]
#> n_beats       373.000
#> mean_rr       799.922
#> median_rr     796.503
#> sdnn           38.415
#> rmssd          36.370
#> sdsd           36.419
#> nn50           69.000
#> pnn50          18.548
#> nn20          265.000
#> pnn20          71.237
#> cvnn            4.802
#> mean_hr        75.179
#> sd_hr           3.601
#> min_hr         64.745
#> max_hr         85.317
#> hti            10.657
#> vlf_power      82.303
#> vlf_log         4.410
#> vlf_rel         7.244
#> vlf_peak        0.008
#> lf_power      287.124
#> lf_log          5.660
#> lf_rel         25.271
#> lf_peak         0.100
#> hf_power      745.531
#> hf_log          6.614
#> hf_rel         65.617
#> hf_peak         0.258
#> total_power  1136.190
#> lf_nu          27.804
#> hf_nu          72.196
#> lf_hf           0.385
#> sd1            25.752
#> sd2            47.836
#> sd1_sd2         0.538
#> ellipse_area 3870.119
#> sampen          1.539
#> dfa_alpha1      0.682
#> dfa_alpha2      0.560
```

| Domain | Function | Main indices |
|----|----|----|
| Time | [`hrv_time()`](https://matcasti.github.io/CardioCurveR/reference/hrv_time.md) | mean RR and HR, SDNN, RMSSD, pNN50, pNN20, HRV triangular index |
| Frequency | [`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md) | VLF, LF, HF power (ms², log, relative, peak), LF/HF, normalized units |
| Nonlinear | [`hrv_nonlinear()`](https://matcasti.github.io/CardioCurveR/reference/hrv_nonlinear.md) | SD1, SD2, ellipse area, sample entropy, DFA α1 and α2 |

Band limits follow the [Task Force
(1996)](https://doi.org/10.1161/01.CIR.93.5.1043) and can be changed for
animals, children or controlled breathing with
[`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md):

``` r

hrv_frequency(rest, bands = hrv_bands(hf = c(0.15, 0.5)))[, c("lf_nu", "hf_nu", "lf_hf")]
#>      lf_nu    hf_nu     lf_hf
#> 1 27.68801 72.31199 0.3828965
```

## Spectrum

[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md)
estimates the power spectral density with Welch’s method on the
resampled series (default) or with the Lomb-Scargle periodogram on the
raw beat times (`method = "lomb"`), which needs no interpolation.

``` r

p_welch <- psd_rri(rest)
p_lomb <- psd_rri(rest, method = "lomb")
plot(p_welch)
```

![](hrv-analysis_files/figure-html/unnamed-chunk-5-1.svg)

``` r

plot(p_lomb, log = TRUE) + ggtitle("Lomb-Scargle periodogram (log scale)")
```

![](hrv-analysis_files/figure-html/unnamed-chunk-6-1.svg)

The breathing peak at 0.25 Hz sits in the HF band, as it should for a
person breathing 15 times a minute.

## Poincaré plot

Each beat against the next. SD1 (across the identity line) reflects
short-term variability and SD2 (along it) longer-term variability.

``` r

library(patchwork)
plot_poincare(rest) + ggtitle("Rest") |
  plot_poincare(window_rri(rr, 6, 8)) + ggtitle("Exercise")
```

![](hrv-analysis_files/figure-html/unnamed-chunk-7-1.svg)

## Time-frequency view

Exercise is not stationary, so a single spectrum hides what happens. The
continuous wavelet transform
([`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md),
Morlet, [Torrence & Compo
1998](https://doi.org/10.1175/1520-0477(1998)079%3C0061:APGTWA%3E2.0.CO;2))
shows the power of each frequency over time. The shaded area is the cone
of influence: values there are affected by the edges of the recording.

``` r

w <- cwt_rri(rr)
plot(w)
```

![](hrv-analysis_files/figure-html/unnamed-chunk-8-1.svg)

## Indices for each phase

Mark rest, exercise and recovery with
[`segment_rri()`](https://matcasti.github.io/CardioCurveR/reference/window_rri.md)
and pass `by = "segment"`: one row per phase, in order. Use `-Inf` and
`Inf` as the outer breaks so every beat belongs to a phase.

``` r

phases <- segment_rri(rr, breaks = c(-Inf, 6, 9, Inf),
                      labels = c("rest", "exercise", "recovery"))
hrv_metrics(phases, domains = c("time", "nonlinear"), by = "segment")[
  , c("segment", "n_beats", "mean_rr", "rmssd", "sd1", "dfa_alpha1")]
#>    segment n_beats  mean_rr     rmssd       sd1 dfa_alpha1
#> 1     rest     458 781.8999 34.854294 24.670957  0.6848458
#> 2 exercise     381 470.0472  9.828345  6.958842  1.2167270
#> 3 recovery     907 724.4052 31.930757 22.590310  0.7739705
```

## Indices over time

[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
slides a window over the recording and returns one row per window, ready
to plot. Window and step are in seconds.

``` r

win <- hrv_windowed(rr, window = 60, step = 15, domains = c("time", "nonlinear"))
head(win[, c("start", "mid", "rmssd", "sdnn", "sd1", "dfa_alpha1")])
#>   start  mid    rmssd     sdnn      sd1 dfa_alpha1
#> 1  0.00 0.50 39.94877 40.69760 28.44350  0.7669666
#> 2  0.25 0.75 37.03511 37.78775 26.36223  0.7238502
#> 3  0.50 1.00 35.40731 32.70568 25.20391  0.6044997
#> 4  0.75 1.25 35.80564 29.36187 25.49095  0.3940844
#> 5  1.00 1.50 35.06506 30.28647 24.94982  0.4800789
#> 6  1.25 1.75 34.80856 34.91533 24.76776  0.7869886
```

``` r

long <- rbind(
  data.frame(time = win$mid, value = win$rmssd, index = "RMSSD (ms)"),
  data.frame(time = win$mid, value = win$mean_rr, index = "Mean RR (ms)"),
  data.frame(time = win$mid, value = win$dfa_alpha1, index = "DFA alpha1")
)
ggplot(long, aes(time, value)) +
  annotate("rect", xmin = 6, xmax = 9, ymin = -Inf, ymax = Inf, alpha = 0.12,
           fill = cardio_colors()[["sympathetic"]]) +
  geom_line(colour = cardio_colors()[["fit"]], linewidth = 0.8) +
  facet_wrap(~index, ncol = 1, scales = "free_y") +
  labs(x = "Time (min)", y = NULL,
       title = "One-minute windows every 15 s", subtitle = "Shaded: exercise") +
  theme_cardio()
```

![](hrv-analysis_files/figure-html/unnamed-chunk-11-1.svg)

## Comparing conditions

Because every function returns a data frame, comparing phases or
subjects is a [`rbind()`](https://rdrr.io/r/base/cbind.html) away:

``` r

phase_metrics <- lapply(list(rest = c(0, 5), exercise = c(6, 9), recovery = c(14, 19)),
                        function(w) hrv_metrics(window_rri(rr, w[1], w[2]),
                                                domains = c("time", "nonlinear")))
round(do.call(rbind, phase_metrics)[, c("mean_rr", "rmssd", "sdnn", "sd1", "dfa_alpha1")], 2)
#>          mean_rr rmssd  sdnn   sd1 dfa_alpha1
#> rest      799.92 36.37 38.42 25.75       0.68
#> exercise  470.05  9.83 47.36  6.96       1.22
#> recovery  733.95 33.17 34.06 23.49       0.64
```

## Good practice

- Clean first ([Reading and preparing
  data](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md)),
  and report the share of corrected beats.
- Use segments of at least 2 minutes for HF and 5 minutes for LF power;
  the functions return `NA` for bands the segment is too short to
  resolve.
- Compare indices from segments of the same length.
- For changes over time, prefer
  [`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md),
  the wavelet transform or the BAND model to a single spectrum of a
  non-stationary recording.

## References

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
<https://doi.org/10.1161/01.CIR.93.5.1043>

Shaffer, F., & Ginsberg, J. P. (2017). An overview of heart rate
variability metrics and norms. *Frontiers in Public Health*, 5, 258.
<https://doi.org/10.3389/fpubh.2017.00258>

Welch, P. (1967). The use of fast Fourier transform for the estimation
of power spectra. *IEEE Transactions on Audio and Electroacoustics*,
15(2), 70-73. <https://doi.org/10.1109/TAU.1967.1161901>

Lomb, N. R. (1976). Least-squares frequency analysis of unequally spaced
data. *Astrophysics and Space Science*, 39, 447-462.
<https://doi.org/10.1007/BF00648343>

Torrence, C., & Compo, G. P. (1998). A practical guide to wavelet
analysis. *Bulletin of the American Meteorological Society*, 79(1),
61-78.
<https://doi.org/10.1175/1520-0477(1998)079%3C0061:APGTWA%3E2.0.CO;2>

Brennan, M., Palaniswami, M., & Kamen, P. (2001). Do existing measures
of Poincaré plot geometry reflect nonlinear features of heart rate
variability? *IEEE Transactions on Biomedical Engineering*, 48(11),
1342-1347. <https://doi.org/10.1109/10.959330>

Richman, J. S., & Moorman, J. R. (2000). Physiological time-series
analysis using approximate entropy and sample entropy. *American Journal
of Physiology-Heart and Circulatory Physiology*, 278(6), H2039-H2049.
<https://doi.org/10.1152/ajpheart.2000.278.6.H2039>

Peng, C. K., Havlin, S., Stanley, H. E., & Goldberger, A. L. (1995).
Quantification of scaling exponents and crossover phenomena in
nonstationary heartbeat time series. *Chaos*, 5(1), 82-87.
<https://doi.org/10.1063/1.166141>
