# CardioCurveR: Nonlinear Modeling of R-R Interval Dynamics

Tools to analyse beat-to-beat R-R interval (RRi) recordings from the raw
file to the final results. Reads the exports of common heart rate
monitors, Garmin 'FIT' files and electrocardiogram software in any unit,
detects R peaks in raw electrocardiograms in 'EDF' or 'BDF' format with
the Pan and Tompkins (1985) algorithm
[doi:10.1109/TBME.1985.325532](https://doi.org/10.1109/TBME.1985.325532)
, detects and corrects artifacts, filters, detrends and resamples the
signal, and computes time-domain, frequency-domain (Welch, Lomb-Scargle
and wavelet) and nonlinear heart rate variability indices. Implements
the dual-logistic model of the drop and recovery of RRi during exercise
described by Castillo-Aguilar et al. (2025)
[doi:10.1038/s41598-025-93654-6](https://doi.org/10.1038/s41598-025-93654-6)
, with sandwich and block-bootstrap uncertainty, and models of
exercise-related changes in the mean, variability and spectral
composition of RRi (BAND; Castillo-Aguilar et al., 2026
[doi:10.3390/technologies14090528](https://doi.org/10.3390/technologies14090528)
), of fast and slow autonomic-like drives of an integrate-and-fire
pacemaker (SPARK;
[doi:10.64898/2026.11.06.764976](https://doi.org/10.64898/2026.11.06.764976)
) and of departure from and return to rest (STATE;
[doi:10.64898/2026.11.02.763675](https://doi.org/10.64898/2026.11.02.763675)
). Also includes classic models: heart rate recovery indices and time
constants (Imai et al., 1994
[doi:10.1016/0735-1097(94)90150-3](https://doi.org/10.1016/0735-1097%2894%2990150-3)
), autoregressive spectra, the integral pulse frequency modulation
pacemaker (Mateo and Laguna, 2000
[doi:10.1109/10.855925](https://doi.org/10.1109/10.855925) ) and the
inverse Gaussian point-process model of heartbeats (Barbieri et al.,
2005
[doi:10.1152/ajpheart.00482.2003](https://doi.org/10.1152/ajpheart.00482.2003)
). Parameters of every model come in one tidy format, with tables for
publication and model comparison by information criteria. Recordings are
screened with quality checks, groups are summarised with mean curves and
confidence intervals and compared with linear, linear mixed or nonlinear
mixed models (Lindstrom and Bates, 1990
[doi:10.2307/2532087](https://doi.org/10.2307/2532087) ), a methods
paragraph with references is drafted from the analysis objects, and each
recording can get a self-contained HTML report. Whole studies can be
processed in batch from R or from the command line, single recordings
can be explored in an interactive 'shiny' app, and every figure is a
customisable 'ggplot2' object.

## See also

Useful links:

- <https://github.com/matcasti/CardioCurveR>

- <https://matcasti.github.io/CardioCurveR/>

- Report bugs at <https://github.com/matcasti/CardioCurveR/issues>

## Author

**Maintainer**: Matías Castillo-Aguilar <m99castillo@gmail.com>
([ORCID](https://orcid.org/0000-0001-7291-247X)) \[copyright holder\]
