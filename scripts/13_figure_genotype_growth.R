# Figure 4. Genotype-specific mean shoot and root lengths.
library(ggplot2)
library(dplyr)
library(tidyr)

profiles <- read.csv("results/genotypes/genotype_profiles.csv")

growth <- profiles |>
  select(genotype_id, temperature_c, mean_shoot_cm, mean_root_cm) |>
  pivot_longer(c(mean_shoot_cm, mean_root_cm),
               names_to = "trait", values_to = "mean_length") |>
  mutate(
    genotype_id = factor(genotype_id, levels = rev(sprintf("G%02d", 1:14))),
    temperature = factor(temperature_c, levels = c(25, 40, 45)),
    trait = factor(trait, levels = c("mean_shoot_cm", "mean_root_cm"),
                   labels = c("A   Shoot length", "B   Root length")),
    cell_label = if_else(is.na(mean_length), "NA",
                         sprintf("%.2f", mean_length)),
    label_colour = case_when(
      is.na(mean_length) ~ "#444444",
      mean_length >= 3.7 ~ "black",
      TRUE ~ "white"
    )
  )

# Shared scale: identical colours represent identical lengths in both panels.
upper_limit <- max(6.5, ceiling(max(growth$mean_length, na.rm = TRUE) * 2) / 2)
p <- ggplot(growth, aes(temperature, genotype_id, fill = mean_length)) +
  geom_tile(colour = "white", linewidth = 0.55) +
  geom_text(aes(label = cell_label, colour = label_colour),
            family = "serif", size = 17 / ggplot2::.pt) +
  scale_colour_identity() +
  scale_fill_viridis_c(limits = c(0, upper_limit), breaks = 0:floor(upper_limit),
                       na.value = "#E7E7E7",
                       name = "Mean recorded\nlength (cm)") +
  facet_wrap(~trait, nrow = 1) +
  scale_x_discrete(expand = c(0, 0)) +
  scale_y_discrete(expand = c(0, 0)) +
  labs(x = "Recorded temperature (°C)", y = "Genotype") +
  guides(fill = guide_colourbar(barheight = grid::unit(155, "mm"),
                               barwidth = grid::unit(5, "mm"))) +
  theme_bw(base_family = "serif", base_size = 17) +
  theme(
    panel.grid = element_blank(),
    panel.border = element_blank(),
    panel.spacing = grid::unit(7, "mm"),
    strip.background = element_blank(),
    strip.text = element_text(size = 20, face = "bold",
                              margin = margin(b = 10)),
    axis.ticks = element_blank(),
    axis.text = element_text(size = 17, colour = "black"),
    axis.title = element_text(size = 19, face = "bold", colour = "black"),
    axis.title.x = element_text(margin = margin(t = 12)),
    axis.title.y = element_text(margin = margin(r = 10)),
    legend.title = element_text(size = 17, face = "bold"),
    legend.text = element_text(size = 16),
    plot.margin = margin(12, 12, 12, 12)
  )

print(p)
dir.create("figures/publication", recursive = TRUE, showWarnings = FALSE)
ggsave("figures/publication/04_genotype_growth.png", p,
       width = 11, height = 9.4, units = "in", dpi = 600, bg = "white")
ggsave("figures/publication/04_genotype_growth.pdf", p,
       width = 11, height = 9.4, units = "in", device = cairo_pdf, bg = "white")
