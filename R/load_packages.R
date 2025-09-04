# Load Required Packages ---------------------------------------------------

# Load only packages that are used without explicit namespace prefixes
# Most functions in this codebase use explicit namespacing (e.g., dplyr::mutate)

library(ggplot2)    # Used without prefix for ggplot(), aes(), geoms, themes, etc.
library(assertr)    # Used without prefix for verify() function
library(magrittr)