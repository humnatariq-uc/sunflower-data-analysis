# Figure 1. Measurement availability across recorded temperature conditions.
library(ggplot2)
library(dplyr)

availability <- read.csv("results/validation/trait_availability.csv")
trait_labels <- c(
  shoot_length_cm = "Shoot length",
  root_length_cm = "Root length",
  germination_1 = "Germination 1",
  germination_2 = "Germination 2",
  leaf_temp_c = "Leaf temperature",
  mortality_count = "Mortality count"
)

plot_data <- availability |>
  mutate(
    trait_label = factor(trait_labels[trait],
                         levels = rev(unname(trait_labels))),
    temperature = factor(temperature_c, levels = c(25, 40, 45)),
    cell_label = sprintf("%.1f%%\n(%d/%d)", pct_available, n_available, n_total),
    label_colour = if_else(pct_available >= 65, "black", "white")
  )

p <- ggplot(plot_data, aes(temperature, trait_label, fill = pct_available)) +
  geom_tile(colour = "white", linewidth = 0.6) +
  geom_text(aes(label = cell_label, colour = label_colour),
            family = "serif", size = 4.3, lineheight = 0.95) +
  scale_colour_identity() +
  scale_fill_viridis_c(
    limits = c(0, 100), breaks = seq(0, 100, 25),
    labels = function(x) paste0(x, "%"),
    name = "Available\nobservations (%)"
  ) +
  scale_x_discrete(expand = c(0, 0)) +
  scale_y_discrete(expand = c(0, 0)) +
  labs(x = "Recorded temperature (°C)", y = NULL) +
  guides(fill = guide_colourbar(barheight = grid::unit(75, "mm"),
                                barwidth = grid::unit(4, "mm"))) +
  theme_bw(base_size = 13, base_family = "serif") +
  theme(
    panel.grid = element_blank(),
    panel.border = element_blank(),
    axis.ticks = element_blank(),
    axis.text = element_text(size = 13, colour = "black"),
    axis.title.x = element_text(size = 14, margin = margin(t = 9)),
    legend.title = element_text(size = 12),
    legend.text = element_text(size = 11),
    plot.margin = margin(10, 12, 10, 10)
  )

print(p)
dir.create("figures/publication", recursive = TRUE, showWarnings = FALSE)
ggsave("figures/publication/01_measurement_availability.png",
       p, width = 7.5, height = 4.6, units = "in", dpi = 600, bg = "white")
ggsave("figures/publication/01_measurement_availability.pdf",
       p, width = 7.5, height = 4.6, units = "in", device = cairo_pdf, bg = "white")
