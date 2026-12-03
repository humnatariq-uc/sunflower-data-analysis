# Integrated descriptive analysis of genotype response profiles.
# Run after data preparation and exploratory analysis.
library(dplyr)
library(tidyr)
source("R/data_helpers.R")

dat <- read.csv("data/processed/sunflower_clean.csv")
stopifnot(nrow(dat) == 168, !anyDuplicated(dat$record_id))

mean_available <- function(x) {
  if (all(is.na(x))) NA_real_ else mean(x, na.rm = TRUE)
}

# 1. Summarize growth and recorded mortality together.
# Mortality is a recorded count, not a confirmed seed mortality rate.
profiles <- dat |>
  group_by(genotype_id, temperature_c) |>
  summarise(
    n_records = n(),
    n_shoot = sum(!is.na(shoot_length_cm)),
    n_root = sum(!is.na(root_length_cm)),
    n_paired_growth = sum(complete.cases(shoot_length_cm, root_length_cm)),
    mean_shoot_cm = mean_available(shoot_length_cm),
    mean_root_cm = mean_available(root_length_cm),
    n_mortality = sum(!is.na(mortality_count)),
    mean_mortality_count = mean_available(mortality_count),
    n_leaf = sum(!is.na(leaf_temp_c)),
    mean_leaf_temp_c = mean_available(leaf_temp_c),
    .groups = "drop"
  )

# 2. Compare growth with the 25 C reference within each genotype.
# Relative differences describe measured values only.
reference <- profiles |>
  filter(temperature_c == 25) |>
  select(genotype_id, reference_shoot_cm = mean_shoot_cm,
         reference_root_cm = mean_root_cm)

changes <- profiles |>
  filter(temperature_c != 25) |>
  left_join(reference, by = "genotype_id") |>
  mutate(
    shoot_difference_cm = mean_shoot_cm - reference_shoot_cm,
    root_difference_cm = mean_root_cm - reference_root_cm,
    shoot_change_pct = if_else(reference_shoot_cm > 0,
      100 * shoot_difference_cm / reference_shoot_cm, NA_real_),
    root_change_pct = if_else(reference_root_cm > 0,
      100 * root_difference_cm / reference_root_cm, NA_real_)
  )

# 3. Contrast mortality counts at 40 and 45 C.
mortality_change <- profiles |>
  filter(temperature_c %in% c(40, 45)) |>
  select(genotype_id, temperature_c, mean_mortality_count, n_mortality) |>
  pivot_wider(names_from = temperature_c,
              values_from = c(mean_mortality_count, n_mortality),
              names_glue = "{.value}_{temperature_c}") |>
  mutate(mortality_count_difference =
           mean_mortality_count_45 - mean_mortality_count_40)

# 4. Sensitivity to genotype composition and unequal measurement counts.
# Use the same seven (or however many meet the rule) genotypes at all
# temperatures, and give each genotype equal weight in the sensitivity mean.
# This does not correct selection among records within each genotype.
common_genotypes <- profiles |>
  group_by(genotype_id) |>
  summarise(common = n_distinct(temperature_c) == 3 &&
              all(n_paired_growth > 0), .groups = "drop") |>
  filter(common) |>
  pull(genotype_id)

sensitivity <- bind_rows(
  dat |>
    group_by(temperature_c) |>
    summarise(n_genotypes_shoot = n_distinct(genotype_id[!is.na(shoot_length_cm)]),
              n_genotypes_root = n_distinct(genotype_id[!is.na(root_length_cm)]),
              n_shoot = sum(!is.na(shoot_length_cm)),
              n_root = sum(!is.na(root_length_cm)),
              mean_shoot_cm = mean_available(shoot_length_cm),
              mean_root_cm = mean_available(root_length_cm),
              .groups = "drop") |>
    mutate(method = "All available records"),
  profiles |>
    group_by(temperature_c) |>
    summarise(n_genotypes_shoot = sum(n_shoot > 0),
              n_genotypes_root = sum(n_root > 0),
              n_shoot = sum(n_shoot), n_root = sum(n_root),
              mean_shoot_cm = mean_available(mean_shoot_cm),
              mean_root_cm = mean_available(mean_root_cm),
              .groups = "drop") |>
    mutate(method = "All available genotypes, equal weights"),
  profiles |>
    filter(genotype_id %in% common_genotypes) |>
    group_by(temperature_c) |>
    summarise(n_genotypes_shoot = sum(n_shoot > 0),
              n_genotypes_root = sum(n_root > 0),
              n_shoot = sum(n_shoot), n_root = sum(n_root),
              mean_shoot_cm = mean_available(mean_shoot_cm),
              mean_root_cm = mean_available(mean_root_cm),
              .groups = "drop") |>
    mutate(method = "Common genotypes, equal weights")
) |>
  select(method, everything())

# 5. Retain all 14 genotypes in the 45 C profile, including those
# without growth measurements. No composite tolerance score is imposed.
extreme_heat <- profiles |>
  filter(temperature_c == 45) |>
  mutate(growth_available = n_paired_growth > 0) |>
  arrange(mean_mortality_count, genotype_id)

# 6. Sensitivity of mortality summaries to the ambiguous wording.
# The primary analysis retains the original count for every record.
mortality_sensitivity <- bind_rows(
  dat |>
    filter(!is.na(mortality_count)) |>
    mutate(method = "All recorded mortality counts"),
  dat |>
    filter(!is.na(mortality_count),
           !grepl("not germinat", mortality_raw, ignore.case = TRUE)) |>
    mutate(method = "Excluding ambiguous non-germination labels")
) |>
  group_by(method, temperature_c) |>
  summarise(n_records = n(), mean_mortality_count = mean(mortality_count),
            .groups = "drop")

outputs <- list(
  genotype_profiles = profiles,
  growth_change_reference = changes,
  mortality_change = mortality_change,
  growth_sensitivity = sensitivity,
  extreme_heat_profiles = extreme_heat,
  mortality_sensitivity = mortality_sensitivity
)
for (nm in names(outputs)) {
  write_project_csv(outputs[[nm]],
                    file.path("results", "genotypes", paste0(nm, ".csv")))
}

cat("Common genotypes:", paste(common_genotypes, collapse = ", "), "\n")
print(as.data.frame(select(extreme_heat, genotype_id, n_paired_growth,
                           mean_shoot_cm, mean_root_cm, mean_mortality_count)),
      row.names = FALSE)
print(as.data.frame(sensitivity), row.names = FALSE)
cat("\nIntegrated analysis complete:", length(outputs),
    "summary files saved in results/genotypes/.\n")
