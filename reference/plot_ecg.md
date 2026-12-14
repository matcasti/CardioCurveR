# Plot an ECG with its R peaks

Draws the ECG with the detected R peaks marked, and optionally the RR
intervals underneath, so the detection can be checked by eye.

## Usage

``` r
plot_ecg(x, peaks = NULL, from = NULL, to = NULL, fs = NULL, tachogram = FALSE)
```

## Arguments

- x:

  An ECG (`ecg` object, numeric vector with `fs`, or data frame) or an
  `rpeaks` object.

- peaks:

  An `rpeaks` object, `TRUE` to detect them, or `NULL`/`FALSE` for none.
  Default: the peaks of an `rpeaks` input, else `TRUE`.

- from, to:

  Time window to draw, in seconds.

- fs:

  Sampling rate in Hz (for a numeric vector).

- tachogram:

  Add the RR intervals below the ECG.

## Value

A `ggplot` object (a patchwork when `tachogram = TRUE`).

## See also

[`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md),
[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md),
[`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md).

## Examples

``` r
e <- simulate_ecg(seed = 1)
plot_ecg(e, from = 5, to = 15)

plot_ecg(e, tachogram = TRUE)


# Peaks you found yourself (or by hand) are drawn on top
pk <- detect_rpeaks(e)
plot_ecg(e, peaks = pk, from = 0, to = 5)


# It is a ggplot: restyle it for a paper
plot_ecg(e, to = 5) + ggplot2::theme_classic(base_size = 9)
```
