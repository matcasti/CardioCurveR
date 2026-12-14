# Frequency-domain HRV metrics

Integrates the power spectral density of the tachogram (see
[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md))
over the HRV frequency bands.

## Usage

``` r
hrv_frequency(x, method = c("welch", "lomb"), bands = hrv_bands(), ...)
```

## Arguments

- x:

  An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object, a data frame or a numeric vector of RR intervals.

- method:

  `"welch"` (default) or `"lomb"`.

- bands:

  Named list of frequency bands, see
  [`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md).

- ...:

  Further arguments passed to
  [`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md)
  (`fs`, `window`, `overlap`, `detrend`, `f_max`, `n_freq`).

## Value

A one-row data frame with, for each band `b`: `b_power` (ms^2), `b_log`
(natural log of the power), `b_rel` (% of total power) and `b_peak`
(Hz); plus `total_power` (ms^2, from the lowest to the highest band
limit), `lf_nu` and `hf_nu` (normalized units, % of LF + HF) and
`lf_hf`.

## Details

Band power needs recordings long enough to contain several cycles of the
slowest band: at least 1 minute for HF, 2 minutes for LF and much longer
for VLF (Task Force, 1996). Use
[`hrv_windowed()`](https://matcasti.github.io/CardioCurveR/reference/hrv_windowed.md)
for non-stationary recordings.

## References

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
[doi:10.1161/01.CIR.93.5.1043](https://doi.org/10.1161/01.CIR.93.5.1043)

## See also

[`hrv_metrics()`](https://matcasti.github.io/CardioCurveR/reference/hrv_metrics.md),
[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md),
[`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md),
[`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md).

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
hrv_frequency(rr)
#>   vlf_power  vlf_log  vlf_rel    vlf_peak lf_power   lf_log   lf_rel lf_peak
#> 1  395.0653 5.979051 30.19644 0.008333333 251.6168 5.527907 19.23209     0.1
#>   hf_power   hf_log   hf_rel hf_peak total_power    lf_nu    hf_nu     lf_hf
#> 1 635.2626 6.454038 48.55569    0.25    1308.317 28.37103 71.62897 0.3960832
hrv_frequency(rr, method = "lomb")
#>   vlf_power  vlf_log  vlf_rel    vlf_peak lf_power  lf_log   lf_rel   lf_peak
#> 1  1456.182 7.283573 64.12743 0.003764911 249.1262 5.51796 10.97103 0.1034027
#>   hf_power   hf_log  hf_rel   hf_peak total_power    lf_nu    hf_nu     lf_hf
#> 1 562.3977 6.332209 24.7669 0.2528593    2270.763 30.69857 69.30143 0.4429716

# Short recordings: the 5 min at rest
rest <- window_rri(as_rri(sim_RRi, time_unit = "min"), from = 0, to = 5)
hrv_frequency(clean_rri(rest))[, c("lf_nu", "hf_nu", "lf_hf")]
#>      lf_nu    hf_nu    lf_hf
#> 1 29.53375 70.46625 0.419119

# Exercise HF band and shorter Welch windows (passed to psd_rri())
hrv_frequency(rr, bands = hrv_bands(hf = c(0.15, 0.6)), window = 60)
#>   vlf_power vlf_log  vlf_rel   vlf_peak lf_power   lf_log  lf_rel lf_peak
#> 1   118.719 4.77676 11.24649 0.01666667 229.0081 5.433758 21.6944     0.1
#>   hf_power   hf_log   hf_rel hf_peak total_power    lf_nu    hf_nu     lf_hf
#> 1 648.8176 6.475152 61.46379    0.25     1055.61 26.08811 73.91189 0.3529623
```
