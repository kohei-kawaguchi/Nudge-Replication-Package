# Combine the descriptive stats and make Table 1 ----------------------------------------------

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

df_stats_online_exp <- 
  readRDS(
    file = fs::path_join(c(path_input_online_exp, "df_stats_online_exp.rds"))
  )

# reformat
df_stats_online_exp <- df_stats_online_exp %>%
  dplyr::mutate(across(-c(Modality, Variable),
                ~ ifelse(Variable == "Obs.", formatC(., format = "f", digits = 0),
                         formatC(., format = "f", digits = 3))))
df_stats_online_exp[-(1 + 0:4*4), 1] <- ""

# convert to tex
tab1 <- df_stats_online_exp %>%
    kableExtra::kbl(
      format = "latex",
      booktabs = TRUE,
      escape = FALSE,
      col.names = c("Modality", "", "Control", "Baseline", "Ease", "Endowment", "Endorsement"),
      align = c("l", "r", "r", "r", "r", "r", "r"),
      linesep = c('', '', '', '\\addlinespace')
    ) %>%
    kableExtra::add_header_above(c("Online Survey" = 7)) %>%
    kableExtra::kable_styling(latex_options = "hold_position")


# Process fMRI Experiment -----------------------------------------------------

df_stats_fmri <- 
  readRDS(
    file = fs::path_join(c(path_input_fmri, "df_stats_fmri.rds"))
  )

# reformat
df_stats_fmri <- df_stats_fmri %>%
  dplyr::mutate(across(-c(Modality, Variable),
                ~ ifelse(Variable == "Obs.", formatC(., format = "f", digits = 0),
                         formatC(., format = "f", digits = 3))))
df_stats_fmri[-(1 + 0:4*4), 1] <- ""

tab2 <- df_stats_fmri %>%
    kableExtra::kbl(
      format = "latex",
      booktabs = TRUE,
      escape = FALSE,
      col.names = c("Modality", "", "Control", "Baseline", "Ease", "Endowment", "Endorsement"),
      align = c("l", "r", "r", "r", "r", "r", "r"),
      linesep = c('', '', '', '\\addlinespace')
    ) %>%
    kableExtra::add_header_above(c("fMRI Experiment" = 7)) %>%
    kableExtra::kable_styling(latex_options = "hold_position")

# Combine data -----------------------------------------------------

tab <- paste(
  gsub("\\\\bottomrule\\s*\\\\end\\{tabular\\}\\s*\\\\end\\{table\\}", 
      "\\\\midrule", tab1),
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
  con = fs::path_join(c(path_output, "table_descriptive_stats.tex"))
)
