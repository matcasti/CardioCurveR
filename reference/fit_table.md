# A parameter table ready for a paper

Formats the parameters of one fit, or of several fits side by side (for
instance one per participant or condition), as "estimate \[low, high\]".

## Usage

``` r
fit_table(
  ...,
  digits = 3,
  conf_level = 0.95,
  format = c("wide", "long", "markdown"),
  terms = NULL
)
```

## Arguments

- ...:

  One or more fitted models (see
  [`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)),
  or a single (named) list of them. Names become column headers.

- digits:

  Significant digits kept for each number.

- conf_level:

  Confidence level of the intervals.

- format:

  `"wide"` (one column per fit), `"long"` (one row per fit and
  parameter, numbers unformatted, ready for further analysis) or
  `"markdown"` (a character vector of a Markdown table, to paste into a
  report or print with `cat(sep = "\n")`).

- terms:

  Optional subset of parameter names, in the order wanted.

## Value

A data frame (`"wide"`, `"long"`) or a character vector (`"markdown"`).

## See also

[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md),
[`compare_fits()`](https://matcasti.github.io/CardioCurveR/reference/compare_fits.md).

## Examples

``` r
fits <- lapply(1:2, function(s) estimate_RRi_curve(clean_rri(simulate_rri(seed = s))))
names(fits) <- c("Participant 1", "Participant 2")
fit_table(fits)
#>     term        Participant 1        Participant 2
#> 1  alpha       790 [786, 793]       779 [775, 782]
#> 2   beta    -364 [-372, -356]    -362 [-371, -353]
#> 3      c 0.875 [0.863, 0.888] 0.883 [0.871, 0.895]
#> 4 lambda -2.94 [-3.17, -2.72] -2.86 [-3.07, -2.65]
#> 5    phi -2.26 [-2.44, -2.08]    -2 [-2.17, -1.82]
#> 6    tau    5.95 [5.92, 5.97]       5.97 [5.95, 6]
#> 7  delta        3.05 [3, 3.1]    2.97 [2.92, 3.03]
cat(fit_table(fits, format = "markdown"), sep = "\n")
#> | Parameter | Participant 1 | Participant 2 |
#> |---|---|---|
#> | alpha | 790 [786, 793] | 779 [775, 782] |
#> | beta | -364 [-372, -356] | -362 [-371, -353] |
#> | c | 0.875 [0.863, 0.888] | 0.883 [0.871, 0.895] |
#> | lambda | -2.94 [-3.17, -2.72] | -2.86 [-3.07, -2.65] |
#> | phi | -2.26 [-2.44, -2.08] | -2 [-2.17, -1.82] |
#> | tau | 5.95 [5.92, 5.97] | 5.97 [5.95, 6] |
#> | delta | 3.05 [3, 3.1] | 2.97 [2.92, 3.03] |
#> 
#> Values are estimate [95% CI].

# long format, for a group analysis
head(fit_table(fits, format = "long"))
#>           model   term     estimate   std_error     conf_low   conf_high
#> 1 Participant 1  alpha  789.5485428 1.889454831  785.8452794  793.251806
#> 2 Participant 1   beta -364.0032748 3.848178349 -371.5455657 -356.460984
#> 3 Participant 1      c    0.8752946 0.006321233    0.8629052    0.887684
#> 4 Participant 1 lambda   -2.9432492 0.115768169   -3.1701506   -2.716348
#> 5 Participant 1    phi   -2.2629645 0.091584866   -2.4424675   -2.083461
#> 6 Participant 1    tau    5.9458840 0.014526287    5.9174130    5.974355
```
