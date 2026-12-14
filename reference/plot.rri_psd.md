# Plot a power spectral density

Plot a power spectral density

## Usage

``` r
# S3 method for class 'rri_psd'
plot(x, bands = hrv_bands(), log = FALSE, ...)
```

## Arguments

- x:

  An `rri_psd` object from
  [`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md).

- bands:

  Bands to shade, see
  [`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md);
  `NULL` for none.

- log:

  Use a logarithmic power axis.

- ...:

  Unused.

## Value

A `ggplot` object (drawn when printed).

## Examples

``` r
psd <- psd_rri(as_rri(sim_RRi, time_unit = "min"))
plot(psd)
```
