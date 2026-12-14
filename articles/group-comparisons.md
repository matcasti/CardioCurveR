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

The package ships a simulated study, `sim_cohort`: ten participants did
the same exercise test before and after eight weeks, five as controls
and five in a training programme. Each recording was generated beat by
beat with the SPARK model, and training gave a longer resting RR
interval and a faster, fuller recovery. It is a long data frame, one row
per beat, with the design next to the beats.

``` r

head(sim_cohort, 3)
#>        id participant   group session age  time   RRi
#> 1 P01_pre         P01 Control     pre  23 0.000 846.4
#> 2 P01_pre         P01 Control     pre  23 0.846 875.6
#> 3 P01_pre         P01 Control     pre  23 1.722 919.6
design <- unique(sim_cohort[c("id", "participant", "group", "session", "age")])
head(design, 4)
#>            id participant   group session age
#> 1     P01_pre         P01 Control     pre  23
#> 1280 P01_post         P01 Control    post  23
#> 2549  P02_pre         P02 Control     pre  26
#> 3820 P02_post         P02 Control    post  26
```

We start with the recordings after the programme.

``` r

post <- subset(sim_cohort, session == "post")
post_design <- subset(design, session == "post")
```

## Step 1: fit every recording

[`fit_cohort()`](https://matcasti.github.io/CardioCurveR/reference/fit_cohort.md)
cleans each recording, fits the model and returns one row of parameters
per recording, joined to the design. A recording that cannot be fitted
is reported, not fatal.

``` r

cf <- fit_cohort(post, post_design, progress = FALSE)
cf
#> <cohort_fit> dual-logistic model on 10 recordings (10 fitted)
#>   design:    participant, group, session, age
#>   mean (SD): alpha 867 (35.7), beta -398 (55.7), c 0.858 (0.0695), lambda -3.07 (0.705), phi -2.00 (0.662), tau 4.90 (0.276), delta 2.80 (0.336)
head(as.data.frame(cf), 3)
#>         id participant   group session age    alpha      beta         c
#> 1 P01_post         P01 Control    post  23 854.1344 -430.4162 0.7855049
#> 2 P02_post         P02 Control    post  26 849.9557 -371.4525 0.7609096
#> 3 P03_post         P03 Control    post  24 809.1761 -432.7378 0.8479282
#>      lambda       phi      tau    delta
#> 1 -3.246122 -1.422381 4.738185 2.741013
#> 2 -3.262898 -1.844815 5.502530 3.211482
#> 3 -1.870086 -1.276807 5.012874 2.336454
```

Two figures show what was fitted: the mean curve of each group, and
every parameter with one point per participant.

``` r

plot(cf, group = "group")
```

![](group-comparisons_files/figure-html/unnamed-chunk-5-1.svg)

``` r

plot_parameters(cf, group = "group")
```

![](group-comparisons_files/figure-html/unnamed-chunk-6-1.svg)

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
#>  parameter term          estimate  95% CI              p     p (holm)
#>  alpha     groupTraining -2.93     [-71.7, 65.9]       0.923 0.923   
#>  alpha     age           2.81      [-5.21, 10.8]       0.434 1.000   
#>  beta      groupTraining 96.5      [29.3, 164]         0.011 0.057   
#>  beta      age           -9.76     [-17.6, -1.93]      0.021 0.150   
#>  c         groupTraining 0.110     [0.0496, 0.170]     0.004 0.021   
#>  c         age           0.00186   [-0.00517, 0.00888] 0.552 1.000   
#>  lambda    groupTraining -0.944    [-2.08, 0.189]      0.089 0.358   
#>  lambda    age           0.0293    [-0.103, 0.161]     0.616 1.000   
#>  phi       groupTraining -1.06     [-1.59, -0.540]     0.002 0.014   
#>  phi       age           -0.0186   [-0.0796, 0.0423]   0.493 1.000   
#>  tau       groupTraining -0.259    [-0.748, 0.230]     0.250 0.700   
#>  tau       age           -0.000406 [-0.0574, 0.0566]   0.987 1.000   
#>  delta     groupTraining 0.340     [-0.276, 0.957]     0.233 0.700   
#>  delta     age           -0.0235   [-0.0954, 0.0484]   0.465 1.000
```

The forest plot puts every difference on its own scale; filled points
are those that remain significant after adjustment.

``` r

plot(cmp)
```

![](group-comparisons_files/figure-html/unnamed-chunk-8-1.svg)

### Repeated measures

When each participant is recorded more than once (before and after a
programme, or on several days), give the participant as a random effect.
The model is then fitted with
[`nlme::lme()`](https://rdrr.io/pkg/nlme/man/lme.html) (Pinheiro and
Bates, 2000). Here the training effect is the `group:session`
interaction: how much more the Training group changed from `pre` to
`post` than the controls did.

``` r

study <- fit_cohort(sim_cohort, design, progress = FALSE)
compare_groups(study, ~ group * session, random = ~ 1 | participant,
               parameters = c("alpha", "c", "phi"))
#> <group_comparison> linear mixed model: value ~group * session, random ~1 | participant
#>  parameter term                      estimate 95% CI           p      p (holm)
#>  alpha     groupTraining             -7.73    [-69.4, 54.0]    0.780  0.780   
#>  alpha     sessionpost               11.5     [-5.85, 28.9]    0.165  0.438   
#>  alpha     groupTraining:sessionpost 18.3     [-6.30, 42.9]    0.125  0.249   
#>  c         groupTraining             0.0397   [-0.0547, 0.134] 0.360  0.721   
#>  c         sessionpost               0.00653  [-0.0871, 0.100] 0.876  0.876   
#>  c         groupTraining:sessionpost 0.0790   [-0.0534, 0.211] 0.206  0.249   
#>  phi       groupTraining             0.508    [0.0305, 0.986]  0.040  0.119   
#>  phi       sessionpost               0.306    [-0.132, 0.745]  0.146  0.438   
#>  phi       groupTraining:sessionpost -1.66    [-2.28, -1.04]   <0.001 <0.001
```

## One mixed model for the whole study

[`fit_mixed_curve()`](https://matcasti.github.io/CardioCurveR/reference/fit_mixed_curve.md)
fits the dual-logistic curve to all recordings at once, as a nonlinear
mixed model (Lindstrom and Bates, 1990): each parameter has a fixed
effect for the design and a random effect per participant. Weak
recordings borrow strength from the rest, and the group difference is
estimated on the curve itself rather than on ten separate fits. Beats
are averaged into 5-second bins first to keep it fast.

``` r

mm <- fit_mixed_curve(post, post_design, fixed = ~ group, progress = FALSE)
mm
#> <mixed_curve> dual-logistic mixed model, 10 recordings, fixed ~group
#>   random effects on: alpha, beta, c, lambda, phi, tau, delta
#>   1800 bins of 5 s, residual SD 15.0 ms
#>  term                 estimate 95% CI          p     
#>  alpha.(Intercept)    862      [828, 897]      <0.001
#>  alpha.groupTraining  10.4     [-38.3, 59.1]   0.635 
#>  beta.(Intercept)     -405     [-445, -364]    <0.001
#>  beta.groupTraining   32.1     [-22.9, 87.0]   0.215 
#>  c.(Intercept)        0.792    [0.770, 0.814]  <0.001
#>  c.groupTraining      0.125    [0.0951, 0.154] <0.001
#>  lambda.(Intercept)   -2.64    [-3.10, -2.18]  <0.001
#>  lambda.groupTraining -0.855   [-1.52, -0.194] 0.017 
#>  phi.(Intercept)      -1.43    [-1.64, -1.22]  <0.001
#>  phi.groupTraining    -1.14    [-1.45, -0.820] <0.001
#>  tau.(Intercept)      5.01     [4.75, 5.26]    <0.001
#>  tau.groupTraining    -0.240   [-0.599, 0.118] 0.161 
#>  delta.(Intercept)    2.79     [2.55, 3.03]    <0.001
#>  delta.groupTraining  0.136    [-0.183, 0.455] 0.355
```

``` r

plot(mm)
```

![](group-comparisons_files/figure-html/unnamed-chunk-11-1.svg)

## For the paper

[`methods_text()`](https://matcasti.github.io/CardioCurveR/reference/methods_text.md)
writes the paragraph that describes what was done, with the references,
for any of these objects.

``` r

methods_text(cf, cmp)
#> Analyses were performed in R version 4.6.2 (R Core Team, 2026) with the
#> CardioCurveR package version 2.0.0 (Castillo-Aguilar et al., 2025). Each
#> recording was fitted separately with the dual-logistic model
#> (Castillo-Aguilar et al., 2025); 10 of 10 recordings were fitted, and their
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
