# Teaching with simulated data

Real recordings are the best teachers, but they have one flaw in class:
nobody knows the right answer. With simulated data the answer is known.
Students can look for a change of phase, an artifact or a training
effect, and then check what they found against the truth that made the
data.

CardioCurveR simulates at three levels, each with its truth attached:

| Level | Function | The truth that comes with it |
|----|----|----|
| One recording, in phases | [`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md) | The phase of every beat and when it changed (`attr(x, "truth")`) |
| Errors in a recording | [`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md) | Which beats were corrupted, and how (`true_artifact`) |
| A whole study | [`simulate_study()`](https://matcasti.github.io/CardioCurveR/reference/simulate_study.md) | The curve parameters of every recording (`$truth`) |

The beats come from SPARK, the same model the package uses to infer
vagal-like and sympathetic-like drives, so the series look like real
ones: breathing moves the rhythm, the slow drive wanders, and a change
of posture or effort takes a few seconds to settle.

## Protocols

Six classic experiments are ready to use. Each is a small table, one row
per phase:

``` r

names(rri_protocols())
#> [1] "rest"            "orthostatic"     "paced_breathing" "exercise"       
#> [5] "incremental"     "mental_stress"
rri_protocols("orthostatic")
#>      phase minutes hr sdnn breathing hf_share transition_s
#> 1   supine    5.00 62   55        14     0.65           10
#> 2 stand-up    0.35 92   35        16     0.30            4
#> 3 standing    5.00 80   38        15     0.30           25
```

[`simulate_protocol()`](https://matcasti.github.io/CardioCurveR/reference/simulate_protocol.md)
turns a protocol into a recording. Its plot shades the phases, so the
design of the experiment is visible at a glance:

``` r

stand <- simulate_protocol("orthostatic", seed = 1)
plot(stand)
```

![](teaching_files/figure-html/unnamed-chunk-3-1.svg)

The heart rate overshoots as the student stands up, then settles above
the supine level. HRV by phase shows the vagal withdrawal:

``` r

hrv_metrics(stand, by = "phase", domains = "time")[, c("phase", "mean_hr", "rmssd", "sdnn")]
#>      phase  mean_hr    rmssd     sdnn
#> 1   supine 62.12615 56.82612 49.62434
#> 2 stand-up 87.13254 28.32569 71.76719
#> 3 standing 80.86786 26.75798 40.54355
```

Every protocol teaches something:

| Protocol | What students see |
|----|----|
| `rest` | A reference recording for time- and frequency-domain HRV |
| `orthostatic` | The overshoot on standing up, then a faster rhythm with less RMSSD |
| `paced_breathing` | At 6 breaths per minute (0.1 Hz) the respiratory peak moves into the LF band and grows |
| `exercise` | The dual-logistic shape of rest, exercise and recovery |
| `incremental` | A staircase of stages, a good test for [`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md) |
| `mental_stress` | Faster breathing and less HF power during a task |

### Paced breathing in the spectrum

Breathing slowly at 6 breaths per minute moves the respiratory
oscillation from the HF band into the LF band. The LF/HF ratio rises
with no change in the autonomic balance, which is why the ratio is hard
to read:

``` r

pb <- simulate_protocol("paced_breathing", seed = 2)
hrv_metrics(pb, by = "phase", domains = "frequency")[, c("phase", "lf_power", "hf_power", "lf_hf")]
#>         phase  lf_power   hf_power      lf_hf
#> 1 spontaneous  227.3085 1039.30211  0.2187126
#> 2       6/min 4697.9447   58.66926 80.0750669
#> 3      12/min  395.1352 1407.58032  0.2807195
```

### A protocol of your own

A protocol is a data frame, so any experiment can be written down. Only
`phase`, `minutes`, `hr` and `sdnn` are needed; `breathing` (breaths per
minute), `hf_share` (share of the variability carried by breathing) and
`transition_s` (time constant of the change, in seconds) have defaults:

``` r

tilt <- data.frame(phase = c("supine", "tilt 70°", "supine again"),
                   minutes = c(4, 6, 4), hr = c(60, 88, 62), sdnn = c(55, 30, 50),
                   hf_share = c(0.6, 0.25, 0.55), transition_s = c(20, 30, 40))
plot(simulate_protocol(tilt, seed = 3))
```

![](teaching_files/figure-html/unnamed-chunk-6-1.svg)

## Finding artifacts

[`add_artifacts()`](https://matcasti.github.io/CardioCurveR/reference/add_artifacts.md)
plants the three errors of a real recording: ectopic beats (a short
interval followed by a long one), missed beats (two intervals merged)
and extra beats (one interval split in two). The total time stays the
same, as it would in a real recording. The corrupted beats are marked in
`true_artifact`:

``` r

noisy <- simulate_protocol("rest", artifacts = 0.02, seed = 4)
table(attr(noisy, "planted_artifacts")$type)
#> 
#> ectopic   extra  missed 
#>       5       4       4
plot(noisy, phases = FALSE)
```

![](teaching_files/figure-html/unnamed-chunk-7-1.svg)

[`artifact_agreement()`](https://matcasti.github.io/CardioCurveR/reference/artifact_agreement.md)
scores a detection against the truth, with the sensitivity (share of
planted artifacts found), the positive predictive value (share of flags
that were real) and their F1 score:

``` r

artifact_agreement(clean_rri(noisy))
#>   n_beats true_artifacts flagged hits false_alarms misses sensitivity ppv f1
#> 1     631             22      22   22            0      0           1   1  1

# The range rule alone finds almost none: these errors stay inside plausible values
artifact_agreement(noisy, detected = detect_artifacts(noisy, methods = "range"))
#>   n_beats true_artifacts flagged hits false_alarms misses sensitivity ppv
#> 1     631             22       1    1            0     21  0.04545455   1
#>           f1
#> 1 0.08695652
```

## A whole study

[`simulate_study()`](https://matcasti.github.io/CardioCurveR/reference/simulate_study.md)
simulates a randomised trial: each participant is recorded in each
session, the curve parameters vary between people, and the groups you
name change by the amounts you set. By default the Training group
recovers faster after the intervention (`phi` falls by 1):

``` r

st <- simulate_study(n_per_group = 6, seed = 5)
st
#> <rri_study> 12 participants (6 per group: Control, Training), 2 session(s): pre, post
#>   24 recordings of 15 min, 31023 beats in all
#>   True effects in the last session:
#>     Training: alpha +40, phi -1, c +0.1, vagal +0.1
#>   Use $data with fit_cohort(), $design for the design and $truth for the true parameters.
plot(st)
```

![](teaching_files/figure-html/unnamed-chunk-9-1.svg)

The data are ready for the group analysis, and the estimates can be held
against the truth:

``` r

cf <- fit_cohort(st$data, st$design, progress = FALSE)
compare_groups(cf, ~ group * session, random = ~ 1 | participant, parameters = "phi")
#> <group_comparison> linear mixed model: value ~group * session, random ~1 | participant
#>  parameter term                      estimate 95% CI          p     p (holm)
#>  phi       groupTraining             0.0200   [-0.318, 0.358] 0.898 0.898   
#>  phi       sessionpost               -0.149   [-0.487, 0.189] 0.349 0.349   
#>  phi       groupTraining:sessionpost -0.812   [-1.29, -0.334] 0.004 0.004
```

The interaction `groupTraining:sessionpost` should be close to the true
−1. With fewer participants, or a larger `between_sd`, it drifts and its
interval widens: a direct way to show what sample size and variability
do to a study.

## Reports, figures and the command line

Simulated data go through every tool of the package, so a practical can
end with the same products as a real study:

``` r

methods_text(stand, software = FALSE)
#> RR intervals were simulated with the SPARK model (Castillo-Aguilar et al.,
#> 2026b) for an orthostatic protocol of 3 phases: supine (5 min, 62 bpm),
#> stand-up (0.35 min, 92 bpm) and standing (5 min, 80 bpm). Heart rate and
#> variability moved toward each phase's level with time constants between 4 and
#> 25 s.
#> 
#> References
#> Castillo-Aguilar, M., Beelders, N., & Núñez-Espinosa, C. (2026b). SPARK:
#>     physiology-informed inference of latent cardiac autonomic dynamics from
#>     RR intervals. bioRxiv (preprint).
#>     https://doi.org/10.64898/2026.11.06.764976
```

``` r

# One HTML report per simulated recording
cardio_report(simulate_protocol("exercise", artifacts = 0.01, seed = 6), "exercise.html",
              model = "dual-logistic", regimes = "hmm")
```

From a terminal, a class can be given a folder of files to work with:

``` sh
for i in 1 2 3 4 5; do
  cardiocurver simulate --protocol orthostatic --artifacts 0.02 --seed $i --out student_$i.csv
done
```

The files keep the `phase` and `true_artifact` columns, and
[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads them back with both. In the interactive app
([`cardio_app()`](https://matcasti.github.io/CardioCurveR/reference/cardio_app.md)),
the teaching protocols are in the list of examples.

## Exercises

These exercises work as a practical session. Each solution is hidden
until you open it.

**1. Phases from the data.** Simulate the incremental protocol and find
its phases with
[`detect_regimes()`](https://matcasti.github.io/CardioCurveR/reference/detect_regimes.md),
without looking at the truth. How many changes did you find, and how far
are they from the true ones?

Solution

``` r

inc <- simulate_protocol("incremental", seed = 7)
attr(inc, "truth")$changepoints
#> [1]  3  6  9 12
round(detect_regimes(inc, min_length = 60)$changepoints, 2)
#> [1]  3.10  4.10  6.18  7.19  9.17 12.07 13.08 14.15
round(detect_regimes(inc, min_length = 180)$changepoints, 2)
#> [1]  3.17  6.20  9.20 12.21
```

With segments of at least 60 beats, each climb of the heart rate is cut
in two: one change where it starts and one where it settles, about a
minute later. With at least 180 beats per segment, the four changes
found lie within about 15 s of the true ones (times are in minutes
here). The small lag comes from the time constant of each transition.
The lesson: `min_length` says how short a phase may be, and it should
match the experiment.

**2. The LF/HF trap.** In the paced breathing protocol, did the
sympathetic drive change between spontaneous breathing and 6 breaths per
minute? What does the LF/HF ratio suggest?

Solution

``` r

pr <- attr(pb, "truth")$protocol
pr[, c("phase", "hr", "breathing", "hf_share")]
#>         phase hr breathing hf_share
#> 1 spontaneous 66        15     0.60
#> 2       6/min 66         6     0.85
#> 3      12/min 67        12     0.65
```

The mean heart rate stays the same in every phase: only the breathing
changes, and with it the share of the variability that breathing
carries. Yet the LF/HF ratio jumps, because the respiratory oscillation
moved into the LF band. The ratio follows breathing, not only autonomic
balance.

**3. How good is the cleaning?** Plant a heavy load of artifacts (15%)
of one type at a time and score
[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md).
Does any type escape, or cause false alarms?

Solution

``` r

rest <- simulate_protocol("rest", seed = 8)
sapply(c("ectopic", "missed", "extra"), function(type) {
  noisy <- add_artifacts(rest, rate = 0.15, types = type, seed = 9)
  # max_artifacts = 1 silences the warning about a recording with many artifacts
  unlist(artifact_agreement(clean_rri(noisy, max_artifacts = 1))[c("sensitivity", "ppv")])
})
#>              ectopic missed extra
#> sensitivity 1.000000      1     1
#> ppv         0.972028      1     1
```

Every planted artifact is found. Ectopic beats bring a few false alarms:
the beat after a premature one is long, and the neighbours of a pair of
ectopic beats can be flagged too.

**4. Power of a study.** Repeat the study above with three participants
per group and five different seeds. How often does the interaction have
the right sign, and how often does its interval exclude zero?

Solution

``` r

res <- sapply(1:5, function(s) {
  st <- simulate_study(n_per_group = 3, seed = s)
  cf <- fit_cohort(st$data, st$design, progress = FALSE)
  cmp <- compare_groups(cf, ~ group * session, random = ~ 1 | participant, parameters = "phi")
  row <- cmp[grepl(":", cmp$term), ]
  c(estimate = row$estimate, excludes_zero = row$conf_high < 0)
})
res
```

With three people per group the sign is usually right, but the interval
often crosses zero: the study is underpowered for an effect of this
size.

## References

Castillo-Aguilar, M., Beelders, N., & Núñez-Espinosa, C. (2026). SPARK:
physiology-informed inference of latent cardiac autonomic dynamics from
RR intervals. *bioRxiv*. <https://doi.org/10.64898/2026.11.06.764976>

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
<https://doi.org/10.1038/s41598-025-93654-6>

Task Force of the European Society of Cardiology and the North American
Society of Pacing and Electrophysiology (1996). Heart rate variability:
standards of measurement, physiological interpretation and clinical use.
*Circulation*, 93(5), 1043–1065.
<https://doi.org/10.1161/01.CIR.93.5.1043>
