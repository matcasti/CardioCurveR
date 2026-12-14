# Low-Pass Filter for RR Interval Signals with Edge Trimming

This function cleans an RR interval (RRi) signal by applying a
Butterworth low-pass filter using zero-phase filtering (via `filtfilt`
from the signal package) and then trimming the edges of the filtered
signal to remove potential artifacts. This approach is particularly
useful for preprocessing RRi data in the context of cardiovascular
monitoring and non-linear modeling (see Castillo-Aguilar et al. 2025).

## Usage

``` r
filter_signal(
  x,
  n = 3,
  W = 0.5,
  abs = 5,
  type = c("low", "high", "pass", "stop")
)
```

## Arguments

- x:

  A numeric vector representing the RRi signal to be filtered.

- n:

  An integer specifying the filter order for the Butterworth filter.
  Default is `3`.

- W:

  A numeric value (between 0 and 1) specifying the normalized critical
  frequency for the low-pass filter. Default is `0.5`.

- abs:

  An integer indicating the number of samples at both the beginning and
  end of the filtered signal to be trimmed (set to `NA`) to remove edge
  artifacts. Default is `5`. Use `0` to keep every sample.

- type:

  Filter type passed to
  [`signal::butter()`](https://rdrr.io/pkg/signal/man/butter.html):
  `"low"` (default), `"high"`, `"pass"` (band-pass) or `"stop"`
  (band-stop). For `"pass"` and `"stop"`, `W` must be a length-2 vector
  of normalized frequencies.

## Value

A numeric vector of the same length as `x` containing the denoised RRi
signal, with the first and last `abs` values set to `NA`.

## Details

The filtering step is performed with a Butterworth filter of order `n`
and critical frequency `W`, where `W` is normalized relative to the
Nyquist frequency (i.e. a value between 0 and 1). To avoid edge
artifacts produced by filtering, the function sets the first and last
`abs` samples to `NA`.

This function is part of the CardioCurveR package, designed to
facilitate robust analysis of RR interval fluctuations. Filtering is
performed using a zero-phase forward and reverse digital filter
(`filtfilt`) to ensure that the phase of the signal is preserved. The
`trim` sub-function sets the first and last `abs` samples to `NA` to
mitigate the impact of filter transients. These steps are crucial when
preparing RRi signals for further non-linear modeling, such as the
dual-logistic model described in Castillo-Aguilar et al. (2025).

## References

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
[doi:10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)

## See also

[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md),
[`detrend_rri()`](https://matcasti.github.io/CardioCurveR/reference/detrend_rri.md).

## Examples

``` r

# Example: Simulate a noisy RRi signal
time <- seq(0, 60, length.out = 150)

set.seed(123)

# Simulated RRi signal (in ms) with added noise
RRi <- 1000 + sin(seq(0, 2*pi, length.out = 150)) * 50 + rnorm(150, sd = 10)

# Clean the signal using the default settings
RRi_clean <- filter_signal(x = RRi, n = 3, W = 0.5, abs = 5)

# Plot the original and filtered signals
library(ggplot2)

ggplot() +
  geom_line(aes(time, RRi), linewidth = 0.4, colour = cardio_colors()[["signal"]]) +
  geom_line(aes(time, RRi_clean), linewidth = 0.8, colour = cardio_colors()[["fit"]],
            na.rm = TRUE) +
  labs(x = "Time (s)", y = "RR interval (ms)",
       title = "Original (grey) and filtered (blue) signal") +
  theme_cardio()

```
