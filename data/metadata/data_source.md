# Dataset provenance and unresolved metadata

## Source
- Sole analysis dataset: [sunflower_raw_data.xlsx](../raw/sunflower_raw_data.xlsx), sheet `data`.
- Existing repository README attributes the workbook to a Research Officer associated with M.Phil. research at Ayub Agricultural Research Institute (AARI), Pakistan. This attribution still needs author verification.
- The published sunflower yield paper discussed separately is **not** the source for this analysis. Do not import or combine its data.
- Workbook design represented in the file: 14 anonymous genotypes × 3 nominal temperatures (25, 40, 45 °C) × 4 replication identifiers = 168 records.
- Original workbook is immutable for the analytical workflow. Missing values remain missing. The source already contains both raw and standardized mortality fields.

## Confirm before interpreting results
| Question | Status |
|---|---|
| Source contact, study year, permission to publish workbook | Pending |
| Experimental unit (tray, dish, seedling group, chamber, etc.) | Pending |
| Number of seeds initially sown and eligible denominator per record | Pending |
| Meaning, units and timing of germination_1 and germination_2 | Pending |
| Timing of growth, leaf temperature and mortality measurements | Pending |
| Whether growth values are individual or averaged measurements | Pending |
| Whether "all dead/ not germinate" indicates death or failure to germinate | Pending |
| Whether replications are independent and how chambers/batches were assigned | Pending |
| Actual genotype names and pedigree | Pending |
| Reasons for measurements absent by treatment | Pending |

The observed 0–10 coding range is not evidence of a verified denominator of ten. Avoid percentages and survival estimates until the protocol confirms this. The workbook contains mortality count 10 alongside growth in some 40 °C records and identical mortality profiles for replications 1 and 2 at 45 °C. Preserve these observations and investigate rather than silently correcting them.
