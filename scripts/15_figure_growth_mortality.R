library(ggplot2)
library(dplyr)
library(patchwork)
library(ggrepel)

profiles <- read.csv("results/genotypes/extreme_heat_profiles.csv")

plot_data <- profiles |>
  mutate(
    genotype_id = factor(genotype_id, levels = genotype_id),
    point_size = ifelse(n_paired_growth > 0, n_paired_growth, NA)
  )

theme_pub <- theme_classic(base_family = "serif", base_size = 19) +
  theme(
    plot.title = element_text(size = 23, face = "bold", hjust = 0.5),
    axis.title = element_text(size = 21, face = "bold", colour = "black"),
    axis.title.x = element_text(margin = margin(t = 12)),
    axis.title.y = element_text(margin = margin(r = 10)),
    axis.text = element_text(size = 19, colour = "black"),
    legend.title = element_text(size = 19, face = "bold"),
    legend.text = element_text(size = 18),
    plot.tag = element_text(size = 24, face = "bold"),
    plot.margin = margin(12, 12, 12, 12)
  )

panel_a_data <- plot_data |>
  filter(growth_available)

panel_a <- ggplot(panel_a_data,
                  aes(x = mean_mortality_count, y = mean_shoot_cm)) +
  geom_point(aes(size = n_paired_growth),
             shape = 21, fill = "#1F77B4", colour = "black", alpha = 0.85) +
  geom_text_repel(
    aes(label = genotype_id),
    family = "serif",
    size = 19 / ggplot2::.pt,
    box.padding = 0.6,
    point.padding = 0.6,
    force = 3,
    max.overlaps = Inf,
    segment.colour = "grey50",
    segment.size = 0.3,
    seed = 42
  ) +
  scale_size_continuous(
    range = c(5, 8),
    breaks = sort(unique(panel_a_data$n_paired_growth)),
    name = "Available growth records"
  ) +
  scale_x_continuous(limits = c(0, 10.5), breaks = seq(0, 10, 2)) +
  scale_y_continuous(limits = c(0, 7.1), breaks = 0:7) +
  labs(
    title = "Shoot length at 45°C",
    x = "Mean recorded mortality count",
    y = "Mean shoot length (cm)"
  ) +
  theme_pub

panel_b <- ggplot(panel_a_data,
                  aes(x = mean_mortality_count, y = mean_root_cm)) +
  geom_point(aes(size = n_paired_growth),
             shape = 21, fill = "#FF7F0E", colour = "black", alpha = 0.85) +
  geom_text_repel(
    aes(label = genotype_id),
    family = "serif",
    size = 19 / ggplot2::.pt,
    box.padding = 0.6,
    point.padding = 0.6,
    force = 3,
    max.overlaps = Inf,
    segment.colour = "grey50",
    segment.size = 0.3,
    seed = 42
  ) +
  scale_size_continuous(
    range = c(5, 8),
    breaks = sort(unique(panel_a_data$n_paired_growth)),
    name = "Available growth records"
  ) +
  scale_x_continuous(limits = c(0, 10.5), breaks = seq(0, 10, 2)) +
  scale_y_continuous(limits = c(0, 7.1), breaks = 0:7) +
  labs(
    title = "Root length at 45°C",
    x = "Mean recorded mortality count",
    y = "Mean root length (cm)"
  ) +
  theme_pub

panel_c <- ggplot(plot_data,
                  aes(x = n_paired_growth, y = reorder(genotype_id, mean_mortality_count))) +
  geom_col(fill = "#2C7BB6", colour = "black", width = 0.68, linewidth = 0.35) +
  geom_text(aes(label = paste0(n_paired_growth, "/4")),
            hjust = -0.15, family = "serif", size = 19 / ggplot2::.pt) +
  scale_x_continuous(limits = c(0, 4.6), breaks = 0:4, expand = expansion(mult = c(0, 0.02))) +
  labs(
    title = "Growth availability at 45°C",
    x = "Available paired growth records",
    y = "Genotype"
  ) +
  theme_pub

figure_6 <- (panel_a + panel_b) / panel_c +
  plot_annotation(tag_levels = "A") &
  theme(legend.position = "top")

#print(figure_6)

dir.create("figures/publication", recursive = TRUE, showWarnings = FALSE)

ggsave(
  "figures/publication/06_growth_mortality_relationships.png",
  figure_6, width = 13, height = 12, units = "in", dpi = 600, bg = "white"
)

ggsave(
  "figures/publication/06_growth_mortality_relationships.pdf",
  figure_6, width = 13, height = 12, units = "in", device = cairo_pdf, bg = "white"
)