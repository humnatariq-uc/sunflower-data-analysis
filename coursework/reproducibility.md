# Reproducing the analysis

Open the RStudio project and run from the repository root using R 4.6.1 (the version recorded in `renv.lock`).

## Restore the package environment

The project activates renv through `.Rprofile`. Restore the recorded package versions:

```r
renv::restore()
renv::status()
source("run_analysis.R")
```

For a minimal installation without version locking, `source("setup.R")` installs missing direct dependencies listed in `requirements.txt`. The lockfile is preferred for the final analysis.

## Workflow verification

The master script runs eleven analysis and visualization scripts, verifies 36 expected output files and confirms that the original workbook is unchanged. The local workflow was successfully executed both before and after environment isolation: 168 experimental records, 1,008 record–trait rows, 14 passed validation checks and three review findings. Earlier coursework exercises are not required by the master script.

Run documentation is saved in `results/workflow/`, including package versions, session information and output sizes.

## Continuous integration

The GitHub Actions workflow (`.github/workflows/reproduce.yml`) restores the lockfile on a Windows runner with R 4.6.1. It removes existing generated outputs only in the temporary CI workspace before running the master script, preventing pre-existing files from satisfying output checks. A successful run provides downloadable regenerated results and figures through the Actions tab. CI does not commit these files back to the repository.

The local verification has passed; independent CI verification must be confirmed from the Actions run. Minor rendering differences across systems and available serif fonts remain possible. Output existence and validation checks do not establish pixel-identical graphics or verify every numeric result against an external reference.

Review findings are retained rather than silently corrected. The workflow supports descriptive analyses, not causal or confirmatory conclusions.
