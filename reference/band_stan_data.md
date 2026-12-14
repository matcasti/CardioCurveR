# Data for the Bayesian BAND model in Stan

Builds the data list of the full generative BAND model shipped in
`system.file("stan", "band.stan", package = "CardioCurveR")`: the
oscillator frequencies of each band and the timing priors taken from a
dual-logistic fit, as in the BAND paper. Compile and sample it with
`cmdstanr` or `rstan`, which are not required by CardioCurveR.

## Usage

``` r
band_stan_data(
  x,
  n_sin = 50L,
  bands = list(vlf = c(0.003, 0.039), lf = c(0.04, 0.149), hf = c(0.15, 0.4)),
  ...
)
```

## Arguments

- x:

  An `rri` object, a data frame, or an `RRi_fit`.

- n_sin:

  Number of sinusoids per band.

- bands:

  Three frequency bands (VLF, LF, HF), in Hz.

- ...:

  Passed to
  [`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
  when `x` is not an `RRi_fit`.

## Value

A named list ready for Stan.

## Examples

``` r
d <- band_stan_data(as_rri(sim_RRi, time_unit = "min"), n_sin = 10)
str(d, max.level = 1)
#> List of 9
#>  $ N        : int 2001
#>  $ t        : num [1:2001] 0 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 ...
#>  $ RR       : num [1:2001] 1312 788 878 804 806 ...
#>  $ N_sin    : int 10
#>  $ freqs    :List of 3
#>  $ tau_mu   : num 5.97
#>  $ delta_mu : num 3.02
#>  $ lambda_mu: num 3.11
#>  $ phi_mu   : num 1.8
if (FALSE) { # \dontrun{
mod <- cmdstanr::cmdstan_model(system.file("stan", "band.stan", package = "CardioCurveR"))
fit <- mod$sample(data = d, init = 0)
} # }
```
