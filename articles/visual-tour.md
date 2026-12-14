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
#> <rri> 1727 beats over 19.99 min
#>   RR  : mean 694.9 ms (SD 136.6), range 298-1619 ms
#>   HR  : mean 90.3 bpm
#>        time      RRi RRi_mean RRi_sd true_artifact
#>  0.00000000 797.8847      800     40         FALSE
#>  0.01329808 771.2020      800     40         FALSE
#>  0.02615144 795.1931      800     40         FALSE
#>  0.03940466 838.3300      800     40         FALSE
#>  0.05337683 838.1445      800     40         FALSE
#>  0.06734590 784.2054      800     40         FALSE
#>   ... 1721 more rows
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
#>    mean_rr     sdnn    rmssd    lf_nu    hf_nu      sd1 dfa_alpha1
#> 1 799.5292 38.61853 38.12855 36.18639 63.81361 26.99703  0.7260266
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
#>  800.8406585 -377.3548548    0.8453356   -3.0148144   -2.1085452    5.9852058 
#>        delta 
#>    3.0254858 
#> Objective Value (Huber loss): 1055918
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
