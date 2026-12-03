# Exploratory analysis of the validated sunflower dataset.
# Run scripts/07_prepare_validate.R before this script.
library(dplyr)
library(tidyr)
source("R/data_helpers.R")

dat <- read.csv("data/processed/sunflower_clean.csv")
long <- read.csv("data/processed/sunflower_long.csv")

stopifnot(nrow(dat) == 168, nrow(long) == 1008,
          !anyDuplicated(dat$record_id),
          !anyDuplicated(long[c("record_id", "trait")]))

# Return NA rather than NaN or Inf when no observations are available.
# Standard deviations require at least two measured values.
safe_stat <- function(x, fun, min_n = 1L) {
  x <- x[!is.na(x)]
  if (length(x) < min_n) return(NA_real_)
  as.numeric(fun(x))
}

# One common summary function keeps all groups comparable.
describe_traits <- function(x, ...) {
  x |>
    group_by(...) |>
    summarise(
      n_total = n(),
      n_available = sum(!is.na(value)),
      n_missing = sum(is.na(value)),
      pct_available = 100 * n_available / n_total,
      mean = safe_stat(value, mean),
      sd = safe_stat(value, sd, 2L),
      median = safe_stat(value, median),
      q1 = safe_stat(value, function(x) quantile(x, 0.25)),
      q3 = safe_stat(value, function(x) quantile(x, 0.75)),
      minimum = safe_stat(value, min),
      maximum = safe_stat(value, max),
      .groups = "drop"
    )
}

# 1. All six traits by temperature and by genotype.
# Groups without measurements are retained with NA statistics.
by_temperature <- describe_traits(long, temperature_c, trait, unit)
by_genotype <- describe_traits(long, genotype_id, temperature_c, trait, unit)

# 2. Count frequencies at temperatures where mortality was recorded.
# These are frequencies of records, not mortality percentages of seeds.
mortality_frequency <- dat |>
  filter(!is.na(mortality_count)) |>
  count(temperature_c, mortality_count, name = "n_records") |>
  complete(temperature_c, mortality_count = 0:10,
           fill = list(n_records = 0L)) |>
  group_by(temperature_c) |>
  mutate(pct_records = 100 * n_records / sum(n_records)) |>
  ungroup()

# 3. Examine whether availability of growth and leaf measurements
# varies with the recorded mortality count.
availability_by_mortality <- dat |>
  filter(!is.na(mortality_count)) |>
  pivot_longer(c(shoot_length_cm, root_length_cm, leaf_temp_c),
               names_to = "trait", values_to = "value") |>
  group_by(temperature_c, mortality_count, trait) |>
  summarise(n_records = n(),
            n_available = sum(!is.na(value)),
            n_missing = sum(is.na(value)),
            pct_available = 100 * n_available / n_records,
            .groups = "drop")

# 4. Summarize the two germination variables where both are recorded.
# Their measurement timing is unknown, so this is not a germination rate.
germination_pairs <- dat |>
  filter(!is.na(germination_1), !is.na(germination_2)) |>
  group_by(temperature_c, genotype_id) |>
  summarise(n_pairs = n(),
            mean_germination_1 = mean(germination_1),
            mean_germination_2 = mean(germination_2),
            mean_recorded_difference = mean(germination_2 - germination_1),
            .groups = "drop")

# 5. Associations among traits within each temperature condition.
# Use paired available records and report the sample size for each pair.
# Correlations with fewer than three observations or constant values
# are undefined. These are descriptive, not tests of causal effects.
traits <- c("shoot_length_cm", "root_length_cm", "germination_1",
            "germination_2", "leaf_temp_c", "mortality_count")
pairs <- combn(traits, 2, simplify = FALSE)
correlations <- list()
for (temp in sort(unique(dat$temperature_c))) {
  d <- filter(dat, temperature_c == temp)
  for (pair in pairs) {
    x <- d[[pair[1]]]
    y <- d[[pair[2]]]
    keep <- complete.cases(x, y)
    x <- x[keep]
    y <- y[keep]
    n <- length(x)
    rho <- if (n >= 3 && length(unique(x)) > 1 &&
               length(unique(y)) > 1) {
      cor(x, y, method = "spearman")
    } else NA_real_
    correlations[[length(correlations) + 1L]] <- data.frame(
      temperature_c = temp, trait_x = pair[1], trait_y = pair[2],
      n_pairs = n, spearman_rho = rho
    )
  }
}
trait_associations <- bind_rows(correlations)

# Save reproducible summaries, without overwriting previous coursework.
outputs <- list(
  trait_summary_temperature = by_temperature,
  trait_summary_genotype = by_genotype,
  mortality_frequency = mortality_frequency,
  availability_by_mortality = availability_by_mortality,
  germination_pairs = germination_pairs,
  trait_associations = trait_associations
)
for (nm in names(outputs)) {
  write_project_csv(outputs[[nm]], file.path("results", "eda", paste0(nm, ".csv")))
}

print(as.data.frame(select(by_temperature, temperature_c, trait,
                           n_available, n_missing, mean, sd)), row.names = FALSE)
cat("\nEDA complete:", length(outputs), "summary files saved in results/eda/.\n")
