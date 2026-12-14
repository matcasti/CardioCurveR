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
#> 1  alpha       799 [795, 803]       801 [796, 806]
#> 2   beta    -380 [-389, -370]    -381 [-391, -370]
#> 3      c 0.852 [0.839, 0.866]  0.847 [0.833, 0.86]
#> 4 lambda    -3 [-3.23, -2.76] -2.97 [-3.25, -2.69]
#> 5    phi -2.02 [-2.19, -1.85]    -2 [-2.16, -1.83]
#> 6    tau       6 [5.97, 6.03]    5.99 [5.96, 6.03]
#> 7  delta    2.99 [2.92, 3.05]       3 [2.93, 3.06]
cat(fit_table(fits, format = "markdown"), sep = "\n")
#> | Parameter | Participant 1 | Participant 2 |
#> |---|---|---|
#> | alpha | 799 [795, 803] | 801 [796, 806] |
#> | beta | -380 [-389, -370] | -381 [-391, -370] |
#> | c | 0.852 [0.839, 0.866] | 0.847 [0.833, 0.86] |
#> | lambda | -3 [-3.23, -2.76] | -2.97 [-3.25, -2.69] |
#> | phi | -2.02 [-2.19, -1.85] | -2 [-2.16, -1.83] |
#> | tau | 6 [5.97, 6.03] | 5.99 [5.96, 6.03] |
#> | delta | 2.99 [2.92, 3.05] | 3 [2.93, 3.06] |
#> 
#> Values are estimate [95% CI].

# long format, for a group analysis
head(fit_table(fits, format = "long"))
#>           model   term     estimate   std_error     conf_low    conf_high
#> 1 Participant 1  alpha  799.0597421 2.244649890  794.6603091  803.4591750
#> 2 Participant 1   beta -379.7817318 4.763216265 -389.1174641 -370.4459994
#> 3 Participant 1      c    0.8524229 0.006794671    0.8391056    0.8657402
#> 4 Participant 1 lambda   -2.9956729 0.118825729   -3.2285670   -2.7627788
#> 5 Participant 1    phi   -2.0153414 0.086902890   -2.1856679   -1.8450149
#> 6 Participant 1    tau    5.9982736 0.014497033    5.9698600    6.0266873
```
