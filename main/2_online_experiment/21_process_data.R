# Clean data ------------------------------------------------------

rm(list = ls())
gc()
gc()

# load packages --------------------------------------------------

source("R/load_packages.R")

# set paths ------------------------------------------------------

path_input <- 
  here::here(
    "input", 
    "online_experiment"
  )
path_output <- 
  here::here(
    "cleaned", 
    "online_experiment"
  )

# load data -----------------------------------------------------

if (
  !file.exists(fs::path_join(c(path_input, "answer.xlsx")))
) {
  unzip(
    fs::path_join(c(path_input, "answer.zip")), 
    exdir = path_input
  )
}

df_raw <- 
  readxl::read_excel(
    fs::path_join(c(path_input, "answer.xlsx")),
    sheet = "answer",
    range = "A1:BP1501"
  )

# clean data -----------------------------------------------------

colnames(df_raw)[1:9] <- 
  c(
    "id", 
    "pref", 
    "region", 
    "gender", 
    "age", 
    "age_category", 
    "gender_age", 
    "marriage", 
    "job"
  )

colnames(df_raw)[65:68] <- 
  c(
    "display_list", 
    "start_date", 
    "answer_date", 
    "duration"
  )

df_raw <- 
  df_raw %>% 
  dplyr::select(
    -c(
      "start_date", 
      "answer_date"
    )
  )

df_clean <- 
  df_raw %>% 
  tidyr::pivot_longer(
    cols = -c(
      "id", 
      "pref", 
      "region", 
      "gender", 
      "age", 
      "age_category", 
      "gender_age", 
      "marriage", 
      "job",
      "f1", 
      "f2t", 
      "f3", 
      "f4", 
      "f5", 
      "display_list", 
      "duration"
    ),
    names_to = "q_type",
    values_to = "ans"
  ) %>% 
  tidyr::drop_na()

# add treatment and modality flags
df_clean <- 
  df_clean %>% 
  dplyr::mutate(
    treatment = stringr::str_remove(q_type, "q")
  ) %>% 
  dplyr::mutate(
    treatment = (as.integer(treatment) - 1) %% 5
  ) %>% 
  dplyr::mutate(
    q_class = stringr::str_remove(q_type, "q")
  ) %>% 
  dplyr::mutate(
    q_class = (as.integer(q_class) - 1) %/% 5
  )

# man is one. marriage is one.
df_clean <- 
  df_clean %>% 
  dplyr::mutate(
    gender = gender - 1,
    marriage = marriage - 1
  )

df_clean <- 
  df_clean %>% 
  dplyr::mutate(
    ans = ifelse(
      q_class == 1 | q_class == 6, 
      -1 * ans + 3, 
      ans
    )
  ) %>% 
  dplyr::mutate(
    ans = -1 * ans + 2
  )

# save data -----------------------------------------------------

if (
  !dir.exists(path_output)
) {
  dir.create(
    path_output, 
    recursive = TRUE
  )
}

saveRDS(
  df_clean, 
  fs::path_join(c(path_output, "df_clean.rds"))
)
