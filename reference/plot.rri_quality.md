# Plot quality checks

Draws the result of
[`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md):
the share of beats flagged as artifacts against the length of each
recording, with the limits as dashed lines, so that the recordings that
fail stand out.

## Usage

``` r
# S3 method for class 'rri_quality'
plot(x, ...)
```

## Arguments

- x:

  A table from
  [`quality_rri()`](https://matcasti.github.io/CardioCurveR/reference/quality_rri.md),
  one row or many (for example from
  [`rri_batch()`](https://matcasti.github.io/CardioCurveR/reference/rri_batch.md)
  with `fun = quality_rri`).

- ...:

  Not used.

## Value

A ggplot object.

## Examples

``` r
q <- do.call(rbind, lapply(1:6, function(i)
  quality_rri(simulate_rri(duration = 3 + 2 * i, artifacts = 0.01 * i, seed = i))))
plot(q)
```
