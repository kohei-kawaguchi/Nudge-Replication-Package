# Initialize Environment ------------------------------------------------------

# Check if renv is already initialized
if (!file.exists("renv.lock")) {
  # First-time setup: Initialize renv if not already done
  if (!require("renv")) {
    utils::install.packages("renv", repos = "https://cloud.r-project.org")
    base::library(renv)
  }
  renv::init()
} else {
  # Distribution case: Just load renv and restore
  if (!require("renv")) {
    utils::install.packages("renv", repos = "https://cloud.r-project.org")
    base::library(renv)
  }
  renv::restore()
}

# Install and Load Required Packages -----------------------------------------

# Initialize pacman if not already done
if (!require("pacman")) {
  utils::install.packages("pacman", repos = "https://cloud.r-project.org")
  base::library(pacman)
}

# Load all required packages using pacman
# These packages will be automatically tracked by renv
pacman::p_load(
  tidyverse,    # Data manipulation and visualization
  here,         # Path management
  stringr,      # String manipulation
  stringi,      # String processing
  assertr,      # Data validation
  ggplot2,      # Plotting
  csv,          # CSV handling
  readxl,       # Excel file reading
  fs,           # File system operations
  magrittr,     # Pipe operator
  knitr,        # Dynamic report generation
  kableExtra,   # Table formatting
  AER,          # Applied econometrics
  lmtest,       # Linear model testing
  sandwich,     # Robust covariance matrix estimators
  ggprism,      # Publication-ready plots
  patchwork,    # Plot composition
  devtools      # Package development tools
)

# Save Environment State ----------------------------------------------------

# Only take a snapshot if this is the original setup (not distribution)
if (!file.exists("renv.lock")) {
  renv::snapshot()
}