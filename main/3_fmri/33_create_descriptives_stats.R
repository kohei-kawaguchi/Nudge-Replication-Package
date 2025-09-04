# Descriptive Stats -----------------------------------------------

rm(list = ls())
gc()
gc()

# load packages --------------------------------------------------

source("R/load_packages.R")

# set paths ------------------------------------------------------

path_input <- 
  here::here("input", "fmri")
path_cleaned <- 
  here::here("cleaned", "fmri")
path_output <- 
  here::here("docs/figuretable", "fmri")

# load data -----------------------------------------------------
df_clean <- 
  readRDS(fs::path_join(c(path_cleaned, "df_answer.rds"))) %>% 
  dplyr::mutate(
    date = substr(id, 7, 10),
    name = substr(id, 13, 14)
  )

df_char <- 
  readxl::read_excel(fs::path_join(c(path_input, "characteristics.xlsx")))

colnames(df_char) <- 
  c(
    "date", 
    "time", 
    "id", 
    "age", 
    "gender", 
    "memo"
  )

df_char <- 
  df_char %>% 
  dplyr::select(
    date, 
    id, 
    age, 
    gender
  ) %>% 
  dplyr::mutate(
    gender = ifelse(gender == "f", 1, 0),
    date = format(
      as.Date(
        sub("(.+)/(.+).", "\\1/\\2", date), 
        format = "%m/%d"
      ), 
      "%m%d"
    ),
    name = stringr::str_sub(id, -2)
  ) %>% 
  dplyr::select(-id)


df_clean <- 
  df_clean %>% 
  dplyr::left_join(
    df_char, 
    by = c("date", "name")
  )

df_stats <- 
  df_clean %>%
  dplyr::filter(q_class != 10) %>% 
  dplyr::mutate(
    q_class = q_class %% 5
  ) %>% 
  dplyr::mutate(
    treatment = dplyr::case_when(
      treatment == 0 ~ "Control",
      treatment == 1 ~ "Baseline",
      treatment == 2 ~ "Ease",
      treatment == 3 ~ "Endowment",
      treatment == 4 ~ "Endorsement"
    ),
    q_class = dplyr::case_when(
      q_class == 0 ~ "Charity",
      q_class == 1 ~ "Health",
      q_class == 2 ~ "Organ Donation",
      q_class == 3 ~ "Saving",
      q_class == 4 ~ "Environment"
    )
  ) %>% 
  dplyr::group_by(
    q_class, 
    treatment
  ) %>% 
  dplyr::summarize(
    sample = dplyr::n(),
    yes_ratio = mean(ans),
    gender_ratio = mean(gender),
    age_mean = mean(age)
  ) %>% 
  dplyr::ungroup() %>% 
  tidyr::pivot_longer(
    cols = -c("q_class", "treatment")
  ) %>% 
  tidyr::pivot_wider(
    id_cols = c("q_class", "name"), 
    values_from = value,
    names_from = treatment
  ) %>% 
  dplyr::rename(
    "Modality" = "q_class", 
    "Variable" = "name"
  ) %>% 
  dplyr::mutate(
    Variable = dplyr::case_when(
      Variable == "sample" ~ "Obs.",
      Variable == "yes_ratio" ~ "Yes",
      Variable == "gender_ratio" ~ "Female",
      Variable == "age_mean" ~ "Age"
    )
  ) %>% 
  dplyr::select(
    Modality, 
    Variable, 
    Control, 
    Baseline, 
    Ease, 
    Endowment, 
    Endorsement
  )

# save data -----------------------------------------------------

if (!dir.exists(path_output)) {
  dir.create(
    path_output, 
    recursive = TRUE
  )
}

saveRDS(
  df_stats,
  file = fs::path_join(c(path_output, "df_stats_fmri.rds"))
)
