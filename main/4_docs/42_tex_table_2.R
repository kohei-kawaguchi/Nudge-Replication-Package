# Combine the BH test results ----------------------------------------------

rm(list = ls())
gc()
gc()

# load packages --------------------------------------------------

source("R/load_packages.R")

# set paths ------------------------------------------------------

path_input_online_exp <- 
  here::here(
    "docs/figuretable", 
    "online_experiment"
  )
path_input_fmri <- 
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

df_adjusted_bonferonni_holm_online_exp <- 
  readRDS(
    file = fs::path_join(c(path_input_online_exp, "df_adjusted_bonferonni_holm_online_exp.rds"))
  )

# convert to tex
tab1 <- df_adjusted_bonferonni_holm_online_exp %>%
    kableExtra::kbl(
      format = "latex",
      booktabs = TRUE,
      escape = FALSE,
      digits = 3,
      align = c("l", "r", "r", "r", "r", "r"),
      linesep = c('', '', '', '\\addlinespace')
    ) %>%
    kableExtra::add_header_above(c("Online Survey" = 6)) %>%
    kableExtra::kable_styling(latex_options = "hold_position")


# Process fMRI Experiment -----------------------------------------------------

df_adjusted_bonferonni_holm_fMRI <- 
  readRDS(
    file = fs::path_join(c(path_input_fmri, "df_adjusted_bonferonni_holm_fMRI.rds"))
  )

# convert to tex
tab2 <- df_adjusted_bonferonni_holm_fMRI %>%
    kableExtra::kbl(
      format = "latex",
      booktabs = TRUE,
      escape = FALSE,
      digits = 3,
      align = c("l", "r", "r", "r", "r", "r"),
      linesep = c('', '', '', '\\addlinespace')
    ) %>%
    kableExtra::add_header_above(c("fMRI Experiment" = 6)) %>%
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
  con = fs::path_join(c(path_output, "table_adjusted_bonferonni_holm.tex"))
)
