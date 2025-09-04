# Combine the fMRI Experiment results ----------------------------------------------

rm(list = ls())
gc()
gc()

# load packages --------------------------------------------------

source("R/load_packages.R")

# set paths ------------------------------------------------------

path_input <- 
  here::here(
    "docs/figuretable", 
    "fmri"
  )

path_output <- 
  here::here(
    "docs", 
    "figuretable"
  )

# Process Online Survey -----------------------------------------------------

df_subsample_validation_fMRI <- 
  readRDS(
    file = fs::path_join(c(path_input, "df_subsample_validation_fMRI.rds"))
  )

df_subsample_validation_fMRI <- df_subsample_validation_fMRI %>% 
  dplyr::mutate(
    `F-stat` = rep("", 3)
  )

# convert to tex
tab1 <- df_subsample_validation_fMRI %>%
    kableExtra::kbl(
      format = "latex",
      booktabs = TRUE,
      escape = FALSE,
      digits = 3,
      align = c( "r", "r", "r"),
      col.names = c("Estimate", "p-value", "")
    ) %>%
    kableExtra::add_header_above(c("Cognition on the Treatment" = 4)) %>%
    kableExtra::kable_styling(latex_options = "hold_position")


# Process fMRI Experiment -----------------------------------------------------

df_2SLS_fMRI <- 
  readRDS(
    file = fs::path_join(c(path_input, "df_2SLS_fMRI.rds"))
  )

# convert to tex
tab2 <- df_2SLS_fMRI %>%
    kableExtra::kbl(
      format = "latex",
      booktabs = TRUE,
      escape = FALSE,
      digits = 3,
      align = c( "r", "r", "r")
    ) %>%
    kableExtra::add_header_above(c("Choice on the Cognition" = 4)) %>%
    kableExtra::kable_styling(latex_options = "hold_position")

# Combine data -----------------------------------------------------

tab <- paste(
  gsub("\\\\bottomrule\\s*\\\\end\\{tabular\\}\\s*\\\\end\\{table\\}", 
      "\\\\bottomrule", tab1),
   gsub("\\\\begin\\{table\\}\\[.*?\\]\\s*\\\\centering\\s*\\\\begin\\{tabular\\}\\[.*?\\]\\{.*?\\}\\s*\\\\toprule", 
      "", tab2),
  sep = "\n"
)

tab <- gsub("\\\\begin\\{table\\}\\[.*?\\]\\s*\\\\centering",  "", tab)
tab <- gsub("\\\\end\\{table\\}",  "", tab)

cat(tab)

# save data -----------------------------------------------------

if (
  !dir.exists(path_output)
) {
  dir.create(
    path_output,
    recursive = TRUE
  )
}

writeLines(
  tab,
  con = fs::path_join(c(path_output, "table_fMRI.tex"))
)
