# Stage 1: import, validate and prepare the original sunflower workbook.
# Run from the repository root: Rscript scripts/07_prepare_validate.R
# The original Excel file and previous coursework are never modified.

required_packages <- c("readxl", "dplyr", "tidyr")
missing_packages <- required_packages[!vapply(required_packages, requireNamespace,
                                               logical(1), quietly = TRUE)]
if (length(missing_packages)) {
  stop("Install required packages: ", paste(missing_packages, collapse = ", "),
       call. = FALSE)
}
suppressPackageStartupMessages({
  library(readxl)
  library(dplyr)
  library(tidyr)
})
source("R/data_helpers.R")
input <- "data/raw/sunflower_raw_data.xlsx"
if (!file.exists(input)) stop("Run from the repository root; workbook not found.")
if (!"data" %in% excel_sheets(input)) stop("Expected workbook sheet: data.")

# Import all fields as text to preserve mixed numeric/text mortality entries.
# Convert numeric fields explicitly, with a clear error for invalid entries.
raw <- read_excel(input, sheet = "data", col_types = "text",
                  trim_ws = FALSE, .name_repair = "minimal")
expected_cols <- c("treatment", "temperature_c", "replication", "genotype",
                   "shoot_length_cm", "root_length_cm", "germination_1",
                   "germination_2", "leaf_temp_c", "mortality_raw", "mortality_count")
if (!identical(names(raw), expected_cols)) {
  stop("Workbook columns differ from the documented schema. Check the source.",
       call. = FALSE)
}
dat <- raw
numeric_cols <- setdiff(expected_cols, c("treatment", "mortality_raw"))
for (nm in numeric_cols) dat[[nm]] <- parse_numeric(raw[[nm]], nm)

# Structural checks: these must pass before generating clean datasets.
key_cols <- c("genotype", "temperature_c", "replication")
key <- function(x) do.call(paste, c(x[key_cols], sep = "|"))
expected_grid <- expand.grid(genotype = 1:14, temperature_c = c(25, 40, 45),
                             replication = 1:4)
counts <- dat |> count(genotype, temperature_c, name = "records")
mort <- dat$mortality_count[!is.na(dat$mortality_count)]
germ <- c(dat$germination_1, dat$germination_2)
germ <- germ[!is.na(germ)]
lengths <- c(dat$shoot_length_cm, dat$root_length_cm)
lengths <- lengths[!is.na(lengths)]
dictionary <- read.csv("data/metadata/data_dictionary.csv", stringsAsFactors = FALSE)
genotypes <- read.csv("data/metadata/genotype_dictionary.csv", stringsAsFactors = FALSE,
                      colClasses = "character", na.strings = "")
# Convert quoted genotype codes after CSV import.
genotypes$genotype <- parse_numeric(genotypes$genotype, "genotype dictionary")
report <- bind_rows(
  check_result("Record count", nrow(dat) == 168, paste(nrow(dat), "records; expected 168")),
  check_result("Genotypes", setequal(dat$genotype, 1:14), "Expected identifiers 1–14"),
  check_result("Temperature treatments", setequal(dat$temperature_c, c(25,40,45)), "Expected 25, 40 and 45"),
  check_result("Replication identifiers", setequal(dat$replication, 1:4), "Expected identifiers 1–4"),
  check_result("Unique experimental key", !anyNA(dat[key_cols]) && !anyDuplicated(key(dat)),
               paste(sum(duplicated(key(dat))), "duplicate keys")),
  check_result("Complete experimental grid", setequal(key(dat), key(expected_grid)),
               "All 168 genotype × temperature × replication combinations expected"),
  check_result("Four records per combination", nrow(counts) == 42 && all(counts$records == 4),
               paste(nrow(counts), "genotype–temperature groups")),
  check_result("Treatment label consistency",
               !anyNA(dat$treatment) && all(trimws(dat$treatment) == paste0(dat$temperature_c, "C")),
               "Labels must correspond to nominal temperatures"),
  check_result("Nonnegative lengths", all(is.finite(lengths) & lengths >= 0),
               "Recorded shoot and root lengths must be nonnegative"),
  check_result("Mortality coding range", all(is_integer_value(mort) & mort >= 0 & mort <= 10),
               "Observed coding range 0–10; not a verified denominator"),
  check_result("Germination provisional range", all(is_integer_value(germ) & germ >= 0 & germ <= 10),
               "Observed coding 0–10; biological definition still pending", "warning"),
  check_result("Variable dictionary coverage", !anyDuplicated(dictionary$variable_name) &&
                 setequal(dictionary$variable_name, names(dat)), "Dictionary must cover all raw fields"),
  check_result("Genotype dictionary coverage", !anyDuplicated(genotypes$genotype) &&
                 !anyDuplicated(genotypes$genotype_id) &&
                 !anyNA(genotypes$genotype_id) && setequal(genotypes$genotype, 1:14),
               "One unique anonymous label per genotype")
)
if (any(report$status == "FAIL")) {
  write_project_csv(report, "results/validation/validation_report.csv")
  stop("Structural validation failed. Inspect results/validation/validation_report.csv.",
       call. = FALSE)
}

# Add stable identifiers and join genotype metadata; original variables retained.
dat <- dat |>
  left_join(genotypes |> select(genotype, genotype_id), by = "genotype") |>
  mutate(record_id = sprintf("T%02d_%s_R%02d", temperature_c, genotype_id, replication),
         .before = 1)
decoded <- decode_mortality(dat$mortality_raw)
flags <- dat |>
  mutate(expected_mortality_count = decoded$expected_count,
         ambiguous_mortality = decoded$ambiguous,
         unrecognized_mortality = decoded$unrecognized,
         count_mismatch = !is.na(expected_mortality_count) &
           (is.na(mortality_count) | mortality_count != expected_mortality_count),
         raw_count_missing_mismatch = xor(is.na(mortality_raw), is.na(mortality_count)),
         complete_count_with_growth = !is.na(mortality_count) & mortality_count == 10 &
           (!is.na(shoot_length_cm) | !is.na(root_length_cm))) |>
  filter(ambiguous_mortality | unrecognized_mortality | count_mismatch |
           raw_count_missing_mismatch | complete_count_with_growth) |>
  select(record_id, genotype, temperature_c, replication, mortality_raw,
         mortality_count, expected_mortality_count, shoot_length_cm, root_length_cm,
         ambiguous_mortality, unrecognized_mortality, count_mismatch,
         raw_count_missing_mismatch, complete_count_with_growth)
matches <- replication_matches(dat)
report <- bind_rows(
  report,
  check_result("Mortality raw/count agreement", !any(flags$count_mismatch |
               flags$raw_count_missing_mismatch | flags$unrecognized_mortality),
               "Inspect flagged rows; ambiguous labels audited separately", "warning"),
  check_result("Ambiguous mortality wording", !any(flags$ambiguous_mortality),
               paste(sum(flags$ambiguous_mortality), "rows refer to non-germination"), "warning"),
  check_result("Growth with mortality count 10", !any(flags$complete_count_with_growth),
               paste(sum(flags$complete_count_with_growth), "rows; confirm timing and denominator"), "warning"),
  check_result("Identical mortality profiles across replications", nrow(matches) == 0,
               paste(nrow(matches), "matching replication pairs; verify source and independence"), "warning")
)

# Long format: one row per record and quantitative trait, including missing values.
traits <- c("shoot_length_cm", "root_length_cm", "germination_1",
            "germination_2", "leaf_temp_c", "mortality_count")
long <- dat |>
  select(record_id, genotype, genotype_id, temperature_c, treatment, replication,
         all_of(traits)) |>
  pivot_longer(cols = all_of(traits), names_to = "trait", values_to = "value") |>
  left_join(dictionary |> select(variable_name, unit),
            by = c("trait" = "variable_name")) |>
  mutate(available = !is.na(value))

# Missingness summary distinguishes no observations from unknown biological cause.
availability <- long |>
  group_by(temperature_c, trait) |>
  summarise(n_total = n(), n_available = sum(available),
            n_missing = sum(!available), pct_available = 100 * mean(available),
            .groups = "drop")
rep_summary <- dat |>
  group_by(temperature_c, replication) |>
  summarise(n_records = n(), n_mortality = sum(!is.na(mortality_count)),
            mean_mortality_count = if (all(is.na(mortality_count))) NA_real_ else
              mean(mortality_count, na.rm = TRUE),
            n_count_10 = if (all(is.na(mortality_count))) NA_integer_ else
              sum(mortality_count == 10, na.rm = TRUE),
            n_shoot = sum(!is.na(shoot_length_cm)),
            n_root = sum(!is.na(root_length_cm)), .groups = "drop")

write_project_csv(dat, "data/processed/sunflower_clean.csv")
write_project_csv(long, "data/processed/sunflower_long.csv")
write_project_csv(report, "results/validation/validation_report.csv")
write_project_csv(flags, "results/validation/flagged_records.csv")
write_project_csv(matches, "results/validation/replication_matches.csv")
write_project_csv(availability, "results/validation/trait_availability.csv")
write_project_csv(rep_summary, "results/validation/replication_summary.csv")
writeLines(capture.output(sessionInfo()), "results/validation/session_info.txt")
print(report, row.names = FALSE)
cat("\nStage 1 complete:", nrow(dat), "records;", nrow(long), "record–trait rows.\n")
cat("REVIEW findings are retained, not deleted or silently corrected.\n")
