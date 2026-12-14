# Protocols for simulated recordings

Ready-made protocols for
[`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md):
each is a table with one row per phase. They cover the experiments most
often used to teach heart rate variability, and any of them can be
changed or a new one written as a data frame with the same columns.

## Usage

``` r
rri_protocols(name = NULL)
```

## Arguments

- name:

  Optional name of one protocol; `NULL` (default) returns all.

## Value

A data frame (or a named list of data frames) with the columns `phase`
(name), `minutes` (duration), `hr` (mean heart rate, bpm), `sdnn`
(beat-to-beat SD, ms), `breathing` (breaths per minute), `hf_share`
(share of the variability carried by breathing, 0 to 1) and
`transition_s` (time constant, in seconds, of the change into the
phase).

## Details

- `rest`:

  Ten minutes supine at rest: the reference recording for time- and
  frequency-domain HRV.

- `orthostatic`:

  Active standing test: lying, standing up (the heart rate overshoots
  for about 20 s) and standing. Vagal withdrawal lowers RMSSD and the HF
  share.

- `paced_breathing`:

  Spontaneous breathing, then 6 breaths per minute (0.1 Hz, so the
  respiratory oscillation moves into the LF band and grows), then 12
  breaths per minute.

- `exercise`:

  Rest, constant-load exercise and recovery, the shape modelled by
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md).

- `incremental`:

  Rest, three exercise stages of rising load and recovery: a staircase
  for
  [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md).

- `mental_stress`:

  Baseline, a stressful task with faster breathing, and recovery.

## See also

[`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md),
which turns a protocol into a recording.

## Examples

``` r
names(rri_protocols())
#> [1] "rest"            "orthostatic"     "paced_breathing" "exercise"       
#> [5] "incremental"     "mental_stress"  
rri_protocols("orthostatic")
#>      phase minutes hr sdnn breathing hf_share transition_s
#> 1   supine    5.00 62   55        14     0.65           10
#> 2 stand-up    0.35 92   35        16     0.30            4
#> 3 standing    5.00 80   38        15     0.30           25

# A protocol of your own: change one phase of a ready-made one
p <- rri_protocols("paced_breathing")
p$breathing[2] <- 5
p
#>         phase minutes hr sdnn breathing hf_share transition_s
#> 1 spontaneous       3 66   45        15     0.60           10
#> 2       6/min       3 66   85         5     0.85           15
#> 3      12/min       3 67   50        12     0.65           15
```
