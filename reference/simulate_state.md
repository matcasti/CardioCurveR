# Simulate the STATE model

Euler-Maruyama simulation of System A (monostable, linear) and System B
(bistable, cubic) under the same pulse and the same noise level.
Vectorised over replicates.

## Usage

``` r
simulate_state(
  n = 1L,
  p = state_params(),
  sigma = p$sigma,
  u_scale = 1,
  systems = c("A", "B"),
  seed = NULL
)

# S3 method for class 'state_sim'
summary(object, delta = NULL, ...)

# S3 method for class 'state_sim'
plot(x, ...)
```

## Arguments

- n:

  Number of replicates.

- p:

  A
  [`state_params()`](https://matcasti.github.io/CardioCurveR/reference/state_params.md)
  list.

- sigma:

  Process noise.

- u_scale:

  Multiplier of the pulse.

- systems:

  Which systems to simulate.

- seed:

  Optional random seed.

- object, x:

  A `state_sim` object.

- delta:

  Tolerance in reporting units; defaults to
  [`state_exact()`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md)`$delta`.

- ...:

  Unused.

## Value

An object of class `state_sim`: `time`, and for each system a list with
the matrices `S`, `P` and `distance` (time x replicate; distance in
reporting units), plus `params` and `sigma`.
[`summary()`](https://rdrr.io/r/base/summary.html) gives the
per-replicate descriptors of the manuscript;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
median and the 10-90% band of the distance.

## Examples

``` r
sim <- simulate_state(n = 20, seed = 1)
summary(sim)
#>    system replicate    bl_sd    bl_ac1    D_max returned T_rec transitioned
#> 1       A         1 20.61848 0.9797016 726.8966     TRUE  4.62        FALSE
#> 2       A         2 17.68389 0.9698855 738.7086     TRUE  9.30        FALSE
#> 3       A         3 21.41293 0.9801280 751.2966     TRUE  7.20        FALSE
#> 4       A         4 23.22367 0.9825683 702.9611     TRUE  5.50        FALSE
#> 5       A         5 22.31401 0.9823775 727.9229     TRUE  6.60        FALSE
#> 6       A         6 20.72780 0.9796641 705.3503     TRUE  4.96        FALSE
#> 7       A         7 22.52601 0.9819200 771.6214     TRUE  6.56        FALSE
#> 8       A         8 16.67921 0.9683586 717.7029     TRUE  8.50        FALSE
#> 9       A         9 27.23728 0.9863987 720.3729     TRUE  8.36        FALSE
#> 10      A        10 24.87553 0.9860682 687.6058     TRUE  8.54        FALSE
#> 11      A        11 20.06351 0.9766053 784.8769     TRUE  7.14        FALSE
#> 12      A        12 29.49662 0.9891259 712.6345     TRUE  6.62        FALSE
#> 13      A        13 21.31702 0.9813160 708.6422     TRUE  5.86        FALSE
#> 14      A        14 26.18626 0.9872636 680.7617     TRUE  5.26        FALSE
#> 15      A        15 23.92427 0.9836781 713.4058     TRUE  4.66        FALSE
#> 16      A        16 19.98252 0.9782949 759.7873     TRUE  5.82        FALSE
#> 17      A        17 17.80816 0.9707680 793.6998     TRUE  4.78        FALSE
#> 18      A        18 30.57872 0.9907477 715.8097     TRUE  6.72        FALSE
#> 19      A        19 22.10627 0.9825826 721.9547     TRUE  5.44        FALSE
#> 20      A        20 20.79075 0.9797841 716.8423     TRUE  5.74        FALSE
#> 21      B         1 26.74159 0.9878958 724.7748    FALSE 55.00         TRUE
#> 22      B         2 79.25115 0.9985821 718.7599    FALSE 55.00         TRUE
#> 23      B         3 15.17259 0.9620652 706.5592    FALSE 55.00         TRUE
#> 24      B         4 22.01623 0.9822233 708.0730    FALSE 55.00         TRUE
#> 25      B         5 36.70671 0.9935754 711.1823    FALSE 55.00         TRUE
#> 26      B         6 23.07940 0.9838888 724.5389     TRUE 48.70        FALSE
#> 27      B         7 30.86414 0.9903673 700.2520    FALSE 55.00         TRUE
#> 28      B         8 31.82400 0.9917406 700.2653    FALSE 55.00         TRUE
#> 29      B         9 22.52516 0.9826723 729.0786    FALSE 55.00         TRUE
#> 30      B        10 28.03755 0.9887020 689.8595    FALSE 55.00         TRUE
#> 31      B        11 22.37007 0.9822442 719.0895    FALSE 55.00         TRUE
#> 32      B        12 24.40630 0.9844566 729.0649     TRUE 49.82        FALSE
#> 33      B        13 24.75246 0.9833880 711.6716    FALSE 55.00         TRUE
#> 34      B        14 25.85971 0.9878424 711.4118    FALSE 55.00         TRUE
#> 35      B        15 17.77008 0.9706940 711.1261    FALSE 55.00         TRUE
#> 36      B        16 30.60433 0.9905751 719.3940    FALSE 55.00         TRUE
#> 37      B        17 16.49098 0.9661635 703.7916    FALSE 55.00         TRUE
#> 38      B        18 17.19075 0.9695000 726.6250    FALSE 55.00         TRUE
#> 39      B        19 17.46408 0.9727633 730.3976    FALSE 55.00         TRUE
#> 40      B        20 20.49250 0.9775999 718.2112    FALSE 55.00         TRUE
```
