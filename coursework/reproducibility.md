# Reproducing the analysis

Open the RStudio project and run from the repository root.

```r
source("setup.R")
source("run_analysis.R")
```

The setup installs only missing direct dependencies. The master script runs the eleven analysis and visualization scripts in order, verifies 36 expected output files and checks that the original workbook has not changed. Previous weekly exercises and exploratory scripts are retained but are not required by the final workflow.

The run records R and package versions and output sizes in `results/workflow/`. Figures use deterministic jitter and label-placement seeds where applicable. Minor differences in rendering across operating systems and available serif fonts are possible. Exact package-version restoration requires a version lockfile; the requirements list and recorded versions alone do not lock dependencies.

Review findings are retained and documented rather than silently corrected. The workflow reproduces descriptive summaries and figures, not causal or confirmatory conclusions.
