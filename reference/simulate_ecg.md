# Simulate an ECG

Builds a synthetic ECG from a series of RR intervals, with P, Q, R, S
and T waves made of Gaussian bumps whose timing scales with the heart
rate, plus baseline wander, power-line interference and white noise.
Useful to try
[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
and to test pipelines, since the true R-peak times are known (attribute
`r_peaks`).

## Usage

``` r
simulate_ecg(
  rr = NULL,
  fs = 250,
  noise = 0.02,
  baseline = 0.1,
  powerline = 0,
  invert = FALSE,
  seed = NULL
)
```

## Arguments

- rr:

  RR intervals in ms, or an
  [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
  object (default: 60 s of
  [`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)).

- fs:

  Sampling rate in Hz.

- noise:

  Standard deviation of white noise, in mV.

- baseline:

  Amplitude of baseline wander (0.25 Hz), in mV.

- powerline:

  Amplitude of 50 Hz interference, in mV.

- invert:

  Flip the polarity, as with reversed electrodes.

- seed:

  Random seed.

## Value

An `ecg` object (see
[`as_ecg()`](https://matcasti.github.io/CardioCurveR/reference/as_ecg.md))
with the attribute `r_peaks` (true R-peak times in seconds).

## See also

[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md),
[`rpeak_agreement()`](https://matcasti.github.io/CardioCurveR/reference/rpeak_agreement.md),
[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md).

## Examples

``` r
e <- simulate_ecg(fs = 250, seed = 1)
plot_ecg(e, to = 10)


# From your own RR intervals, at the 130 Hz of a Polar H10
rr <- simulate_rri(duration = 2, seed = 1, artifacts = 0)
e2 <- simulate_ecg(rr, fs = 130, seed = 1)
head(attr(e2, "r_peaks"))   # the true peak times
#> [1] 0.500000 1.368101 2.236820 3.037267 3.838807 4.676195

# A hard signal: inverted, with baseline wander and mains noise
plot_ecg(simulate_ecg(invert = TRUE, baseline = 0.5, powerline = 0.1, seed = 3), to = 5)
```
