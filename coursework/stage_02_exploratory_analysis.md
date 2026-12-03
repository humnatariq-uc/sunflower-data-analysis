# Exploratory data analysis

The analysis uses the validated wide and long datasets, with missing values retained. Run from the repository root:

```r
source("scripts/07_prepare_validate.R")
source("scripts/08_exploratory_analysis.R")
```

## Outputs

| File in results/eda/ | Description |
|---|---|
| trait_summary_temperature.csv | Descriptive statistics and availability for all six traits at each temperature |
| trait_summary_genotype.csv | The same statistics for each genotype and temperature |
| mortality_frequency.csv | Distribution of recorded mortality counts at 40 and 45 °C |
| availability_by_mortality.csv | Growth and leaf temperature availability by recorded mortality count |
| germination_pairs.csv | Paired germination entries, available only at 25 °C |
| trait_associations.csv | Within-temperature Spearman correlations and paired sample sizes |

The mean and standard deviation refer to available records, not necessarily individual seedlings. Undefined summaries remain NA. Percentages refer to the availability or frequency of records, not seed-level mortality or survival. Germination timing and the mortality denominator are undocumented. Within-temperature correlations are exploratory, may have small paired sample sizes, and do not establish causal relationships.

At 45 °C, growth data are particularly sparse. Mortality-associated missingness can influence comparisons of measured growth. The validation findings and all original records are retained.
