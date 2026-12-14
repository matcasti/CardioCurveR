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
#> n_beats       375.000
#> mean_rr       798.013
#> median_rr     798.681
#> sdnn           39.922
#> rmssd          38.130
#> sdsd           38.181
#> nn50           80.000
#> pnn50          21.390
#> nn20          275.000
#> pnn20          73.529
#> cvnn            5.003
#> mean_hr        75.375
#> sd_hr           3.785
#> min_hr         66.114
#> max_hr         86.076
#> hti            12.931
#> vlf_power      24.110
#> vlf_log         3.183
#> vlf_rel         1.598
#> vlf_peak        0.008
#> lf_power      546.134
#> lf_log          6.303
#> lf_rel         36.196
#> lf_peak         0.100
#> hf_power      912.358
#> hf_log          6.816
#> hf_rel         60.468
#> hf_peak         0.250
#> total_power  1508.818
#> lf_nu          37.445
#> hf_nu          62.555
#> lf_hf           0.599
#> sd1            26.998
#> sd2            49.584
#> sd1_sd2         0.544
#> ellipse_area 4205.585
#> sampen          1.069
#> dfa_alpha1      0.813
#> dfa_alpha2      0.233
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
#> 1 37.40756 62.59244 0.5976371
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
#>    segment n_beats  mean_rr    rmssd       sd1 dfa_alpha1
#> 1     rest     457 782.6602 36.71013 25.983504  0.8785040
#> 2 exercise     373 481.1856 10.90681  7.722581  1.3709435
#> 3 recovery     897 732.8053 34.85372 24.658548  0.8494608
```

## Indices over time

[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
slides a window over the recording and returns one row per window, ready
to plot. Window and step are in seconds.

``` r

win <- hrv_windowed(rr, window = 60, step = 15, domains = c("time", "nonlinear"))
head(win[, c("start", "mid", "rmssd", "sdnn", "sd1", "dfa_alpha1")])
#>   start  mid    rmssd     sdnn      sd1 dfa_alpha1
#> 1  0.00 0.50 39.18843 41.53003 27.89948  0.9402012
#> 2  0.25 0.75 38.51341 41.45758 27.40896  0.8491896
#> 3  0.50 1.00 38.66079 40.16806 27.52117  0.9158399
#> 4  0.75 1.25 39.54119 40.69759 28.12546  0.7640572
#> 5  1.00 1.50 39.14025 40.30469 27.86300  0.8427258
#> 6  1.25 1.75 38.76959 41.20728 27.59140  0.7144370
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
#> rest      798.01 38.13 39.92 27.00       0.81
#> exercise  481.19 10.91 49.08  7.72       1.37
#> recovery  744.37 35.42 38.17 25.07       0.77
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
