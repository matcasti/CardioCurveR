# Comparing groups

Most studies do not stop at one curve: they ask whether a group recovers
faster, whether training changes the response, or whether age matters.
CardioCurveR answers these questions in two ways.

| Approach | Function | When to use it |
|----|----|----|
| Fit each recording, then compare its parameters | [`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md), [`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md) | The usual two-stage analysis; quick, transparent, works with any model |
| Fit everyone at once with random effects | [`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md) | Short or noisy recordings, or when you want group effects on the curve itself |

Both take the recordings as a named list, a folder of files or a long
data frame, plus a design table with one row per recording.

## A small study

Here twelve participants did the same exercise test, six in a control
group and six after a training programme that speeds up recovery (a
steeper `phi`).

``` r

set.seed(1)
group <- rep(c("Control", "Training"), each = 6)
recs <- lapply(seq_along(group), function(i) {
  simulate_rri(duration = 15, seed = i, artifacts = 0.005,
               params = c(alpha = rnorm(1, 820, 30), beta = rnorm(1, -330, 25), c = 0.85,
                          lambda = -3, phi = if (group[i] == "Training") -3 else -1.6,
                          tau = 6, delta = 3))
})
names(recs) <- sprintf("P%02d", seq_along(recs))
design <- data.frame(id = names(recs), group = group, age = round(runif(12, 55, 75)))
head(design, 3)
#>    id   group age
#> 1 P01 Control  58
#> 2 P02 Control  61
#> 3 P03 Control  72
```

## Step 1: fit every recording

[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
cleans each recording, fits the model and returns one row of parameters
per recording, joined to the design. A recording that cannot be fitted
is reported, not fatal.

``` r

cf <- fit_cohort(recs, design, progress = FALSE)
cf
#> <cohort_fit> dual-logistic model on 12 recordings (12 fitted)
#>   design:    group, age
#>   mean (SD): alpha 824 (29.1), beta -343 (21.7), c 0.849 (0.00509), lambda -3.02 (0.0762), phi -2.36 (0.803), tau 6.00 (0.00837), delta 2.99 (0.0159)
head(as.data.frame(cf), 3)
#>    id   group age    alpha      beta         c    lambda       phi      tau
#> 1 P01 Control  58 800.3662 -326.7556 0.8554947 -2.968131 -1.596930 5.998774
#> 2 P02 Control  61 835.4890 -342.9689 0.8448234 -2.913286 -1.602493 5.992067
#> 3 P03 Control  72 852.5519 -376.9389 0.8490298 -2.994922 -1.613366 5.995693
#>      delta
#> 1 2.974908
#> 2 2.982487
#> 3 2.999067
```

Two figures show what was fitted: the mean curve of each group, and
every parameter with one point per participant.

``` r

plot(cf, group = "group")
```

![](group-comparisons_files/figure-html/unnamed-chunk-4-1.svg)

``` r

plot_parameters(cf, group = "group")
```

![](group-comparisons_files/figure-html/unnamed-chunk-5-1.svg)

Other models work the same way: `model = "hrr"` gives the classic heart
rate recovery indices, `model = "band"` the BAND parameters, and any
function that returns a fit with a
[`tidy_fit()`](https://matcasti.github.io/CardioCurveR/reference/tidy_fit.md)
method is accepted.

## Step 2: compare the parameters

[`compare_groups()`](https://matcasti.github.io/CardioCurveR/reference/compare_groups.md)
fits one model per parameter (a linear model by default) and adjusts the
p-values for the number of parameters compared (Holm, 1979). Covariates
go in the formula.

``` r

cmp <- compare_groups(cf, ~ group + age)
cmp
#> <group_comparison> linear model: value ~group + age
#>  parameter term          estimate  95% CI                p      p (holm)
#>  alpha     groupTraining 13.8      [-35.3, 62.9]         0.541  1.000   
#>  alpha     age           -0.0357   [-3.38, 3.31]         0.981  1.000   
#>  beta      groupTraining 28.3      [-2.25, 58.9]         0.066  0.394   
#>  beta      age           -0.677    [-2.76, 1.40]         0.480  1.000   
#>  c         groupTraining -0.000544 [-0.00908, 0.00799]   0.888  1.000   
#>  c         age           -0.000151 [-0.000732, 0.000431] 0.572  1.000   
#>  lambda    groupTraining -0.0724   [-0.192, 0.0476]      0.205  1.000   
#>  lambda    age           0.00181   [-0.00637, 0.00998]   0.629  1.000   
#>  phi       groupTraining -1.55     [-1.70, -1.40]        <0.001 <0.001  
#>  phi       age           0.00309   [-0.00720, 0.0134]    0.514  1.000   
#>  tau       groupTraining -0.00431  [-0.0182, 0.00954]    0.499  1.000   
#>  tau       age           0.000387  [-0.000556, 0.00133]  0.377  1.000   
#>  delta     groupTraining 0.0130    [-0.00962, 0.0355]    0.226  1.000   
#>  delta     age           0.000453  [-0.00109, 0.00199]   0.522  1.000
```

The forest plot puts every difference on its own scale; filled points
are those that remain significant after adjustment.

``` r

plot(cmp)
```

![](group-comparisons_files/figure-html/unnamed-chunk-7-1.svg)

### Repeated measures

When each participant is recorded more than once (before and after a
programme, or on several days), give the participant as a random effect.
The model is then fitted with
[`nlme::lme()`](https://rdrr.io/pkg/nlme/man/lme.html) (Pinheiro and
Bates, 2000).

``` r

pre_post <- c(recs[1:6], lapply(1:6, function(i) simulate_rri(
  duration = 15, seed = 100 + i, artifacts = 0.005,
  params = c(alpha = 820, beta = -330, c = 0.85, lambda = -3, phi = -2.8, tau = 6, delta = 3))))
names(pre_post) <- sprintf("R%02d", 1:12)
pp_design <- data.frame(id = names(pre_post), participant = rep(sprintf("S%d", 1:6), 2),
                        session = rep(c("pre", "post"), each = 6))
pp_design$session <- factor(pp_design$session, levels = c("pre", "post"))
pp <- fit_cohort(pre_post, pp_design, progress = FALSE)
compare_groups(pp, ~ session, random = ~ 1 | participant, parameters = c("phi", "tau", "delta"))
#> <group_comparison> linear mixed model: value ~session, random ~1 | participant
#>  parameter term        estimate 95% CI             p      p (holm)
#>  phi       sessionpost -1.19    [-1.27, -1.11]     <0.001 <0.001  
#>  tau       sessionpost -0.00423 [-0.0206, 0.0121]  0.535  0.535   
#>  delta     sessionpost 0.0181   [-0.00618, 0.0423] 0.114  0.227
```

## One mixed model for the whole study

[`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
fits the dual-logistic curve to all recordings at once, as a nonlinear
mixed model (Lindstrom and Bates, 1990): each parameter has a fixed
effect for the design and a random effect per participant. Weak
recordings borrow strength from the rest, and the group difference is
estimated on the curve itself rather than on twelve separate fits. Beats
are averaged into 5-second bins first to keep it fast.

``` r

mm <- fit_mixed_curve(recs, design, fixed = ~ group, progress = FALSE)
mm
#> <mixed_curve> dual-logistic mixed model, 12 recordings, fixed ~group
#>   random effects on: alpha, beta, c, lambda, phi, tau, delta
#>   2160 bins of 5 s, residual SD 17.1 ms
#>  term                 estimate 95% CI            p     
#>  alpha.(Intercept)    818      [793, 843]        <0.001
#>  alpha.groupTraining  13.5     [-21.8, 48.7]     0.414 
#>  beta.(Intercept)     -355     [-375, -335]      <0.001
#>  beta.groupTraining   23.5     [-2.44, 49.4]     0.071 
#>  c.(Intercept)        0.851    [0.841, 0.861]    <0.001
#>  c.groupTraining      -0.00154 [-0.0148, 0.0117] 0.801 
#>  lambda.(Intercept)   -2.99    [-3.19, -2.78]    <0.001
#>  lambda.groupTraining -0.0678  [-0.352, 0.216]   0.607 
#>  phi.(Intercept)      -1.58    [-1.70, -1.46]    <0.001
#>  phi.groupTraining    -1.54    [-1.81, -1.28]    <0.001
#>  tau.(Intercept)      6.00     [5.97, 6.03]      <0.001
#>  tau.groupTraining    -0.00390 [-0.0423, 0.0345] 0.825 
#>  delta.(Intercept)    2.98     [2.89, 3.07]      <0.001
#>  delta.groupTraining  0.0192   [-0.0794, 0.118]  0.673
```

``` r

plot(mm)
```

![](group-comparisons_files/figure-html/unnamed-chunk-10-1.svg)

## For the paper

[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
writes the paragraph that describes what was done, with the references,
for any of these objects.

``` r

methods_text(cf, cmp)
#> Analyses were performed in R version 4.6.2 (R Core Team, 2026) with the
#> CardioCurveR package version 2.0.0 (Castillo-Aguilar et al., 2025). Each
#> recording was fitted separately with the dual-logistic model
#> (Castillo-Aguilar et al., 2025); 12 of 12 recordings were fitted, and their
#> parameters were carried to a second-stage analysis. Each of the 7 parameters
#> was regressed on the design with a linear model on group and age, and
#> p-values were adjusted across parameters with the Holm method (Holm, 1979).
#> 
#> References
#> R Core Team (2026). R: A language and environment for statistical computing.
#>     R Foundation for Statistical Computing, Vienna, Austria.
#>     https://www.R-project.org/
#> Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
#>     (2025). Enhancing cardiovascular monitoring: a non-linear model for
#>     characterizing RR interval fluctuations in exercise and recovery.
#>     Scientific Reports, 15, 8628. https://doi.org/10.1038/s41598-025-93654-6
#> Holm, S. (1979). A simple sequentially rejective multiple test procedure.
#>     Scandinavian Journal of Statistics, 6(2), 65-70.
#>     https://www.jstor.org/stable/4615733
```

## References

- Holm, S. (1979). A simple sequentially rejective multiple test
  procedure. *Scandinavian Journal of Statistics*, 6(2), 65–70.
  <https://www.jstor.org/stable/4615733>
- Lindstrom, M. J., & Bates, D. M. (1990). Nonlinear mixed effects
  models for repeated measures data. *Biometrics*, 46(3), 673–687.
  <https://doi.org/10.2307/2532087>
- Pinheiro, J. C., & Bates, D. M. (2000). *Mixed-effects models in S and
  S-PLUS*. Springer. <https://doi.org/10.1007/b98882>
