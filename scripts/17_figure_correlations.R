# Figure 8. Within-temperature pairwise Spearman correlations.
library(ggplot2)
library(dplyr)

associations <- read.csv("results/eda/trait_associations.csv")

trait_labels <- c(
  shoot_length_cm = "Shoot length",
  root_length_cm = "Root length",
  germination_1 = "Germination 1",
  germination_2 = "Germination 2",
  leaf_temp_c = "Leaf temperature",
  mortality_count = "Mortality count"
)

# Omit pairs never jointly observed, but retain unavailable cells
# for all other pairs. Sample sizes are shown for every cell.
plot_data <- associations |>
  group_by(trait_x, trait_y) |>
  filter(any(n_pairs > 0)) |>
  ungroup() |>
  mutate(
    pair = paste(trait_labels[trait_x], trait_labels[trait_y], sep = " – "),
    pair = factor(pair, levels = rev(unique(pair))),
    temperature = factor(temperature_c, levels = c(25, 40, 45)),
    cell_label = paste0(
      if_else(is.na(spearman_rho), "NA", sprintf("%+.2f", spearman_rho)),
      "\n(n = ", n_pairs, ")"),
    label_colour = case_when(
      is.na(spearman_rho) ~ "#555555",
      abs(spearman_rho) > 0.60 ~ "white",
      TRUE ~ "black"
    )
  )

# Symmetric red-blue scale centered on zero; missing coefficients are grey.
palette <- c("#053061", "#2166AC", "#4393C3", "#92C5DE", "#D1E5F0",
             "#F7F7F7", "#FDDBC7", "#F4A582", "#D6604D", "#B2182B",
             "#67001F")

figure_8 <- ggplot(plot_data, aes(temperature, pair, fill = spearman_rho)) +
  geom_tile(colour = "white", linewidth = 0.65) +
  geom_text(aes(label = cell_label, colour = label_colour),
            family = "serif", size = 20 / ggplot2::.pt, lineheight = 0.98) +
  scale_colour_identity() +
  scale_fill_gradientn(colours = palette, limits = c(-1, 1),
                       breaks = seq(-1, 1, 0.5), na.value = "#E5E5E5",
                       name = "Spearman correlation (ρ)") +
  scale_x_discrete(expand = c(0, 0)) +
  scale_y_discrete(expand = c(0, 0)) +
  labs(x = "Recorded temperature (°C)", y = "Trait pair") +
  guides(fill = guide_colourbar(title.position = "top",
                                barheight = grid::unit(190, "mm"),
                                barwidth = grid::unit(6, "mm"))) +
  theme_bw(base_family = "serif", base_size = 20) +
  theme(
    panel.grid = element_blank(),
    panel.border = element_blank(),
    axis.ticks = element_blank(),
    axis.text = element_text(size = 20, colour = "black"),
    axis.title = element_text(size = 22, face = "bold", colour = "black"),
    axis.title.x = element_text(margin = margin(t = 14)),
    axis.title.y = element_text(margin = margin(r = 12)),
    legend.title = element_text(size = 20, face = "bold"),
    legend.text = element_text(size = 19),
    plot.margin = margin(14, 14, 14, 14)
  )

dir.create("figures/publication", recursive = TRUE, showWarnings = FALSE)
ggsave("figures/publication/08_trait_correlations.png", figure_8,
       width = 13.5, height = 12, units = "in", dpi = 600, bg = "white")
ggsave("figures/publication/08_trait_correlations.pdf", figure_8,
       width = 13.5, height = 12, units = "in", device = cairo_pdf, bg = "white")
