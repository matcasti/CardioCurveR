# Simulate beats with the integral pulse frequency modulation (IPFM) model

The IPFM model is the classic description of how autonomic modulation of
the sinoatrial node turns into beat times: a pacemaker integrates \\1 +
m(t)\\ and fires each time the integral reaches the mean interval \\T\\,
\$\$\int\_{t\_{k-1}}^{t_k} \left(1 + m(t)\right) dt = T,\$\$ where the
modulating signal \\m(t)\\ (dimensionless, \\\|m\| \< 1\\) stands for
the net autonomic input (Mateo & Laguna, 2000). It is the standard way
to generate RR series with known spectral content, for instance to test
spectral estimators such as
[`psd_rri()`](https://matcasti.github.io/CardioCurveR/reference/psd_rri.md)
and
[`psd_ar()`](https://matcasti.github.io/CardioCurveR/reference/psd_ar.md).

## Usage

``` r
simulate_ipfm(
  duration = 300,
  mean_rr = 800,
  lf = c(0.04, 0.1),
  hf = c(0.04, 0.25),
  modulation = NULL,
  jitter = 10,
  seed = NULL
)
```

## Arguments

- duration:

  Length of the recording in seconds.

- mean_rr:

  Mean RR interval \\T\\ in ms.

- lf, hf:

  Low- and high-frequency components of \\m(t)\\ as
  `c(amplitude, freq)`, with the amplitude as a fraction of `mean_rr`
  and the frequency in Hz. Set the amplitude to 0 to drop a component.

- modulation:

  Optional extra modulation: a function of time (s) that returns values
  of \\m(t)\\, added to the two components (for example a slow trend or
  a change between phases).

- jitter:

  Standard deviation (ms) of random variation of the firing threshold
  from beat to beat, which adds broadband variability.

- seed:

  Optional random seed.

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object (time in seconds) with the attributes `ipfm` (the settings) and
`modulation` (\\m(t)\\ sampled at 4 Hz).

## References

Mateo, J., & Laguna, P. (2000). Improved heart rate variability signal
analysis from the beat occurrence times according to the IPFM model.
*IEEE Transactions on Biomedical Engineering*, 47(8), 985-996.
[doi:10.1109/10.855925](https://doi.org/10.1109/10.855925)

## See also

[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)
for whole rest-exercise-recovery recordings,
[`simulate_spark()`](https://matcasti.github.io/CardioCurveR/reference/simulate_spark.md)
for the stochastic integrate-and-fire model of SPARK.

## Examples

``` r
rr <- simulate_ipfm(duration = 300, seed = 1)
plot(rr)

plot(psd_rri(rr))


# a sympathetic-like shift halfway through
rr2 <- simulate_ipfm(duration = 600, hf = c(0.02, 0.25),
                     modulation = function(t) ifelse(t > 300, 0.15, 0))
plot(rr2)
```
