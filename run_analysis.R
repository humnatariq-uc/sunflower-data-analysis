# Reproduce the complete sunflower analysis from the project root.
# Install missing packages with source("setup.R") before running.

run_analysis <- function() {
  raw_file <- "data/raw/sunflower_raw_data.xlsx"
  if (!file.exists(raw_file)) {
    stop("Open the RStudio project and run this script from the project root.")
  }
  required <- scan("requirements.txt", what = character(), quiet = TRUE)
  missing <- required[!vapply(required, requireNamespace,
                             logical(1), quietly = TRUE)]
  if (length(missing)) {
    stop("Missing packages: ", paste(missing, collapse = ", "),
         ". Run source('setup.R') first.", call. = FALSE)
  }
  if (!capabilities("cairo")) {
    stop("Cairo graphics support is required for the vector PDF exports.")
  }

  scripts <- c(
    "07_prepare_validate.R",
    "08_exploratory_analysis.R",
    "09_genotype_analysis.R",
    "10_figure_availability.R",
    "11_figure_growth.R",
    "12_figure_mortality.R",
    "13_figure_genotype_growth.R",
    "14_figure_relative_growth.R",
    "15_figure_growth_mortality.R",
    "16_figure_germination_leaf.R",
    "17_figure_correlations.R"
  )
  scripts <- file.path("scripts", scripts)
  stopifnot(all(file.exists(scripts)))
  raw_checksum <- tools::md5sum(raw_file)

  # Use a large, non-file graphics device for optional print() calls.
  # Publication figures are saved by each script with explicit dimensions.
  grDevices::pdf(NULL, width = 18, height = 14)
  device <- grDevices::dev.cur()
  on.exit({
    if (device %in% grDevices::dev.list()) grDevices::dev.off(device)
  }, add = TRUE)

  for (i in seq_along(scripts)) {
    message("\n[", i, "/", length(scripts), "] ", scripts[i])
    source(scripts[i], local = new.env(parent = globalenv()),
           encoding = "UTF-8")
  }

  figures <- c(
    "01_measurement_availability",
    "02_growth_distributions",
    "03_mortality_replication",
    "04_genotype_growth",
    "05_relative_growth",
    "06_growth_mortality_relationships",
    "07_germination_leaf_temperature",
    "08_trait_correlations"
  )
  expected <- c(
    "data/processed/sunflower_clean.csv",
    "data/processed/sunflower_long.csv",
    file.path("results/validation", c(
      "validation_report.csv", "flagged_records.csv", "replication_matches.csv",
      "trait_availability.csv", "replication_summary.csv", "session_info.txt")),
    file.path("results/eda", paste0(c(
      "trait_summary_temperature", "trait_summary_genotype", "mortality_frequency",
      "availability_by_mortality", "germination_pairs", "trait_associations"), ".csv")),
    file.path("results/genotypes", paste0(c(
      "genotype_profiles", "growth_change_reference", "mortality_change",
      "growth_sensitivity", "extreme_heat_profiles", "mortality_sensitivity"), ".csv")),
    file.path("figures/publication", paste0(figures, ".png")),
    file.path("figures/publication", paste0(figures, ".pdf"))
  )
  if (!all(file.exists(expected)) || any(file.info(expected)$size <= 0)) {
    stop("One or more expected outputs are missing or empty.")
  }

  checks <- read.csv("results/validation/validation_report.csv")
  stopifnot(nrow(read.csv("data/processed/sunflower_clean.csv")) == 168,
            nrow(read.csv("data/processed/sunflower_long.csv")) == 1008,
            !any(checks$status == "FAIL"),
            identical(raw_checksum, tools::md5sum(raw_file)))

  dir.create("results/workflow", recursive = TRUE, showWarnings = FALSE)
  versions <- data.frame(
    package = required,
    version = vapply(required, function(p) as.character(packageVersion(p)), character(1))
  )
  write.csv(versions, "results/workflow/package_versions.csv", row.names = FALSE)
  writeLines(capture.output(sessionInfo()), "results/workflow/session_info.txt")
  write.csv(data.frame(file = expected, size_bytes = file.info(expected)$size),
            "results/workflow/output_inventory.csv", row.names = FALSE)

  message("\nWorkflow complete: 168 records, 1008 record-trait rows, ",
          sum(checks$status == "PASS"), " passed checks and ",
          sum(checks$status == "REVIEW"), " review findings.")
  message("Verified ", length(expected), " output files, including eight figures in two formats.")
  message("Original workbook unchanged. See results/workflow/ for the run documentation.")
}

run_analysis()
