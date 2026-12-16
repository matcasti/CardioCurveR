# A visual tour

This page follows one recording through the whole package. Each step is
one or two lines of code and one picture, so you can skim the figures
first and come back for the code.

![The CardioCurveR workflow: import, prepare, describe and
model.](pipeline.svg)

The CardioCurveR workflow: import, prepare, describe and model.

``` r

library(CardioCurveR)
```

## 1. Get a recording

[`read_rri()`](https://matcasti.github.io/CardioCurveR/reference/read_rri.md)
reads your own files (see [Reading and preparing
data](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md)).
Here we simulate a 20-minute session with a rest, an exercise bout and a
recovery, plus 1% of ectopic and missed beats so there is something to
clean.

``` r

rr <- simulate_rri(seed = 2025)
rr
#> <rri> 1731 beats over 19.98 min
#>   RR  : mean 693.0 ms (SD 129.6), range 278-1539 ms
#>   HR  : mean 90.2 bpm
#>        time      RRi RRi_mean RRi_sd true_artifact       x_p          x_s
#>  0.00000000 848.9865      800     40         FALSE 0.4260271 -0.006695148
#>  0.01414978 848.2155      800     40         FALSE 0.4846745 -0.008930301
#>  0.02828670 794.2010      800     40         FALSE 0.4410533  0.000687969
#>  0.04152338 754.3550      800     40         FALSE 0.3464275  0.016284655
#>  0.05409597 774.7655      800     40         FALSE 0.3573318  0.035860195
#>  0.06700873 815.5803      800     40         FALSE 0.4421148  0.045490837
#>   ... 1725 more rows
plot(rr)
```

![](visual-tour_files/figure-html/unnamed-chunk-3-1.svg)

## 2. Clean it

[`clean_rri()`](https://matcasti.github.io/CardioCurveR/reference/clean_rri.md)
finds artifacts with three rules (physiological range, change from the
last good beat, and a robust local deviation) and interpolates them. The
plot shows each original value (x) and its correction (dot).

``` r

rr_clean <- clean_rri(rr)
plot(rr_clean)
```

![](visual-tour_files/figure-html/unnamed-chunk-4-1.svg)

## 3. Describe the variability

``` r

rest <- window_rri(rr_clean, from = 0, to = 5)  # first 5 minutes
hrv_metrics(rest)[, c("mean_rr", "sdnn", "rmssd", "lf_nu", "hf_nu", "sd1", "dfa_alpha1")]
#>   mean_rr     sdnn    rmssd    lf_nu    hf_nu      sd1 dfa_alpha1
#> 1 787.151 34.62836 34.71087 27.21997 72.78003 24.57539  0.6806767
```

The spectrum and the Poincaré plot of the resting segment:

``` r

plot(psd_rri(rest))
```

![](visual-tour_files/figure-html/unnamed-chunk-6-1.svg)

``` r

plot_poincare(rest)
```

![](visual-tour_files/figure-html/unnamed-chunk-7-1.svg)

Over the whole session, a wavelet transform shows *when* each frequency
band carries power. The shaded area is the cone of influence, where edge
effects make the estimate unreliable.

``` r

plot(cwt_rri(rr_clean))
```

![](visual-tour_files/figure-html/unnamed-chunk-8-1.svg)

## 4. Model the response

The dual-logistic model describes the drop of RR at the start of
exercise and its recovery with seven interpretable parameters.

``` r

fit <- estimate_RRi_curve(rr_clean)
fit
#> RRi_fit Object
#> Optimization Method: L-BFGS-B 
#> Estimated Parameters:
#>        alpha         beta            c       lambda          phi          tau 
#>  787.9553117 -370.7098945    0.8794114   -2.5924402   -1.9223706    6.0191639 
#>        delta 
#>    2.9916490 
#> Objective Value (Huber loss): 874344.6
#> Convergence Code: 0
plot(fit)
```

![](visual-tour_files/figure-html/unnamed-chunk-9-1.svg)

BAND extends it to the variability: the SDNN and the spectral
composition follow the same timing as the mean.

``` r

band <- fit_band(fit)
plot(band)
```

![](visual-tour_files/figure-html/unnamed-chunk-10-1.svg)

## 5. Many recordings at once

The same pipeline runs over a folder with
[`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md),
which reads each file, cleans it and returns one tidy table:

``` r

results <- rri_batch("data/recordings/", fun = hrv_metrics, workers = 4)
```

## Where to go next

| I want to… | Read |
|----|----|
| read my files, fix units, clean artifacts, cut segments | [Reading and preparing data](https://matcasti.github.io/CardioCurveR/articles/data-preparation.md) |
| compute HRV indices, spectra, windows | [HRV analysis](https://matcasti.github.io/CardioCurveR/articles/hrv-analysis.md) |
| fit the exercise response | [The dual-logistic model](https://matcasti.github.io/CardioCurveR/articles/dual-logistic.md) |
| model variability and spectrum over time | [BAND](https://matcasti.github.io/CardioCurveR/articles/band.md) |
| separate fast and slow drives | [SPARK](https://matcasti.github.io/CardioCurveR/articles/spark.md) |
| quantify recovery and resilience | [STATE](https://matcasti.github.io/CardioCurveR/articles/state.md) |
| process hundreds of files | [Batch processing](https://matcasti.github.io/CardioCurveR/articles/batch-processing.md) |
| prepare figures for a paper | [Figures for publication](https://matcasti.github.io/CardioCurveR/articles/publication-plots.md) |
