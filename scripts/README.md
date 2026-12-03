# Analysis scripts

Run from the project root in RStudio.

| Order | Script | Purpose |
|---:|---|---|
| 1 | [07_prepare_validate.R](07_prepare_validate.R) | Import, validate and reshape the workbook |
| 2 | [03_shoot_length_visualization.R](03_shoot_length_visualization.R) | Initial shoot length visualization |
| 3 | [04_descriptive_statistics.R](04_descriptive_statistics.R) | Initial descriptive statistics |
| 4 | [05_root_length_visualization.R](05_root_length_visualization.R) | Initial root length visualization |
| 5 | [06_additional_eda_figures.R](06_additional_eda_figures.R) | Initial supplementary figures and summaries |
| 6 | [08_exploratory_analysis.R](08_exploratory_analysis.R) | Comprehensive summaries from validated datasets |
| 7 | [09_genotype_analysis.R](09_genotype_analysis.R) | Integrated genotype profiles and sensitivity analysis |

The original script numbers are retained for compatibility with the existing project. Data validation precedes the exploratory analyses. Reusable data preparation functions are in [R/data_helpers.R](../R/data_helpers.R).

## Publication figures

Run after data preparation and analysis:

| Figure | Script |
|---|---|
| 1. Measurement availability | [10_figure_availability.R](10_figure_availability.R) |
| 2. Growth distributions | [11_figure_growth.R](11_figure_growth.R) |
| 3. Mortality and replication variability | [12_figure_mortality.R](12_figure_mortality.R) |
| 4. Genotype growth heatmaps | [13_figure_genotype_growth.R](13_figure_genotype_growth.R) |
| 5. Relative growth differences | [14_figure_relative_growth.R](14_figure_relative_growth.R) |
| 6. Integrated growth and mortality | [15_figure_growth_mortality.R](15_figure_growth_mortality.R) |
| 7. Germination and leaf temperature | [16_figure_germination_leaf.R](16_figure_germination_leaf.R) |
| 8. Trait correlations | [17_figure_correlations.R](17_figure_correlations.R) |

Figures are exported as 600 DPI PNG and vector PDF files in `figures/publication/`.
