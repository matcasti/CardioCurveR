# Exact results of the STATE model

`state_landscape()` evaluates the drift, its slope and the potential of
the resting coordinate on a grid. `state_exact()` returns the
closed-form and quadrature results: the resting rate, the critical
constant forcing that removes the resting basin, the mean first-passage
time from rest to the saddle, the stationary covariance of System A
(Lyapunov equation) and the a-priori tolerance \\\delta\\ (the
`q`-quantile of the stationary distance of System A, in reporting
units).

## Usage

``` r
# S3 method for class 'state_landscape'
plot(x, ...)

state_landscape(p = state_params(), S = seq(-0.5, 1.6, length.out = 401))

state_exact(p = state_params(), sigma = p$sigma, q = 0.999)
```

## Arguments

- x:

  A `state_landscape` table.

- ...:

  Not used.

- p:

  A
  [`state_params()`](https://matcasti.github.io/CardioCurveR/reference/state_params.md)
  list.

- S:

  Grid of the resting coordinate.

- sigma:

  Process noise.

- q:

  Coverage of the tolerance.

## Value

`state_landscape()`: a data frame of class `state_landscape` with `S`,
`drift`, `slope` and `potential`, which has a
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) method.
`state_exact()`: a list.

## See also

[`state_params()`](https://matcasti.github.io/CardioCurveR/reference/state_params.md),
[`simulate_state()`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md).

## Examples

``` r
p <- state_params()
head(state_landscape(p))
#>          S     drift     slope  potential
#> 1 -0.50000 0.3553000 -1.242600 0.06863750
#> 2 -0.49475 0.3488109 -1.229464 0.06678924
#> 3 -0.48950 0.3423905 -1.216392 0.06497487
#> 4 -0.48425 0.3360386 -1.203382 0.06319402
#> 5 -0.47900 0.3297549 -1.190435 0.06144634
#> 6 -0.47375 0.3235390 -1.177551 0.05973147
plot(state_landscape(p))

state_exact(p)
#> $lambda_rest
#> [1] 0.2736
#> 
#> $critical_forcing
#> [1] 0.03159261
#> 
#> $mfpt
#> [1] 216.8975
#> 
#> $stationary_cov
#>              [,1]         [,2]
#> [1,]  0.018274854 -0.005820017
#> [2,] -0.005820017  0.013326675
#> 
#> $delta
#> [1] 150.72
#> 
```
