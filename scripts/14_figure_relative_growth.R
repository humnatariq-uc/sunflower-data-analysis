# Figure 5. Relative differences from genotype-specific 25 C mean lengths.
library(ggplot2)
library(dplyr)
library(tidyr)
library(patchwork)

changes <- read.csv("results/genotypes/growth_change_reference.csv") |>
  select(genotype_id, temperature_c, shoot_change_pct, root_change_pct) |>
  pivot_longer(c(shoot_change_pct, root_change_pct),
               names_to = "trait", values_to = "change_pct") |>
  mutate(temperature = factor(temperature_c, levels = c(40, 45)),
         genotype_position = match(genotype_id, sprintf("G%02d", 1:14)),
         y = genotype_position + if_else(temperature_c == 40, -0.17, 0.17))

temperature_colours <- c("40" = "#1F77B4", "45" = "#FF7F0E")

relative_panel <- function(trait_name, title, limits, breaks) {
  d <- filter(changes, trait == trait_name)
  measured <- filter(d, !is.na(change_pct))
  missing <- filter(d, is.na(change_pct))
  ggplot(measured, aes(x = change_pct, y = y, colour = temperature)) +
    geom_vline(xintercept = 0, linetype = "dashed",
               colour = "grey40", linewidth = 0.65) +
    geom_segment(aes(x = 0, xend = change_pct, yend = y),
                 linewidth = 0.75, alpha = 0.85) +
    geom_point(aes(shape = temperature), size = 3.6) +
    geom_text(data = missing,
              aes(x = limits[2] - diff(limits) * 0.025, y = y, label = "NA"),
              inherit.aes = FALSE, family = "serif",
              size = 18 / ggplot2::.pt, colour = "grey35", hjust = 1) +
    scale_colour_manual(values = temperature_colours,
                        labels = c("40°C", "45°C"), name = NULL) +
    scale_shape_manual(values = c("40" = 16, "45" = 15),
                       labels = c("40°C", "45°C"), name = NULL) +
    scale_y_reverse(breaks = 1:14, labels = sprintf("G%02d", 1:14),
                    limits = c(14.6, 0.4), expand = expansion(mult = 0)) +
    scale_x_continuous(breaks = breaks, limits = limits,
                       expand = expansion(mult = 0)) +
    labs(title = title, x = "Difference relative to 25°C (%)",
         y = "Genotype") +
    theme_classic(base_family = "serif", base_size = 19) +
    theme(
      plot.title = element_text(size = 23, face = "bold", hjust = 0.5),
      axis.title = element_text(size = 21, face = "bold", colour = "black"),
      axis.title.x = element_text(margin = margin(t = 12)),
      axis.title.y = element_text(margin = margin(r = 10)),
      axis.text = element_text(size = 19, colour = "black"),
      legend.position = "top",
      legend.text = element_text(size = 20),
      plot.tag = element_text(size = 24, face = "bold"),
      plot.margin = margin(12, 12, 12, 12)
    )
}

a <- relative_panel("shoot_change_pct", "Shoot length",
                    c(-40, 475), seq(0, 400, 100))
b <- relative_panel("root_change_pct", "Root length",
                    c(-75, 135), seq(-60, 120, 30))

# Panels use different horizontal ranges to preserve legibility.
p <- (a + b + plot_layout(guides = "collect") +
        plot_annotation(tag_levels = "A")) &
  theme(legend.position = "top")
print(p)

dir.create("figures/publication", recursive = TRUE, showWarnings = FALSE)
ggsave("figures/publication/05_relative_growth.png", p,
       width = 15, height = 9.5, units = "in", dpi = 600, bg = "white")
ggsave("figures/publication/05_relative_growth.pdf", p,
       width = 15, height = 9.5, units = "in", device = cairo_pdf, bg = "white")
