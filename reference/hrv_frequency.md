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

## Examples

``` r
rr <- clean_rri(sim_RRi$RRi_simulated)
#> Warning: 13.1% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
hrv_frequency(rr)
#>   vlf_power vlf_log vlf_rel    vlf_peak lf_power   lf_log   lf_rel   lf_peak
#> 1  417.9996 6.03548 21.5632 0.008333333 593.1153 6.385389 30.59683 0.1083333
#>   hf_power   hf_log   hf_rel   hf_peak total_power   lf_nu   hf_nu     lf_hf
#> 1 825.1899 6.715613 42.56878 0.1916667    1938.486 41.8186 58.1814 0.7187622
hrv_frequency(rr, method = "lomb")
#>   vlf_power  vlf_log  vlf_rel   vlf_peak lf_power   lf_log   lf_rel    lf_peak
#> 1   1935.63 7.568188 54.22786 0.00365992  729.606 6.592505 20.44036 0.09745647
#>   hf_power   hf_log  hf_rel   hf_peak total_power    lf_nu    hf_nu     lf_hf
#> 1 893.8407 6.795528 25.0415 0.1746432    3569.438 44.94179 55.05821 0.8162595

# Short recordings: the 5 min at rest
rest <- window_rri(as_rri(sim_RRi, time_unit = "min"), from = 0, to = 5)
hrv_frequency(clean_rri(rest))[, c("lf_nu", "hf_nu", "lf_hf")]
#> Warning: 6.2% of beats were flagged as artifacts (above 5.0%); HRV indices from this recording may be unreliable.
#>      lf_nu    hf_nu     lf_hf
#> 1 26.24246 73.75754 0.3557937

# Exercise HF band and shorter Welch windows (passed to psd_rri())
hrv_frequency(rr, bands = hrv_bands(hf = c(0.15, 0.6)), window = 60)
#>   vlf_power  vlf_log  vlf_rel   vlf_peak lf_power   lf_log   lf_rel lf_peak
#> 1   153.636 5.034586 8.042034 0.01666667 493.3284 6.201175 25.82314     0.1
#>   hf_power   hf_log  hf_rel   hf_peak total_power    lf_nu    hf_nu     lf_hf
#> 1 1075.912 6.980924 56.3183 0.1833333    1910.412 31.43741 68.56259 0.4585214
```
