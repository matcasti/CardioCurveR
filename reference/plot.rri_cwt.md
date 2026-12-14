# Plot a wavelet scalogram

Time-frequency power of an `rri_cwt` object from
[`cwt_rri()`](https://matcasti.github.io/CardioCurveR/reference/cwt_rri.md).
The region outside the cone of influence, where edge effects bias the
power, is shaded.

## Usage

``` r
# S3 method for class 'rri_cwt'
plot(x, bands = hrv_bands(), log = TRUE, ...)
```

## Arguments

- x:

  An `rri_cwt` object.

- bands:

  Band limits drawn as horizontal lines; `NULL` for none.

- log:

  Colour by log10 power.

- ...:

  Unused.

## Value

A `ggplot` object (drawn when printed).

## Examples

``` r
w <- cwt_rri(as_rri(sim_RRi, time_unit = "min"), f_max = 0.5)
plot(w)
```
