# Figure 3. Recorded mortality distributions and replication means.
library(ggplot2)
library(dplyr)
library(patchwork)

dat <- read.csv("data/processed/sunflower_clean.csv") |>
  filter(!is.na(mortality_count)) |>
  mutate(temperature = factor(temperature_c, levels = c(40, 45)))

rep_means <- dat |>
  group_by(temperature, replication) |>
  summarise(mean_count = mean(mortality_count), .groups = "drop") |>
  mutate(replication = factor(replication, levels = 1:4,
                              labels = paste0("R", 1:4)))
sample_sizes <- dat |> count(temperature)
temperature_colours <- c("40" = "#1F77B4", "45" = "#FF7F0E")
publication_theme <- theme_classic(base_family = "serif", base_size = 16) +
  theme(axis.title = element_text(size = 18, face = "bold", colour = "black"),
        axis.title.x = element_text(margin = margin(t = 10)),
        axis.title.y = element_text(margin = margin(r = 10)),
        axis.text = element_text(size = 16, colour = "black"),
        legend.text = element_text(size = 18),
        plot.tag = element_text(size = 20, face = "bold"),
        plot.margin = margin(8, 8, 8, 8))

a <- ggplot(dat, aes(temperature, mortality_count)) +
  geom_boxplot(width = 0.45, outlier.shape = NA, fill = NA,
               linewidth = 0.65) +
  geom_point(aes(colour = temperature),
             position = position_jitter(width = 0.16, height = 0, seed = 42),
             size = 2.3, alpha = 0.6, show.legend = FALSE) +
  geom_text(data = sample_sizes, aes(temperature, 11.1, label = paste("n =", n)),
            inherit.aes = FALSE, family = "serif", size = 20 / ggplot2::.pt) +
  scale_colour_manual(values = temperature_colours) +
  scale_y_continuous(breaks = seq(0, 10, 2)) +
  coord_cartesian(ylim = c(-0.4, 11.8), expand = FALSE) +
  labs(x = "Recorded temperature (°C)", y = "Recorded mortality count") +
  publication_theme

dodge <- position_dodge(width = 0.76)
b <- ggplot(rep_means, aes(replication, mean_count, fill = temperature)) +
  geom_col(position = dodge, width = 0.70, colour = "black", linewidth = 0.3) +
  geom_text(aes(label = sprintf("%.1f", mean_count)),
            position = dodge, vjust = -0.5, family = "serif",
            size = 18 / ggplot2::.pt) +
  scale_fill_manual(values = temperature_colours, labels = c("40°C", "45°C"),
                    name = NULL) +
  scale_y_continuous(breaks = seq(0, 10, 2),
                     expand = expansion(mult = c(0, 0.12))) +
  labs(x = "Replication identifier", y = "Mean recorded mortality count") +
  publication_theme + theme(legend.position = "top")

p <- a + b + plot_layout(widths = c(1, 1.25)) + plot_annotation(tag_levels = "A")
print(p)
dir.create("figures/publication", recursive = TRUE, showWarnings = FALSE)
ggsave("figures/publication/03_mortality_replication.png", p,
       width = 12, height = 5.8, units = "in", dpi = 600, bg = "white")
ggsave("figures/publication/03_mortality_replication.pdf", p,
       width = 12, height = 5.8, units = "in", device = cairo_pdf, bg = "white")
