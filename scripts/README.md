# Analysis scripts

Run the complete active pipeline from the repository root:

```r
renv::restore()
source("run_analysis.R")
```

| Order | Script | Purpose |
|---:|---|---|
| 1 | [07_prepare_validate.R](07_prepare_validate.R) | Import, validate and reshape the original workbook |
| 2 | [08_exploratory_analysis.R](08_exploratory_analysis.R) | Trait summaries, availability and associations |
| 3 | [09_genotype_analysis.R](09_genotype_analysis.R) | Integrated genotype profiles and sensitivity analysis |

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

The original numbering is retained to keep existing report and website links stable. Earlier scripts are archived in [coursework/early-analysis](../coursework/early-analysis/README.md) and are not part of the active pipeline. Reusable functions are in [R/data_helpers.R](../R/data_helpers.R).
