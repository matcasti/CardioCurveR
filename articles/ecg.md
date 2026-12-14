# From ECG to RR intervals

Chest straps and watches give RR intervals directly, but a lab ECG, a
Holter or a Polar H10 in ECG mode gives the raw signal. CardioCurveR
finds the R peaks itself, so the whole analysis can start from the ECG.

| Step | Function | Command line |
|----|----|----|
| Read an ECG (EDF, BDF, text) | [`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md) |  |
| Find the R peaks | [`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md) | `cardiocurver ecg` |
| Look at the ECG and the peaks | [`plot_ecg()`](https://matcasti.github.io/CardioCurveR/reference/plot_ecg.md) | `cardiocurver plot --what ecg` |
| Turn the peaks into RR intervals | [`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md) |  |
| Check the detector against a reference | [`rpeak_agreement()`](https://matcasti.github.io/CardioCurveR/reference/rpeak_agreement.md) |  |

## Read an ECG

[`read_ecg()`](https://matcasti.github.io/CardioCurveR/reference/read_ecg.md)
reads European Data Format files (EDF and EDF+, used by most clinical
and research systems; Kemp et al., 1992; Kemp and Olivan, 2003), BioSemi
BDF files and text exports such as the ECG file of Polar Sensor Logger.
The channel with “ECG” or “EKG” in its name is chosen unless you name
another one, and microvolts are converted to millivolts.

``` r

f <- system.file("extdata", "example_ecg.edf", package = "CardioCurveR")
ecg <- read_ecg(f)
ecg
#> <ecg> 7500 samples at 250 Hz (30 s), ECG I
#>   source: example_ecg.edf
#>   time        ecg
#>  0.000 0.04940855
#>  0.004 0.08175873
#>  0.008 0.19827930
#>  0.012 0.13069247
#>  0.016 0.11233891
#>  0.020 0.14245617
attr(ecg, "channels")
#> [1] "ECG I" "Resp"
```

## Find the R peaks

[`detect_rpeaks()`](https://matcasti.github.io/CardioCurveR/reference/detect_rpeaks.md)
uses the Pan and Tompkins (1985) detector: a 5-15 Hz band-pass filter, a
derivative, squaring and a 150 ms moving window, with adaptive
thresholds, a 200 ms refractory period, T-wave rejection and a search
back for beats missed in long gaps. Each peak is then placed on the
maximum of the ECG itself, so its timing is as precise as the sampling
rate. It works on inverted leads and with baseline wander or mains
noise.

``` r

peaks <- detect_rpeaks(ecg)
peaks
#> <rpeaks> 33 R peaks at 250 Hz, mean HR 66.8 bpm
#>   time index amplitude
#>  0.500   126  1.264664
#>  1.372   344  1.060325
#>  2.280   571  1.027457
#>  3.216   805  1.294700
#>  4.104  1027  1.372580
#>  4.960  1241  1.158954
```

``` r

plot_ecg(ecg, peaks, from = 0, to = 10)
```

![](ecg_files/figure-html/unnamed-chunk-4-1.svg)

With `tachogram = TRUE` the RR intervals are drawn under the ECG, so an
extra or missed beat stands out as a spike or a step.

``` r

plot_ecg(ecg, peaks, tachogram = TRUE)
```

![](ecg_files/figure-html/unnamed-chunk-5-1.svg)

## From peaks to RR intervals

[`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md)
returns an `rri` object, ready for cleaning, HRV and models. It keeps
the peaks, and
[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
describes the detection.

``` r

rr <- ecg_to_rri(ecg)
rr
#> <rri> 32 beats over 27.88 s
#>   RR  : mean 898.4 ms (SD 40.2), range 824-992 ms
#>   HR  : mean 66.9 bpm
#>   time RRi
#>  1.372 872
#>  2.280 908
#>  3.216 936
#>  4.104 888
#>  4.960 856
#>  5.856 896
#>   ... 26 more rows
hrv_time(rr)[, c("mean_rr", "sdnn", "rmssd")]
#>   mean_rr     sdnn    rmssd
#> 1 898.375 40.15273 42.59941
```

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
does both steps when it is given an EDF or BDF file, so folders that mix
RR files and ECG files can be processed in one batch.

## How good is the detector?

[`simulate_ecg()`](https://matcasti.github.io/CardioCurveR/reference/simulate_ecg.md)
draws an ECG with known R peaks from any RR series, with noise, baseline
wander and mains interference, and
[`rpeak_agreement()`](https://matcasti.github.io/CardioCurveR/reference/rpeak_agreement.md)
compares detected peaks with a reference within a tolerance (50 ms by
default). Here an exercise test at 130 Hz, the rate of the Polar H10:

``` r

truth <- simulate_rri(duration = 6, seed = 3, artifacts = 0)
sim <- simulate_ecg(truth, fs = 130, noise = 0.08, baseline = 0.3, powerline = 0.05, seed = 1)
rpeak_agreement(detect_rpeaks(sim), attr(sim, "r_peaks"))
#>   n_reference n_detected  tp fp fn sensitivity ppv f1 mean_abs_error_ms
#> 1         449        449 449  0  0           1   1  1          2.017863
```

Use
[`rpeak_agreement()`](https://matcasti.github.io/CardioCurveR/reference/rpeak_agreement.md)
the same way with peaks annotated by hand or by another program, for
example on the [MIT-BIH Arrhythmia
Database](https://physionet.org/content/mitdb/).

## Device files that hold RR intervals

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
also reads the files that devices write themselves:

| Device or program | File | What is read |
|----|----|----|
| Garmin watches and straps | `.fit` | The beat-to-beat (HRV) messages |
| Polar Sensor Logger | `.txt` with `RR-interval [ms]` | The RR column |
| Polar Flow, Elite HRV, Kubios, HRV Logger | `.txt`, `.csv` | The RR column |
| Any EDF or BDF ECG | `.edf`, `.bdf` | R peaks detected from the ECG channel |

``` r

fit_file <- system.file("extdata", "example_hrv.fit", package = "CardioCurveR")
read_rri(fit_file)
#> <rri> 375 beats over 299.57 s
#>   RR  : mean 801.0 ms (SD 61.2), range 456-1565 ms
#>   HR  : mean 75.3 bpm
#>   time RRi
#>  0.798 798
#>  1.535 737
#>  2.273 738
#>  3.071 798
#>  3.914 843
#>  4.743 829
#>   ... 369 more rows
```

## From a terminal

``` bash
cardiocurver ecg recording.edf --out peaks.csv          # time and RR of each beat
cardiocurver ecg recording.edf --channel "ECG II"       # choose the lead
cardiocurver ecg lead.csv --fs 500                      # a text ECG without a time column
cardiocurver plot recording.edf --what ecg --from 60 --to 75 --out ecg.png
```

## References

- Kemp, B., Värri, A., Rosa, A. C., Nielsen, K. D., & Gade, J. (1992). A
  simple format for exchange of digitized polygraphic recordings.
  *Electroencephalography and Clinical Neurophysiology*, 82(5), 391–393.
  <https://doi.org/10.1016/0013-4694(92)90009-7>
- Kemp, B., & Olivan, J. (2003). European data format ‘plus’ (EDF+), an
  EDF alike standard format for the exchange of physiological data.
  *Clinical Neurophysiology*, 114(9), 1755–1761.
  <https://doi.org/10.1016/S1388-2457(03)00123-8>
- Pan, J., & Tompkins, W. J. (1985). A real-time QRS detection
  algorithm. *IEEE Transactions on Biomedical Engineering*, 32(3),
  230–236. <https://doi.org/10.1109/TBME.1985.325532>
