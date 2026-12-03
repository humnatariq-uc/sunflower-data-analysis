# Figure 7. Paired germination counts and recorded leaf temperatures

library(ggplot2)
library(dplyr)
library(patchwork)

dat <- read.csv("data/processed/sunflower_clean.csv")

# -----------------------------
# Panel A: Germination at 25°C
# -----------------------------
germination <- dat |>
  filter(
    temperature_c == 25,
    !is.na(germination_1),
    !is.na(germination_2)
  ) |>
  count(germination_1, germination_2, name = "frequency")

# -----------------------------
# Panel B: Leaf temperature
# -----------------------------
leaf <- dat |>
  filter(
    !is.na(leaf_temp_c),
    temperature_c %in% c(40, 45)
  ) |>
  mutate(
    temperature = factor(temperature_c, levels = c(40, 45)),
    temperature_num = if_else(temperature_c == 40, 1, 2),
    point_x = if_else(temperature_c == 40, 1.18, 2.18)
  )

leaf_n <- leaf |>
  count(temperature, temperature_num, name = "n")

# -----------------------------
# Common publication theme
# -----------------------------
theme_pub <- theme_classic(base_family = "serif", base_size = 19) +
  theme(
    plot.title = element_text(size = 23, face = "bold", hjust = 0.5),
    axis.title = element_text(size = 21, face = "bold", colour = "black"),
    axis.title.x = element_text(margin = margin(t = 12)),
    axis.title.y = element_text(margin = margin(r = 10)),
    axis.text = element_text(size = 19, colour = "black"),
    legend.title = element_text(size = 19),
    legend.text = element_text(size = 19),
    plot.tag = element_text(size = 24, face = "bold"),
    plot.caption = element_text(size = 18, hjust = 1, margin = margin(t = 8)),
    plot.margin = margin(12, 15, 12, 12)
  )

# -----------------------------
# Panel A
# -----------------------------
panel_a <- ggplot(germination, aes(germination_1, germination_2)) +
  geom_abline(
    intercept = 0, slope = 1,
    linetype = "dashed",
    colour = "grey45",
    linewidth = 0.65
  ) +
  geom_point(
    aes(size = frequency),
    shape = 21,
    fill = "#1F77B4",
    colour = "black",
    alpha = 0.75,
    stroke = 0.4
  ) +
  scale_size_area(
    max_size = 11,
    breaks = c(1, 5, 10),
    name = "Records per pair"
  ) +
  scale_x_continuous(breaks = seq(0, 10, 2)) +
  scale_y_continuous(breaks = seq(0, 10, 2)) +
  coord_fixed(
    xlim = c(-0.65, 10.65),
    ylim = c(-0.65, 10.65),
    expand = FALSE
  ) +
  labs(
    title = "Germination at 25°C",
    x = "Germination 1 (recorded count)",
    y = "Germination 2 (recorded count)",
    caption = paste0(
      "Dashed line: equal counts\n",
      "n = ", sum(germination$frequency), " paired records"
    )
  ) +
  theme_pub +
  theme(
    legend.position = "bottom"
  )

# -----------------------------
# Panel B
# -----------------------------
label_y <- max(leaf$leaf_temp_c) + 1.65

panel_b <- ggplot() +
  geom_boxplot(
    data = leaf,
    aes(
      x = temperature_num,
      y = leaf_temp_c,
      group = temperature
    ),
    width = 0.48,
    outlier.shape = NA,
    fill = NA,
    linewidth = 0.65
  ) +
  geom_point(
    data = leaf,
    aes(
      x = point_x,
      y = leaf_temp_c,
      colour = temperature
    ),
    position = position_jitter(width = 0.015, height = 0, seed = 42),
    alpha = 0.72,
    size = 2.8,
    show.legend = FALSE
  ) +
  geom_text(
    data = leaf_n,
    aes(
      x = temperature_num,
      y = label_y,
      label = paste("n =", n)
    ),
    inherit.aes = FALSE,
    family = "serif",
    size = 21 / ggplot2::.pt
  ) +
  scale_colour_manual(
    values = c("40" = "#1F77B4", "45" = "#FF7F0E")
  ) +
  scale_x_continuous(
    breaks = c(1, 2),
    labels = c("40", "45"),
    limits = c(0.7, 2.35)
  ) +
  scale_y_continuous(
    breaks = seq(24, 42, 3)
  ) +
  coord_cartesian(
    ylim = c(24, max(42, label_y + 1)),
    expand = FALSE
  ) +
  labs(
    title = "Recorded leaf temperature",
    x = "Recorded temperature (°C)",
    y = "Leaf temperature (°C)"
  ) +
  theme_pub

# -----------------------------
# Combine figure
# -----------------------------
figure_7 <- panel_a + panel_b +
  plot_layout(widths = c(1.1, 1)) +
  plot_annotation(tag_levels = "A")

# Optional preview
# print(figure_7)

# -----------------------------
# Save outputs
# -----------------------------
dir.create("figures/publication", recursive = TRUE, showWarnings = FALSE)

ggsave(
  "figures/publication/07_germination_leaf_temperature.png",
  figure_7,
  width = 17,
  height = 8.8,
  units = "in",
  dpi = 600,
  bg = "white"
)

ggsave(
  "figures/publication/07_germination_leaf_temperature.pdf",
  figure_7,
  width = 17,
  height = 8.8,
  units = "in",
  device = cairo_pdf,
  bg = "white"
)