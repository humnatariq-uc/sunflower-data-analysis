# Dataset documentation

## Source and permissions

The [original workbook](../raw/sunflower_raw_data.xlsx), sheet `data`, was provided by Rizwana Qamar, Scientific Officer at the Oilseeds Research Institute, Ayub Agricultural Research Institute (AARI), Faisalabad, Pakistan. The project author confirmed permission to use and publicly share the workbook for this course project.

The workbook is the sole dataset used in the analysis. The original file is preserved unchanged.

## Study context

The workbook contains 14 anonymized sunflower genotypes (G01–G14), three recorded temperature conditions (25, 40 and 45 °C) and four replication identifiers per genotype and temperature (168 records). The project author reports that observations were collected under natural field conditions, with temperatures recorded rather than experimentally imposed. The field protocol, exact locations, dates and exposure durations are not supplied with the workbook. Temperature associations are therefore interpreted descriptively, not causally.

## Related publication

Qamar, R., et al. (2023). Evaluation and selection sunflower hybrids for seed yield under different environmental conditions of Punjab. *Journal of Global Innovations in Agricultural Sciences*, 11(4), 665–670. https://doi.org/10.22194/JGIAS/23.1087

This publication is acknowledged as related work by the data provider. Its ten hybrids, six locations and three replications describe a separate yield trial; its experimental design and hybrid identities cannot be assigned to the present workbook.

## Metadata limitations

| Item | Status |
|---|---|
| Data provider and permission | Confirmed by project author |
| Field conditions and recorded temperatures | Reported by project author; original protocol unavailable |
| Study year, record-level location and exposure duration | Not documented |
| Physical experimental unit and replication independence | Not documented |
| Initial seed count and mortality denominator | Ten suggested by coding, not confirmed |
| Germination variable definitions and timing | Not documented |
| Growth aggregation and measurement timing | Not documented |
| Mortality versus failure to germinate | Ambiguous in two records |
| Genotype names and pedigree | Unavailable; anonymized identifiers retained |
| Reasons for missing measurements | Not fully established |

No missing observations are imputed. The 0–10 mortality coding is not a verified denominator; report recorded counts rather than mortality percentages. Three records contain growth measurements with mortality count 10. Replications 1 and 2 at 45 °C have identical mortality profiles. These observations are retained and flagged in the validation outputs.
