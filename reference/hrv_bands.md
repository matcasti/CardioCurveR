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
```
