# Reconstructed states of a SPARK fit

Reconstructed states of a SPARK fit

## Usage

``` r
spark_states(fit, level = 0.95)
```

## Arguments

- fit:

  A `spark_fit` object.

- level:

  Confidence level of the bands.

## Value

A data frame with one row per beat: `time` (s), `rr` and `rr_filtered`
(ms) with `rr_lower`/`rr_upper`, the vagal-like drive `x_p` and the
sympathetic-like drive `x_s` (Hz) with their bands, the standardized
innovation and the artifact gate multiplier.

## See also

[`fit_spark()`](https://matcasti.github.io/CardioCurveR/reference/fit_spark.md),
[`spark_diagnostics()`](https://matcasti.github.io/CardioCurveR/reference/spark_diagnostics.md).

## Examples

``` r
fit <- fit_spark(simulate_spark(300, seed = 1))
head(spark_states(fit))
#>       time       rr rr_filtered rr_lower rr_upper          x_p   x_p_lower
#> 1 1.807810 903.8068    903.7312 900.1422 907.3201  0.034280018 -0.03629399
#> 2 2.702270 894.4594    894.5177 890.9641 898.0714  0.021272905 -0.04605544
#> 3 3.598725 896.4550    896.3767 892.8198 899.9336  0.025667245 -0.04089328
#> 4 4.486960 888.2356    888.3024 884.7622 891.8426  0.013744876 -0.05166863
#> 5 5.358782 871.8215    871.9650 868.4583 875.4717 -0.004072053 -0.06850336
#> 6 6.225339 866.5575    866.5846 863.0888 870.0803 -0.006215286 -0.06974968
#>    x_p_upper         x_s   x_s_lower  x_s_upper innovation gate
#> 1 0.10485403 -0.02289164 -0.08243279 0.03664951 -1.0110939    1
#> 2 0.08860125 -0.02127814 -0.08053451 0.03797822  0.3050436    1
#> 3 0.09222777 -0.02348023 -0.08232429 0.03536383 -0.4025249    1
#> 4 0.07915838 -0.02154232 -0.08007470 0.03699005  0.3416222    1
#> 5 0.06035925 -0.01764541 -0.07590317 0.04061235  0.7298694    1
#> 6 0.05731911 -0.01686802 -0.07489264 0.04115660  0.1367311    1

# Narrower 80% bands
st <- spark_states(fit, level = 0.8)
names(st)
#>  [1] "time"        "rr"          "rr_filtered" "rr_lower"    "rr_upper"   
#>  [6] "x_p"         "x_p_lower"   "x_p_upper"   "x_s"         "x_s_lower"  
#> [11] "x_s_upper"   "innovation"  "gate"       
```
