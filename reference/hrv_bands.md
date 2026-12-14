# Standard HRV frequency bands

Returns the frequency bands recommended by the Task Force of the
European Society of Cardiology and the North American Society of Pacing
and Electrophysiology (1996). Pass a modified copy to the spectral
functions to use other bands (for instance for animals or for exercise).

## Usage

``` r
hrv_bands(
  vlf = c(0.0033, 0.04),
  lf = c(0.04, 0.15),
  hf = c(0.15, 0.4),
  ulf = NULL
)
```

## Arguments

- ulf, vlf, lf, hf:

  Length-2 numeric vectors with the band limits in Hz. Set `ulf = NULL`
  to drop the ultra-low band (the default; it needs 24-h recordings).

## Value

A named list of length-2 numeric vectors.

## References

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043-1065.
[doi:10.1161/01.CIR.93.5.1043](https://doi.org/10.1161/01.CIR.93.5.1043)

## See also

[`hrv_frequency()`](https://matcasti.github.io/CardioCurveR/reference/hrv_frequency.md),
[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md),
[`fit_band()`](https://matcasti.github.io/CardioCurveR/reference/fit_band.md).

## Examples

``` r
hrv_bands()
#> $vlf
#> [1] 0.0033 0.0400
#> 
#> $lf
#> [1] 0.04 0.15
#> 
#> $hf
#> [1] 0.15 0.40
#> 
hrv_bands(hf = c(0.15, 0.6))   # extended HF band, e.g. during exercise
#> $vlf
#> [1] 0.0033 0.0400
#> 
#> $lf
#> [1] 0.04 0.15
#> 
#> $hf
#> [1] 0.15 0.60
#> 

# Add an ultra-low band for 24 h recordings
hrv_bands(ulf = c(0, 0.0033))
#> $ulf
#> [1] 0.0000 0.0033
#> 
#> $vlf
#> [1] 0.0033 0.0400
#> 
#> $lf
#> [1] 0.04 0.15
#> 
#> $hf
#> [1] 0.15 0.40
#> 

# Use them in the spectrum and in the metrics
rr <- clean_rri(as_rri(sim_RRi, time_unit = "min"))
hrv_frequency(rr, bands = hrv_bands(hf = c(0.15, 0.6)))[, c("lf_power", "hf_power")]
#>   lf_power hf_power
#> 1 248.3792 646.8636
```
