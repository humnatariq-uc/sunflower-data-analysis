# Integrated genotype analysis

Run `source("scripts/09_genotype_analysis.R")` from the project root after data preparation and EDA.

The analysis compares recorded growth and mortality without assigning a definitive heat-tolerance rank. All genotypes remain visible, including those without measured growth at 45 °C.

| Output in results/genotypes/ | Purpose |
|---|---|
| genotype_profiles.csv | Growth, mortality and leaf temperature with sample sizes |
| growth_change_reference.csv | Within-genotype differences relative to 25 °C |
| mortality_change.csv | Recorded count differences between 40 and 45 °C |
| growth_sensitivity.csv | All records, equally weighted genotypes and common-genotype comparisons |
| extreme_heat_profiles.csv | Complete 45 °C genotype profiles |
| mortality_sensitivity.csv | Comparison with and without ambiguous non-germination labels |

Growth percentage differences are relative to recorded mean lengths at 25 °C, not survival or mortality rates. Common-genotype comparisons address changes in genotype composition but cannot eliminate selection due to missing measurements within genotypes. The original data remain unchanged. The analysis is descriptive because the field protocol, experimental independence and confounding environmental variables are not established.
