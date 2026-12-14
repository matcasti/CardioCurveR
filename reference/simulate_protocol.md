# Simulate a recording that follows a protocol

Turns a protocol, a table of phases such as lying and standing or rest,
exercise and recovery, into a realistic beat-by-beat recording. The
beats come from the SPARK pacemaker of
[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md):
a vagal-like and a sympathetic-like drive, respiratory sinus arrhythmia
at the breathing rate of each phase and a slower rhythm near 0.1 Hz.
Each phase sets the mean heart rate, the variability, the breathing rate
and the share of the variability tied to breathing, and the recording
moves from one phase to the next with the time constant of the new
phase.

## Usage

``` r
simulate_protocol(
  protocol = "orthostatic",
  artifacts = 0,
  seed = NULL,
  spark = list()
)
```

## Arguments

- protocol:

  The name of a protocol in
  [`rri_protocols()`](https://matcasti.github.io/CardioCurveR/reference/rri_protocols.md)
  (default `"orthostatic"`) or a data frame with the same columns:
  `phase`, `minutes`, `hr`, `sdnn` and, optionally, `breathing` (default
  14), `hf_share` (default 0.5) and `transition_s` (default 20).

- artifacts:

  Share of beats replaced by artifacts (default 0), see
  [`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md).

- seed:

  Optional random seed.

- spark:

  Settings of the SPARK engine, as in
  [`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md):
  a list with any of `vagal`, `kp`, `ks`, `lR` and `h`.

## Value

An [rri](https://matcasti.github.io/CardioCurveR/reference/as_rri.md)
object with time in minutes and the columns `phase` (a factor in
protocol order), `RRi_mean` and `RRi_sd` (the target mean and SD at each
beat), `breathing` (the set breathing rate), `true_artifact`, and the
drives `x_p` and `x_s`. `attr(x, "truth")` holds the protocol with the
start and end of each phase (`protocol`), the times of the changes
(`changepoints`, minutes) and the engine settings.

## Details

Because the truth is known (the phase of each beat, when it changed, and
the target heart rate and SDNN), the recordings are made for teaching
and for checking methods: students can measure HRV per phase and compare
it with the settings, test
[`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md)
against the true changes, or clean the artifacts of
[`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md)
and score the result with
[`artifact_agreement()`](https://matcasti.github.io/CardioCurveR/reference/artifact_agreement.md).

## See also

[`rri_protocols()`](https://matcasti.github.io/CardioCurveR/reference/rri_protocols.md)
for the ready-made protocols,
[`simulate_rri()`](https://matcasti.github.io/CardioCurveR/reference/simulate_rri.md)
for an exercise test set by the dual-logistic parameters,
[`simulate_study()`](https://matcasti.github.io/CardioCurveR/reference/simulate_study.md)
for a whole study, and the article "Teaching with simulated data".

## Examples

``` r
stand <- simulate_protocol("orthostatic", seed = 1)
stand
#> <rri> 743 beats over 10.34 min
#>   RR  : mean 835.6 ms (SD 121.8), range 614-1131 ms
#>   HR  : mean 73.3 bpm
#>        time       RRi  phase RRi_mean RRi_sd breathing true_artifact       x_p
#>  0.00000000 1027.9345 supine 967.7419     55        14         FALSE 0.4201956
#>  0.01713224  981.5824 supine 967.7419     55        14         FALSE 0.4565409
#>  0.03349195  908.4551 supine 967.7419     55        14         FALSE 0.3798607
#>  0.04863287  895.3910 supine 967.7419     55        14         FALSE 0.3271913
#>  0.06355605  966.7460 supine 967.7419     55        14         FALSE 0.3789087
#>  0.07966848  989.7260 supine 967.7419     55        14         FALSE 0.4543013
#>           x_s
#>  -0.021990245
#>  -0.016769739
#>   0.006689583
#>   0.020673400
#>   0.029024420
#>   0.024616897
#>   ... 737 more rows
plot(stand)


# HRV per phase, next to the settings
hrv_metrics(stand, by = "phase", domains = "time")[, c("phase", "mean_hr", "sdnn", "rmssd")]
#>      phase  mean_hr     sdnn    rmssd
#> 1   supine 62.12615 49.62434 56.82612
#> 2 stand-up 87.13254 71.76719 28.32569
#> 3 standing 80.86786 40.54355 26.75798
attr(stand, "truth")$protocol[, c("phase", "hr", "sdnn")]
#>      phase hr sdnn
#> 1   supine 62   55
#> 2 stand-up 92   35
#> 3 standing 80   38

# Slow breathing moves the respiratory peak from HF into LF
pb <- simulate_protocol("paced_breathing", seed = 2)
plot(pb)


# A protocol of your own
tilt <- data.frame(phase = c("supine", "tilt"), minutes = c(4, 4),
                   hr = c(60, 85), sdnn = c(60, 35), transition_s = c(10, 40))
plot(simulate_protocol(tilt, seed = 3))
```
