# Simulate the STATE model

Euler-Maruyama simulation of System A (monostable, linear) and System B
(bistable, cubic) under the same pulse and the same noise level.
Vectorised over replicates.

## Usage

``` r
# S3 method for class 'state_sim'
tidy_fit(x, conf_level = 0.95, ...)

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

- conf_level:

  Not used; kept for the shape of
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md).

- ...:

  Unused.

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

## Value

An object of class `state_sim`: `time`, and for each system a list with
the matrices `S`, `P` and `distance` (time x replicate; distance in
reporting units), plus `params` and `sigma`.
[`summary()`](https://rdrr.io/r/base/summary.html) gives the
per-replicate descriptors of the manuscript;
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) draws the
median and the 10-90% band of the distance.

## See also

[`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md),
[`state_params()`](https://matcasti.github.io/CardioCurveR/reference/state_params.md),
[`state_landscape()`](https://matcasti.github.io/CardioCurveR/reference/state_landscape.md).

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
plot(sim)


# More noise in the latent state
summary(simulate_state(n = 20, sigma = 0.25, seed = 1))
#>    system replicate     bl_sd    bl_ac1    D_max returned T_rec transitioned
#> 1       A         1  52.14159 0.9802194 813.7494     TRUE  1.42        FALSE
#> 2       A         2  44.27933 0.9699969 847.9584     TRUE  3.70        FALSE
#> 3       A         3  53.55044 0.9800957 867.1990     TRUE  5.28        FALSE
#> 4       A         4  58.43131 0.9827986 752.8897     TRUE  3.46        FALSE
#> 5       A         5  55.51601 0.9820706 834.3429     TRUE  3.76        FALSE
#> 6       A         6  51.30620 0.9792519 754.1832     TRUE  1.78        FALSE
#> 7       A         7  56.64874 0.9821417 923.7601     TRUE  4.06        FALSE
#> 8       A         8  41.53150 0.9680982 788.1314     TRUE  1.92        FALSE
#> 9       A         9  67.91442 0.9863425 827.4713     TRUE  2.90        FALSE
#> 10      A        10  61.51281 0.9856636 711.1734     TRUE  5.36        FALSE
#> 11      A        11  50.64111 0.9769734 956.9368     TRUE  6.24        FALSE
#> 12      A        12  73.95781 0.9891922 802.7996     TRUE  3.20        FALSE
#> 13      A        13  53.47420 0.9814366 792.6966     TRUE  2.40        FALSE
#> 14      A        14  65.05846 0.9870917 770.2127     TRUE  0.36        FALSE
#> 15      A        15  59.02566 0.9832472 781.3017     TRUE  3.20        FALSE
#> 16      A        16  49.75792 0.9779639 906.6086     TRUE  1.06        FALSE
#> 17      A        17  44.80397 0.9714040 991.4002     TRUE  0.02        FALSE
#> 18      A        18  76.96526 0.9908977 793.4914     TRUE  2.60        FALSE
#> 19      A        19  55.25817 0.9824965 794.4440     TRUE  2.66        FALSE
#> 20      A        20  52.18203 0.9800298 781.3913     TRUE  1.82        FALSE
#> 21      B         1 131.29878 0.9969288 846.1130     TRUE 21.06         TRUE
#> 22      B         2 146.95445 0.9974478 786.7934     TRUE 28.98        FALSE
#> 23      B         3  49.59806 0.9776868 758.6449     TRUE  3.22         TRUE
#> 24      B         4  79.32448 0.9913146 763.2622     TRUE  2.10         TRUE
#> 25      B         5 129.60632 0.9967646 772.9875     TRUE  8.48         TRUE
#> 26      B         6  58.60817 0.9842817 801.4082     TRUE 26.00         TRUE
#> 27      B         7 115.89391 0.9957213 744.0019     TRUE 11.28         TRUE
#> 28      B         8 107.92623 0.9950138 757.9771     TRUE  2.76         TRUE
#> 29      B         9  79.51545 0.9910950 815.9730     TRUE 24.38         TRUE
#> 30      B        10  68.08047 0.9880061 719.2920     TRUE 22.62         TRUE
#> 31      B        11 121.33726 0.9962062 792.0743     TRUE  9.44        FALSE
#> 32      B        12 131.97509 0.9967063 814.3839     TRUE  8.02        FALSE
#> 33      B        13  52.97716 0.9778409 772.0823     TRUE 12.94         TRUE
#> 34      B        14 128.06434 0.9967933 766.5793     TRUE 14.48         TRUE
#> 35      B        15  47.93689 0.9746621 802.7982     TRUE 16.84        FALSE
#> 36      B        16 140.18728 0.9971857 787.7707     TRUE 18.32        FALSE
#> 37      B        17  40.75059 0.9655318 749.5832     TRUE 10.18        FALSE
#> 38      B        18  38.49539 0.9625537 803.3556     TRUE 20.10        FALSE
#> 39      B        19  52.60399 0.9816000 820.6339     TRUE 17.00        FALSE
#> 40      B        20  60.29948 0.9837734 792.5987     TRUE 20.52         TRUE

# A stronger challenge: a larger forcing of the stress state
p <- state_params(u_S = 0.8)
summary(simulate_state(n = 20, p = p, seed = 1))
#>    system replicate    bl_sd    bl_ac1     D_max returned T_rec transitioned
#> 1       A         1 20.61848 0.9797016 1084.9936     TRUE  6.78        FALSE
#> 2       A         2 17.68389 0.9698855 1099.7808     TRUE  9.70        FALSE
#> 3       A         3 21.41293 0.9801280 1112.8659     TRUE  8.00        FALSE
#> 4       A         4 23.22367 0.9825683 1067.1880     TRUE  7.44        FALSE
#> 5       A         5 22.31401 0.9823775 1079.1533     TRUE  8.22        FALSE
#> 6       A         6 20.72780 0.9796641 1069.4761     TRUE  7.02        FALSE
#> 7       A         7 22.52601 0.9819200 1133.6098     TRUE  7.80        FALSE
#> 8       A         8 16.67921 0.9683586 1078.3380     TRUE 10.56        FALSE
#> 9       A         9 27.23728 0.9863987 1076.8530     TRUE 11.78        FALSE
#> 10      A        10 24.87553 0.9860682 1051.4241     TRUE  9.68        FALSE
#> 11      A        11 20.06351 0.9766053 1146.0675     TRUE  8.12        FALSE
#> 12      A        12 29.49662 0.9891259 1073.1499     TRUE  7.74        FALSE
#> 13      A        13 21.31702 0.9813160 1062.3308     TRUE  6.94        FALSE
#> 14      A        14 26.18626 0.9872636 1013.7586     TRUE  8.70        FALSE
#> 15      A        15 23.92427 0.9836781 1072.8716     TRUE  7.48        FALSE
#> 16      A        16 19.98252 0.9782949 1115.9374     TRUE  6.96        FALSE
#> 17      A        17 17.80816 0.9707680 1149.9823     TRUE  6.20        FALSE
#> 18      A        18 30.57872 0.9907477 1072.4788     TRUE  8.96        FALSE
#> 19      A        19 22.10627 0.9825826 1083.7325     TRUE  8.68        FALSE
#> 20      A        20 20.79075 0.9797841 1080.4205     TRUE  6.64        FALSE
#> 21      B         1 26.74159 0.9878958  781.7774    FALSE 55.00         TRUE
#> 22      B         2 79.25115 0.9985821  771.1189    FALSE 55.00         TRUE
#> 23      B         3 15.17259 0.9620652  759.6924    FALSE 55.00         TRUE
#> 24      B         4 22.01623 0.9822233  762.2054    FALSE 55.00         TRUE
#> 25      B         5 36.70671 0.9935754  769.3397    FALSE 55.00         TRUE
#> 26      B         6 23.07940 0.9838888  782.7157     TRUE 48.70        FALSE
#> 27      B         7 30.86414 0.9903673  761.1973    FALSE 55.00         TRUE
#> 28      B         8 31.82400 0.9917406  754.4501    FALSE 55.00         TRUE
#> 29      B         9 22.52516 0.9826723  787.0293    FALSE 55.00         TRUE
#> 30      B        10 28.03755 0.9887020  748.3920    FALSE 55.00         TRUE
#> 31      B        11 22.37007 0.9822442  776.5050    FALSE 55.00         TRUE
#> 32      B        12 24.40630 0.9844566  782.6395     TRUE 49.82        FALSE
#> 33      B        13 24.75246 0.9833880  766.0727    FALSE 55.00         TRUE
#> 34      B        14 25.85971 0.9878424  762.0806    FALSE 55.00         TRUE
#> 35      B        15 17.77008 0.9706940  767.6637    FALSE 55.00         TRUE
#> 36      B        16 30.60433 0.9905751  771.5420    FALSE 55.00         TRUE
#> 37      B        17 16.49098 0.9661635  762.3761    FALSE 55.00         TRUE
#> 38      B        18 17.19075 0.9695000  776.6227    FALSE 55.00         TRUE
#> 39      B        19 17.46408 0.9727633  783.8641    FALSE 55.00         TRUE
#> 40      B        20 20.49250 0.9775999  771.4818    FALSE 55.00         TRUE
```
