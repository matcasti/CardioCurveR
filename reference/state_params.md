# STATE model parameters

Default parameters of the STATE latent model. The resting coordinate
\\S\\ follows a cubic drift \\-k_S S (S-a)(S-b)\\ with roots at rest
(0), a saddle (`a`) and a stress state (`b`) in the bistable System B,
or its linearisation \\-\lambda S\\, \\\lambda = k_S a b\\, in the
monostable System A. The second coordinate relaxes as \\dP = -k_P (P +
\gamma S)\\dt\\. A pulse (`u_S`, `u_P`) acts between `P_start` and
`P_end`.

## Usage

``` r
state_params(...)
```

## Arguments

- ...:

  Values that replace the defaults, by name.

## Value

A named list of class `state_params`.

## See also

[`simulate_state()`](https://matcasti.github.io/CardioCurveR/reference/simulate_state.md),
[`state_recovery()`](https://matcasti.github.io/CardioCurveR/reference/state_recovery.md).

## Examples

``` r
state_params(sigma = 0.15)
#> <state_params>
#>   scale      dt   t_max P_start   P_end     u_S     u_P     k_S       a       b 
#>  300.00    0.02  100.00   25.00   45.00    0.50   -0.20    0.38    0.60    1.20 
#>     k_P   gamma   sigma     tau     win 
#>    0.48    0.50    0.15    5.00   25.00 

# All the defaults
str(state_params())
#> List of 15
#>  $ scale  : num 300
#>  $ dt     : num 0.02
#>  $ t_max  : num 100
#>  $ P_start: num 25
#>  $ P_end  : num 45
#>  $ u_S    : num 0.5
#>  $ u_P    : num -0.2
#>  $ k_S    : num 0.38
#>  $ a      : num 0.6
#>  $ b      : num 1.2
#>  $ k_P    : num 0.48
#>  $ gamma  : num 0.5
#>  $ sigma  : num 0.1
#>  $ tau    : num 5
#>  $ win    : num 25
#>  - attr(*, "class")= chr "state_params"

# Exact quantities (recovery rate, critical forcing, mean escape time)
state_exact(state_params(a = 0.5))
#> $lambda_rest
#> [1] 0.228
#> 
#> $critical_forcing
#> [1] 0.02294056
#> 
#> $mfpt
#> [1] 89.90314
#> 
#> $stationary_cov
#>              [,1]         [,2]
#> [1,]  0.021929825 -0.007433839
#> [2,] -0.007433839  0.014133586
#> 
#> $delta
#> [1] 163.8921
#> 
```
