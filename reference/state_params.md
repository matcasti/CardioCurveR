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

## Examples

``` r
state_params(sigma = 0.15)
#> <state_params>
#>   scale      dt   t_max P_start   P_end     u_S     u_P     k_S       a       b 
#>  300.00    0.02  100.00   25.00   45.00    0.50   -0.20    0.38    0.60    1.20 
#>     k_P   gamma   sigma     tau     win 
#>    0.48    0.50    0.15    5.00   25.00 
```
