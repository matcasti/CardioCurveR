# Simulated RR Interval (RRi) Data with Ectopic Beats

A data frame containing a simulated RR interval (RRi) signal generated
using the dual-logistic model as described by Castillo-Aguilar et al.
(2025). The data are produced by first computing a theoretical RRi curve
based on specified model parameters, then adding Gaussian noise to mimic
natural variability, and finally introducing ectopic beats by modifying
5% of the data points (multiplying by a factor of 0.3 or 1.7). This
simulated dataset is intended for demonstrating and testing the
preprocessing and modeling functions provided in the CardioCurveR
package.

## Usage

``` r
sim_RRi
```

## Format

A data frame with `n` rows and 2 variables:

- time:

  A numeric vector of time points (in seconds).

- RRi_simulated:

  A numeric vector of simulated RR interval values (in milliseconds),
  including added noise and simulated ectopic beats.

## Source

Simulated data generated using the dual-logistic model and random noise.

## Details

The dual-logistic model is defined as:

\$\$ RRi(t) = \alpha + \frac{\beta}{1 + \exp\\\lambda (t - \tau)\\} +
\frac{-c \cdot \beta}{1 + \exp\\\phi (t - \tau - \delta)\\}, \$\$

where \\\alpha\\ is the baseline RRi level, \\\beta\\ controls the
amplitude of the drop, \\\lambda\\ and \\\tau\\ define the drop phase,
and \\c\\, \\\phi\\, and \\\delta\\ govern the recovery.

## References

Castillo-Aguilar, M., Mabe-Castro, D., Medina, D., & Núñez-Espinosa, C.
(2025). Enhancing cardiovascular monitoring: a non-linear model for
characterizing RR interval fluctuations in exercise and recovery.
*Scientific Reports*, 15, 8628.
[doi:10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)

## Examples

``` r

data(sim_RRi)

head(sim_RRi)
#>   time RRi_simulated
#> 1 0.00          1312
#> 2 0.01           788
#> 3 0.02           878
#> 4 0.03           804
#> 5 0.04           806
#> 6 0.05           886

# Plot the data (time is in minutes)
library(ggplot2)

ggplot(sim_RRi, aes(time, RRi_simulated)) +
  geom_line(linewidth = 0.3, colour = cardio_colors()[["signal"]]) +
  labs(x = "Time (min)", y = "RR interval (ms)",
       title = "Simulated RR intervals with ectopic beats") +
  theme_cardio()

```
