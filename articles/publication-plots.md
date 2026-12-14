# Figures for publication

Every [`plot()`](https://rdrr.io/r/graphics/plot.default.html) in
CardioCurveR returns a [`ggplot`](https://ggplot2.tidyverse.org) (one
panel) or a [`patchwork`](https://patchwork.data-imaginist.com) (several
panels). The default look is clean, but nothing is locked: you change a
figure exactly as you would change any `ggplot`, before it is drawn.

``` r

x   <- clean_rri(simulate_rri(seed = 3))
fit <- estimate_RRi_curve(x)
```

## The default

``` r

plot(fit, which = "fit")
```

![](publication-plots_files/figure-html/pub-default-1.svg)

## One panel: `+`

Add labels, scales, layers or a whole theme with `+`:

``` r

plot(fit, which = "fit") +
  geom_vline(xintercept = c(5, 9), linetype = 2, colour = "grey50") +
  annotate("text", x = 7, y = Inf, vjust = 1.5, label = "Exercise", size = 3.2) +
  scale_x_continuous(breaks = seq(0, 20, 5)) +
  labs(title = NULL, x = "Time (min)", y = "RR interval (ms)") +
  theme_classic(base_size = 10)
```

![](publication-plots_files/figure-html/pub-single-1.svg)

## Several panels: `&`

With a multi-panel figure, `+` changes the last panel and `&` changes
all of them. Panel tags come from `patchwork`:

``` r

plot(fit, which = c("fit", "residuals")) &
  theme_bw(base_size = 9) &
  theme(plot.title = element_blank())
```

![](publication-plots_files/figure-html/pub-multi-1.svg)

``` r

plot(fit, which = c("fit", "residuals")) +
  plot_annotation(tag_levels = "A") &
  theme_classic(base_size = 9)
```

![](publication-plots_files/figure-html/pub-tags-1.svg)

## A house style for the whole session

Instead of repeating the same tweaks on every figure, set them once. The
option `CardioCurveR.theme` replaces the theme of every package plot,
and `CardioCurveR.colors` replaces any of the package colours by name:

``` r

cardio_colors()
#>      signal         fit        band    artifact         vlf          lf 
#>   "#7A7A8C"   "#3B4CC0"   "#9FA8E8"   "#D7301F"   "#B8B8C8"   "#E69F00" 
#>          hf       vagal sympathetic     neutral 
#>   "#0072B2"   "#0072B2"   "#D55E00"    "grey40"
```

``` r

old <- options(
  CardioCurveR.theme  = theme_classic(base_size = 9),
  CardioCurveR.colors = c(signal = "grey65", fit = "black", band = "grey85",
                          artifact = "black")
)
plot(fit, which = c("fit", "residuals"))
```

![](publication-plots_files/figure-html/pub-options-1.svg)

The same style now applies to every other plot, for instance the
corrected beats of the recording:

``` r

plot(x)
```

![](publication-plots_files/figure-html/pub-options-rri-1.svg)

``` r

options(old)   # back to the defaults
```

The default palette is built on the Okabe-Ito colours, which stay
distinct for the common forms of colour blindness. If you change it,
keep enough contrast in grey scale as well; many readers still print
articles.

## Composing your own figure

Because every plot is a `ggplot`, figures from different analyses
combine freely with `patchwork`. A typical HRV figure with the
recording, the spectrum at rest and the Poincaré plot:

``` r

rest <- x[x$time < 5, ]
p1 <- plot(x) + labs(title = "Recording")
p2 <- plot(psd_rri(rest), log = TRUE) + coord_cartesian(xlim = c(0, 0.5)) +
  labs(title = "Spectrum at rest")
p3 <- plot_poincare(rest) + labs(title = "Poincaré plot at rest")

p1 / (p2 | p3) +
  plot_annotation(tag_levels = "A") &
  theme_cardio(base_size = 9)
```

![](publication-plots_files/figure-html/pub-compose-1.svg)

## Drawing from the data yourself

When a figure needs something the plot methods do not offer, the fitted
values are in the object. `fit$data` holds the time, the observed RR
intervals and the fitted curve, and
[`predict()`](https://rdrr.io/r/stats/predict.html) gives the curve on
any grid with its standard error:

``` r

grid <- data.frame(time = seq(0, 20, by = 0.05))
pr <- predict(fit, newdata = grid, se.fit = TRUE)
grid$fit <- pr$fit
grid$lo <- pr$fit - 1.96 * pr$se
grid$hi <- pr$fit + 1.96 * pr$se

ggplot(fit$data, aes(time, RRi)) +
  geom_point(size = 0.4, alpha = 0.35) +
  geom_ribbon(data = grid, aes(time, ymin = lo, ymax = hi), inherit.aes = FALSE,
              fill = "grey70", alpha = 0.6) +
  geom_line(data = grid, aes(time, fit), linewidth = 0.8) +
  labs(x = "Time (min)", y = "RR interval (ms)") +
  theme_classic(base_size = 10)
```

![](publication-plots_files/figure-html/pub-own-1.svg)

## Exporting at journal sizes

Journals ask for figures in millimetres: about 85 mm for one column and
170 to 180 mm for two. Set the size when saving, not on screen, so text
keeps its point size:

``` r

p <- plot(fit, which = c("fit", "residuals")) &
  theme_classic(base_size = 8)

ggsave("figure1.pdf", p, width = 85, height = 90, units = "mm")                 # vector
ggsave("figure1.tiff", p, width = 85, height = 90, units = "mm", dpi = 600,
       compression = "lzw")                                                       # raster
ggsave("figure1.svg", p, width = 180, height = 90, units = "mm")                 # editable
```

Inside loops and functions, print the plot to draw it:

``` r

pdf("all_subjects.pdf", width = 7, height = 4)
for (r in recordings) print(plot(r))
dev.off()
```
