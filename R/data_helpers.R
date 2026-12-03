# Reusable data preparation helpers (Environmental Data Visualization).
# All file paths are relative to the project root.

write_project_csv <- function(x, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(x, path, row.names = FALSE, na = "NA")
}

# Explicit parsing prevents invalid text from silently becoming missing data.
parse_numeric <- function(x, variable) {
  out <- suppressWarnings(as.numeric(x))
  bad <- !is.na(x) & (!is.finite(out) | is.na(out))
  if (any(bad)) {
    stop(sprintf("Invalid numeric entries in %s (imported row(s): %s)",
                 variable, paste(which(bad), collapse = ", ")), call. = FALSE)
  }
  out
}

# Compare the existing standardized count with a documented interpretation
# of the raw text. This is an audit only: never overwrite the supplied count.
decode_mortality <- function(x) {
  normalized <- tolower(trimws(x))
  normalized <- gsub("[[:space:]]+", " ", normalized)
  out <- suppressWarnings(as.numeric(normalized))
  out[!is.na(normalized) & normalized == "all alive"] <- 0
  out[!is.na(normalized) & normalized == "all dead"] <- 10
  ambiguous <- !is.na(normalized) & grepl("not germinat", normalized)
  # The original coding uses 10 for the ambiguous category; do not infer death.
  out[ambiguous] <- NA_real_
  data.frame(expected_count = out, ambiguous = ambiguous,
             unrecognized = !is.na(normalized) & is.na(out) & !ambiguous)
}

# A named check produces a tidy row that can be read by R or spreadsheet tools.
check_result <- function(check, ok, detail, severity = "error") {
  data.frame(check = check, severity = severity,
             status = if (isTRUE(ok)) "PASS" else if (severity == "error") "FAIL" else "REVIEW",
             detail = as.character(detail), stringsAsFactors = FALSE)
}

is_integer_value <- function(x) {
  !is.na(x) & is.finite(x) & x == floor(x)
}

# Report exact mortality-profile matches across replication pairs. Matching
# vectors are not proof of duplicated experiments; they require verification.
replication_matches <- function(dat) {
  rows <- list()
  for (temp in sort(unique(dat$temperature_c))) {
    d <- dat[dat$temperature_c == temp, ]
    for (pair in combn(sort(unique(d$replication)), 2, simplify = FALSE)) {
      a <- d[d$replication == pair[1], c("genotype", "mortality_count")]
      b <- d[d$replication == pair[2], c("genotype", "mortality_count")]
      z <- merge(a, b, by = "genotype", suffixes = c("_a", "_b"))
      complete <- !is.na(z$mortality_count_a) & !is.na(z$mortality_count_b)
      if (nrow(z) > 0 && all(complete) &&
          all(z$mortality_count_a == z$mortality_count_b)) {
        rows[[length(rows) + 1L]] <- data.frame(
          temperature_c = temp, replication_a = pair[1],
          replication_b = pair[2], genotypes_compared = nrow(z))
      }
    }
  }
  if (length(rows)) do.call(rbind, rows) else
    data.frame(temperature_c = numeric(), replication_a = numeric(),
               replication_b = numeric(), genotypes_compared = integer())
}
