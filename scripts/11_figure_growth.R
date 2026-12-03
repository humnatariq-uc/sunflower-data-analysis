# Figure 2. Distribution of recorded shoot and root lengths.
library(ggplot2)
library(dplyr)
library(tidyr)

dat <- read.csv("data/processed/sunflower_clean.csv")

growth <- dat |>
  select(record_id, temperature_c, shoot_length_cm, root_length_cm) |>
  pivot_longer(c(shoot_length_cm, root_length_cm),
               names_to = "trait", values_to = "length_cm") |>
  filter(!is.na(length_cm)) |>
  mutate(
    trait = factor(trait, levels = c("shoot_length_cm", "root_length_cm"),
                   labels = c("Shoot length", "Root length")),
    position = match(temperature_c, c(25, 40, 45)) * 2.4 +
      if_else(trait == "Shoot length", -0.38, 0.38)
  )

sample_sizes <- growth |>
  count(temperature_c, trait, position, name = "n")

# Leave room above the highest observed value for sample-size labels.
label_height <- max(growth$length_cm) + 0.55
upper_limit <- label_height + 0.45
trait_colours <- c("Shoot length" = "#1F77B4", "Root length" = "#FF7F0E")

p <- ggplot(growth, aes(position, length_cm)) +
  geom_boxplot(aes(group = interaction(temperature_c, trait)),
               width = 0.56, outlier.shape = NA, fill = NA,
               colour = "black", linewidth = 0.65) +
  geom_point(aes(colour = trait),
             position = position_jitter(width = 0.18, height = 0, seed = 42),
             size = 2.1, alpha = 0.65) +
  geom_text(data = sample_sizes,
            aes(x = position, y = label_height, label = paste("n =", n)),
            inherit.aes = FALSE, family = "serif", size = 16 / ggplot2::.pt) +
  scale_colour_manual(values = trait_colours, name = NULL) +
  scale_x_continuous(breaks = (1:3) * 2.4, labels = c("25", "40", "45"),
                     limits = c(1.2, 8.4), expand = expansion(mult = 0)) +
  scale_y_continuous(breaks = seq(0, floor(upper_limit), 1),
                     limits = c(0, upper_limit), expand = expansion(mult = 0)) +
  labs(x = "Recorded temperature (°C)", y = "Seedling length (cm)") +
  guides(colour = guide_legend(override.aes = list(size = 3.5, alpha = 1))) +
  theme_classic(base_size = 16, base_family = "serif") +
  theme(
    axis.title = element_text(size = 18, face = "bold", colour = "black"),
    axis.title.x = element_text(margin = margin(t = 12)),
    axis.title.y = element_text(margin = margin(r = 10)),
    axis.text = element_text(size = 16, colour = "black"),
    legend.position = "top",
    legend.text = element_text(size = 18),
    legend.key.width = grid::unit(9, "mm"),
    legend.spacing.x = grid::unit(3, "mm"),
    plot.margin = margin(10, 12, 10, 10)
  )

print(p)
dir.create("figures/publication", recursive = TRUE, showWarnings = FALSE)
ggsave("figures/publication/02_growth_distributions.png",
       p, width = 9, height = 5.5, units = "in", dpi = 600, bg = "white")
ggsave("figures/publication/02_growth_distributions.pdf",
       p, width = 9, height = 5.5, units = "in", device = cairo_pdf, bg = "white")
