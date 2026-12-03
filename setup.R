# Install only missing packages from CRAN.
# Run from the repository root.
required <- scan("requirements.txt", what = character(), quiet = TRUE)
missing <- required[!vapply(required, requireNamespace,
                           logical(1), quietly = TRUE)]
if (length(missing)) {
  install.packages(missing, repos = "https://cloud.r-project.org")
}
stopifnot(all(vapply(required, requireNamespace, logical(1), quietly = TRUE)))
message("Required R packages are available.")
