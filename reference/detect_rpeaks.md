# Detect R peaks in an ECG

Finds the R peaks of an ECG with the Pan-Tompkins algorithm (Pan and
Tompkins, 1985): a 5-15 Hz band-pass filter, a derivative, squaring and
a 150 ms moving-window integration, then adaptive signal and noise
thresholds with a 200 ms refractory period, rejection of T waves within
360 ms of a beat, and a search back with a lower threshold when no beat
is found for 1.66 times the recent RR interval. Each peak is then placed
on the maximum of the ECG (filtered 0.5-40 Hz) within 60 ms, whatever
the polarity of the leads.

## Usage

``` r
detect_rpeaks(x, fs = NULL, min_rr = 0.25, search_back = TRUE)
```

## Arguments

- x:

  An ECG: an `ecg` object, a numeric vector (with `fs`) or a data frame
  (see
  [`as_ecg()`](https://matcasti.github.io/CardioCurveR/reference/as_ecg.md)).

- fs:

  Sampling rate in Hz (for a numeric vector).

- min_rr:

  Shortest allowed interval between peaks, in seconds.

- search_back:

  Look back for missed beats with a lower threshold.

## Value

A data frame of class `rpeaks` with `time` (s), `index` (sample) and
`amplitude` of each peak, and the attributes `fs`, `n_searchback` (beats
found by the search back) and `ecg` (the input). Turn it into RR
intervals with
[`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md).

## References

Pan, J., & Tompkins, W. J. (1985). A real-time QRS detection algorithm.
*IEEE Transactions on Biomedical Engineering*, BME-32(3), 230–236.
[doi:10.1109/TBME.1985.325532](https://doi.org/10.1109/TBME.1985.325532)

## See also

[`ecg_to_rri()`](https://matcasti.github.io/CardioCurveR/reference/ecg_to_rri.md),
[`plot_ecg()`](https://matcasti.github.io/CardioCurveR/reference/plot_ecg.md),
[`rpeak_agreement()`](https://matcasti.github.io/CardioCurveR/reference/rpeak_agreement.md).

## Examples

``` r
e <- simulate_ecg(fs = 250, seed = 1)
pk <- detect_rpeaks(e)
pk
#> <rpeaks> 71 R peaks at 250 Hz, mean HR 70.6 bpm
#>   time index amplitude
#>  0.500   126  1.161127
#>  1.352   339  1.267824
#>  2.220   556  1.249767
#>  3.148   788  1.103368
#>  4.076  1020  1.100722
#>  4.944  1237  1.196781
rpeak_agreement(pk, attr(e, "r_peaks"))
#>   n_reference n_detected tp fp fn sensitivity ppv f1 mean_abs_error_ms
#> 1          71         71 71  0  0           1   1  1          1.114073

# An inverted lead with baseline wander and mains noise
bad <- simulate_ecg(fs = 250, invert = TRUE, baseline = 0.4, powerline = 0.1, seed = 2)
detect_rpeaks(bad)
#> <rpeaks> 71 R peaks at 250 Hz, mean HR 70.6 bpm
#>   time index  amplitude
#>  0.500   126 -0.9246170
#>  1.408   353 -1.5091087
#>  2.276   570 -1.4279829
#>  3.064   767 -1.1911292
#>  3.844   962 -0.8892618
#>  4.672  1169 -0.9327777

# A plain vector needs its sampling rate
detect_rpeaks(e$ecg, fs = 250)
#> <rpeaks> 71 R peaks at 250 Hz, mean HR 70.6 bpm
#>   time index amplitude
#>  0.500   126  1.161127
#>  1.352   339  1.267824
#>  2.220   556  1.249767
#>  3.148   788  1.103368
#>  4.076  1020  1.100722
#>  4.944  1237  1.196781

# Look at the peaks, and the RR intervals under them
plot_ecg(e, pk, tachogram = TRUE)
```
