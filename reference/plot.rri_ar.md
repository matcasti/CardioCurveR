# Plot an autoregressive spectrum

The spectrum, with the HRV bands shaded, beside the poles of the model
on the unit circle. Poles close to the circle are sharp oscillations;
their angle gives the frequency.

## Usage

``` r
# S3 method for class 'rri_ar'
plot(
  x,
  which = c("spectrum", "poles"),
  bands = hrv_bands(),
  log = FALSE,
  max_freq = NULL,
  ...
)
```

## Arguments

- x:

  An `rri_ar` object from
  [`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md).

- which:

  Panels: `"spectrum"` and `"poles"`.

- bands:

  Bands to shade, see
  [`hrv_bands()`](https://matcasti.github.io/CardioCurveR/reference/hrv_bands.md);
  `NULL` for none.

- log:

  Use a logarithmic power axis.

- max_freq:

  Highest frequency shown (Hz). By default the upper edge of the bands
  plus a quarter, so the plot is not dominated by the empty part of the
  spectrum up to the Nyquist frequency; `Inf` shows everything.

- ...:

  Unused.

## Value

A `ggplot`/patchwork object.

## Examples

``` r
plot(psd_ar(simulate_ipfm(duration = 300, seed = 1)))
```
