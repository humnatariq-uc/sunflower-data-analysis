# Sunflower responses to high temperatures

### Exploring genotypic variation, measurement availability and recorded mortality through reproducible analysis in R

**Humna Tariq** · Environmental Data Visualization (AGP3141)  
Pontificia Universidad Católica de Chile

<p align="center">
  <a href="https://humnatariq-uc.github.io/sunflower-data-analysis/"><img alt="Open interactive research website" src="https://img.shields.io/badge/EXPLORE_LIVE_WEBSITE-173E30?style=for-the-badge"></a>
  <a href="reports/final_report.pdf"><img alt="Scientific report PDF" src="https://img.shields.io/badge/SCIENTIFIC_REPORT-PDF-D4A43C?style=for-the-badge"></a>
  <a href="https://github.com/humnatariq-uc/sunflower-data-analysis/actions/workflows/reproduce.yml"><img alt="Reproduce sunflower analysis workflow" src="https://github.com/humnatariq-uc/sunflower-data-analysis/actions/workflows/reproduce.yml/badge.svg?branch=improvement%2Fdata-validation"></a>
</p>

**[Live research website](https://humnatariq-uc.github.io/sunflower-data-analysis/) · [Scientific report](reports/final_report.pdf) · [Data documentation](data/metadata/data_source.md) · [Reproduce the analysis](#reproduce-the-analysis)**

![Graphical abstract summarizing the sunflower dataset, analytical workflow and three key findings](figures/graphical_abstract.png)

## Research at a glance

How do sunflower (*Helianthus annuus* L.) genotypes differ in their observed responses across recorded temperature conditions, and how does measurement availability influence the interpretation of those responses?

The project integrates data validation, exploratory analysis, genotype-level comparisons and scientific visualization to investigate this question. The central insight is that observed growth must be interpreted alongside recorded mortality and missing measurements.

| Genotypes | Records | Recorded temperatures | Replication identifiers per combination |
|:---:|:---:|:---:|:---:|
| **14** | **168** | **25, 40 and 45°C** | **4** |

## Three key findings

| Finding | Evidence | Interpretation |
|---|---|---|
| **01 · Higher recorded mortality** | Mean count increased from **3.02 at 40°C to 7.89 at 45°C** (56 records each). | More adverse recorded outcomes at 45°C; the mortality denominator is unverified. |
| **02 · Selective measurement availability** | Shoot and root availability declined from **100% at 25°C to 26.8% at 45°C**. All 41 records missing both growth measurements at 45°C had recorded mortality counts of 9 or 10. | Higher observed mean growth at 45°C does not demonstrate improved growth or heat tolerance. |
| **03 · Contrasting genotype profiles** | Only **7 of 14 genotypes** had paired growth observations at 45°C. G13 had the lowest mean recorded mortality count (4.00); G03 and G02 had the greatest observed mean shoot and root lengths, respectively. | Contrasting profiles identify candidates for further investigation, not a validated tolerance ranking. |

[Explore the findings and interactive genotype dashboard](https://humnatariq-uc.github.io/sunflower-data-analysis/)

## Research outputs

| Resource | Access |
|---|---|
| Interactive website | [Open live website](https://humnatariq-uc.github.io/sunflower-data-analysis/) |
| Final scientific report | [PDF](reports/final_report.pdf) · [HTML file](reports/final_report.html) · [Quarto source](reports/final_report.qmd) |
| Scientific figures | [Eight publication-quality figures (600 DPI PNG and vector PDF)](figures/publication/) |
| Analytical results | [Exploratory summaries](results/eda/) · [Genotype profiles](results/genotypes/) |
| Data validation | [Validation report](results/validation/validation_report.csv) · [Records requiring review](results/validation/flagged_records.csv) |
| R analysis | [Master script](run_analysis.R) · [Script guide](scripts/README.md) |
| Bibliography | [References](reports/references.bib) |

The website includes an animated sunflower landscape, interactive temperature and genotype filters, measurement availability, downloadable summaries and an interactive figure viewer. The landscape is illustrative, not a photograph or simulation of the study site.

## Dataset and objectives

The [original workbook](data/raw/sunflower_raw_data.xlsx) was provided by Rizwana Qamar, Scientific Officer at the Oilseeds Research Institute, Ayub Agricultural Research Institute (AARI), Faisalabad, Pakistan, with permission to share. The project author reports natural field conditions. The original measurement protocol and independent experimental unit are unconfirmed.

The analysis addresses three objectives:

1. Describe observed variation in shoot and root length, two germination variables, leaf temperature and recorded mortality.
2. Evaluate measurement availability and its implications for interpretation.
3. Identify contrasting genotype profiles by integrating observed growth and recorded mortality.

The original workbook is preserved. Earlier coursework is separated in the [historical analysis archive](coursework/early-analysis/README.md); only the current analytical pipeline is used for final results. Processed datasets use anonymous identifiers G01–G14 and retain missing measurements as missing, not zero. See the [variable dictionary](data/metadata/data_dictionary.csv), [genotype dictionary](data/metadata/genotype_dictionary.csv) and [dataset provenance](data/metadata/data_source.md).

## Reproduce the analysis

Open the [RStudio project](sunflower-data-analysis.Rproj) from the repository root. The analysis uses **R 4.6.1** and package versions recorded in [renv.lock](renv.lock).

Run in the R console:

```r
renv::restore()
source("run_analysis.R")
```

The master workflow prepares the data, validates the records, generates exploratory and genotype summaries, produces all eight scientific figures, and checks the expected outputs.

| Verification | Recorded result |
|---|---:|
| Wide-format records | 168 |
| Record–trait rows | 1,008 |
| Validation checks passed | 14 |
| Failed checks | 0 |
| Findings requiring review | 3 |
| Expected workflow outputs verified | 36 |

See the [workflow output inventory](results/workflow/output_inventory.csv), [package versions](results/workflow/package_versions.csv) and [session information](results/workflow/session_info.txt). Independent execution is supported by [GitHub Actions](.github/workflows/reproduce.yml); a [successful verification run](https://github.com/humnatariq-uc/sunflower-data-analysis/actions/runs/47051595195) is available.

### Render the research outputs

With Quarto installed, run from the project root in the terminal:

```bash
quarto render website/index.qmd --to html
quarto render reports/final_report.qmd --to html
```

For PDF rendering, a working LaTeX installation is also required:

```bash
quarto render reports/final_report.qmd --to pdf
```

The website reads the generated analytical outputs. Its published HTML is stored in `docs/index.html`. After rendering a revised website, copy the generated `website/index.html` to `docs/index.html` for GitHub Pages.

## Repository structure

```text
sunflower-data-analysis/
├── data/
│   ├── raw/          Original workbook
│   ├── processed/    Analysis-ready wide and long datasets
│   └── metadata/     Dictionaries and provenance
├── R/                Reusable data functions
├── scripts/          Validation, analysis and figure scripts
├── figures/          Graphical abstract and scientific figures
├── results/          Validation, EDA, genotype and workflow outputs
├── reports/          Scientific report and bibliography
├── website/          Quarto source, CSS and interactive components
├── docs/             Published GitHub Pages HTML
├── coursework/       Earlier activities, archive and analytical documentation
├── .github/workflows/ Automated reproducibility checks
├── renv.lock         Locked package versions
└── run_analysis.R    Master analytical workflow
```

## Interpretation and limitations

This is an exploratory analysis of observational records. Temperature associations cannot be separated from potential confounding by field conditions, season, exposure duration or other environmental factors. Unknown measurement timing, an unverified mortality denominator, three review findings and uncertain replication independence limit inference. No missing observation is replaced with zero. The results do not establish causal temperature effects or definitive genotype tolerance.

## Acknowledgments

The author thanks Rizwana Qamar for providing the dataset and acknowledges the guidance received during AGP3141 at Pontificia Universidad Católica de Chile. A [related sunflower study by Qamar et al. (2023)](https://doi.org/10.22194/JGIAS/23.1087) provides research context but describes a separate trial; its design is not attributed to these records.

*AI tools were used to support understanding and improve code and visualizations.* AI assistance also supported website development and report drafting. The author is responsible for verifying the analysis, results and interpretation.

---

**Humna Tariq** · AGP3141 · Environmental Data Visualization  
[Return to the live research website](https://humnatariq-uc.github.io/sunflower-data-analysis/)
