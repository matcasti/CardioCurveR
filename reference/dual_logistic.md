# Dual-Logistic Model for RR Interval Dynamics (Castillo-Aguilar et al.)

This function implements a dual-logistic model to capture the dynamic
behavior of RR intervals (RRi) during exercise and recovery, as
described in Castillo-Aguilar et al. (2025). The model is designed to
account for the rapid drop and subsequent recovery of RRi values by
combining two logistic functions. This formulation allows for a robust
characterization of the non-linear fluctuations in RRi signals, which is
critical for accurate cardiovascular monitoring and analysis.

## Usage

``` r
dual_logistic(t, params)
```

## Arguments

- t:

  A numeric vector of time points.

- params:

  A named numeric vector of parameters, which must include:

  alpha

  :   The baseline RRi level.

  beta

  :   The amplitude parameter for the drop phase.

  lambda

  :   The rate parameter controlling the steepness of the drop.

  tau

  :   The time center of the drop phase.

  c

  :   A scaling factor for the recovery phase.

  phi

  :   The rate parameter controlling the steepness of the recovery.

  delta

  :   The time offset for the recovery phase relative to `tau`.

## Value

A numeric vector containing the modeled RRi values at the times
specified by `t`.

## Details

The model is defined as:

\$\$ RRi(t) = \alpha + \frac{\beta}{1 + e^{\lambda (t - \tau)}} +
\frac{-c \cdot \beta}{1 + e^{\phi (t - \tau - \delta)}} \$\$

where:

- \\\alpha\\:

  is the baseline RRi level.

- \\\beta\\:

  controls the amplitude of the drop phase.

- \\\lambda\\:

  controls the steepness of the drop phase.

- \\\tau\\:

  defines the time at which the drop is centered.

- \\c\\:

  scales the amplitude of the recovery phase relative to \\\beta\\.

- \\\phi\\:

  controls the steepness of the recovery phase.

- \\\delta\\:

  shifts the recovery phase in time relative to the drop phase.

This dual-logistic model is defined following the approach described in
Castillo-Aguilar et al. (2025), and is specifically tailored for RRi
signal analysis in contexts where exercise-induced changes and recovery
dynamics are of interest. The model combines two logistic functions, one
representing the drop in RRi and one representing the recovery, allowing
for an accurate fit even in the presence of non-linear fluctuations.
Attribution to Castillo-Aguilar et al. (2025) is provided to recognize
the original methodology that inspired this implementation.

## References

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
[doi:10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)

## See also

[`estimate_RRi_curve()`](https://matcasti.github.io/CardioCurveR/reference/estimate_RRi_curve.md)
to fit it,
[`dual_logistic_features()`](https://matcasti.github.io/CardioCurveR/reference/dual_logistic_features.md)
for derived features.

## Examples

``` r
# Define example parameters based on Castillo-Aguilar et al. (2025)
params <- list(alpha = 1000, beta = -380, lambda = -3, tau = 6,
            c = 0.85, phi = -2, delta = 3)

# Simulate a time vector
t <- seq(0, 20, length.out = 150)

# Compute the dual-logistic model values
RRi_model <- dual_logistic(t, params)

# Plot the resulting model
library(ggplot2)

ggplot() +
  geom_line(aes(t, RRi_model), linewidth = 1, colour = cardio_colors()[["fit"]]) +
  labs(x = "Time (min)", y = "RR interval (ms)",
       title = "Dual-logistic RRi model",
       caption = "Castillo-Aguilar et al. (2025)") +
  theme_cardio()

```
