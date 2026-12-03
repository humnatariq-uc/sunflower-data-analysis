# Stage 1 — Data preparation and validation

This development branch adds a new workflow without deleting, moving or overwriting the original workbook, figures, scripts or weekly reports. Earlier course work stays in its original location so existing relative paths continue to work.

## How to run

Open `sunflower-data-analysis.Rproj` in RStudio (or use a terminal from the repository root). Install packages once:

```r
install.packages(c("readxl", "dplyr", "tidyr"))
```

Then run in the R console:

```r
source("scripts/07_prepare_validate.R")
```

Or use the terminal: `Rscript scripts/07_prepare_validate.R`.

The workflow uses only the original repository Excel workbook; it does not read the published paper. Package versions are reported via sessionInfo(); a locked environment and website will be added in a later stage.

## What the code does
| Code concept | Why it is used |
|---|---|
| read_excel() | Import the original sheet as text so mixed mortality entries are retained |
| parse_numeric() | Convert numeric fields deliberately and stop on invalid values |
| expand.grid() | Build the expected 14 × 3 × 4 experimental grid |
| count(), duplicated(), setequal() | Validate group size, unique keys and allowed identifiers |
| left_join() | Attach genotype labels and trait metadata using dictionaries |
| pivot_longer() | Reshape quantitative traits into a consistent long format |
| group_by(), summarise() | Calculate availability and replication summaries |
| check_result() | Produce a readable validation status for every check |
| write.csv() | Save reproducible results, keeping missing values as NA |

## Generated outputs (after a successful run)
- `data/processed/sunflower_clean.csv`: 168 records, all original fields plus record_id and genotype_id.
- `data/processed/sunflower_long.csv`: expected 1,008 rows (168 records × six quantitative traits); unavailable observations are retained.
- `results/validation/validation_report.csv`: PASS, FAIL or REVIEW for structural and interpretive checks.
- `results/validation/flagged_records.csv`: row-level ambiguities and inconsistencies for review.
- `results/validation/replication_matches.csv`: identical mortality profiles across replication pairs.
- `results/validation/trait_availability.csv`: counts and percentages of recorded observations by temperature and trait (not mortality percentages).
- `results/validation/replication_summary.csv`: mortality count and growth availability by temperature and replication.
- `results/validation/session_info.txt`: R and package versions.

A FAIL stops preparation and writes the structural report when the data can be parsed. A REVIEW is not a failed structural check: it identifies an issue that requires scientific judgment. No flagged observations are deleted or imputed.

## Learn and verify before proceeding
1. Explain why genotype, temperature and replication form the experimental key.
2. Inspect the raw and standardized mortality columns; discuss why non-germination is ambiguous.
3. Compare the output counts with the original workbook.
4. Explain how a wide table becomes a long table and how dictionaries are joined.
5. Check the 45 °C replication patterns and investigate recording/timing before making biological claims.
6. Update the metadata with confirmed definitions and record your own review in AI_USE.md.

Do not use mortality percentages or call genotypes heat-tolerant until the protocol and limitations have been assessed. The next stage will focus on EDA and the three-finding narrative.
