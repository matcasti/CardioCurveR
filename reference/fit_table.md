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
#> 2   beta    -364 [-371, -356]    -362 [-371, -353]
#> 3      c 0.875 [0.863, 0.888] 0.883 [0.871, 0.895]
#> 4 lambda -2.95 [-3.17, -2.72] -2.86 [-3.07, -2.65]
#> 5    phi -2.26 [-2.44, -2.08]    -2 [-2.17, -1.82]
#> 6    tau    5.95 [5.92, 5.97]       5.97 [5.95, 6]
#> 7  delta        3.05 [3, 3.1]    2.97 [2.92, 3.03]
cat(fit_table(fits, format = "markdown"), sep = "\n")
#> | Parameter | Participant 1 | Participant 2 |
#> |---|---|---|
#> | alpha | 790 [786, 793] | 779 [775, 782] |
#> | beta | -364 [-371, -356] | -362 [-371, -353] |
#> | c | 0.875 [0.863, 0.888] | 0.883 [0.871, 0.895] |
#> | lambda | -2.95 [-3.17, -2.72] | -2.86 [-3.07, -2.65] |
#> | phi | -2.26 [-2.44, -2.08] | -2 [-2.17, -1.82] |
#> | tau | 5.95 [5.92, 5.97] | 5.97 [5.95, 6] |
#> | delta | 3.05 [3, 3.1] | 2.97 [2.92, 3.03] |
#> 
#> Values are estimate [95% CI].

# long format, for a group analysis
head(fit_table(fits, format = "long"))
#>           model   term     estimate   std_error    conf_low    conf_high
#> 1 Participant 1  alpha  789.5350171 1.889239692  785.832175  793.2378589
#> 2 Participant 1   beta -363.9328774 3.843776369 -371.466541 -356.3992141
#> 3 Participant 1      c    0.8752995 0.006321771    0.862909    0.8876899
#> 4 Participant 1 lambda   -2.9452006 0.115849359   -3.172261   -2.7181401
#> 5 Participant 1    phi   -2.2640076 0.091623029   -2.443585   -2.0844297
#> 6 Participant 1    tau    5.9458277 0.014519421    5.917370    5.9742852
```
