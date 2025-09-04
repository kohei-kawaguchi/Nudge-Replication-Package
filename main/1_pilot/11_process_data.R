# Clean pilot data -----------------------------------------------

rm(list = ls())
gc()
gc()

# load packages --------------------------------------------------

source("R/load_packages.R")

# set paths ------------------------------------------------------

path_input <- 
  here::here(
    "input", 
    "pilot"
  )
path_output <- 
  here::here(
    "cleaned", 
    "pilot"
  )

# load data -----------------------------------------------------

if (
  !file.exists(
    fs::path_join(c(path_input, "answer.xlsx"))
  )
) {
  utils::unzip(
    fs::path_join(c(path_input, "answer.zip")), 
    exdir = path_input
  )
}

df_raw <- 
  readxl::read_excel(
    fs::path_join(c(path_input, "answer.xlsx")),
    sheet = "answer",
    range = "A1:BR151"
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
colnames(df_raw)[70] <- "display_list"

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
      "display_list"
    ),
    names_to = "q_type",
    values_to = "ans"
  ) %>% 
  tidyr::drop_na()

v_display_order <- c()
display_list <- 
  df_clean %>% 
  dplyr::pull(display_list)
q_type <- 
  df_clean %>% 
  dplyr::pull(q_type)

for(i in 1:nrow(df_clean)) {
  v_display_order[i] <- 
    which(
      unlist(stringr::str_split(display_list[i], ",")) == q_type[i]
    )
}

df_clean['display_order'] <- v_display_order
df_clean <- 
  df_clean %>% 
  dplyr::select(-display_list)

# add treatment and modality flags
df_clean <- 
  df_clean %>% 
  dplyr::mutate(
    treatment = stringr::str_remove(q_type, "q")
  ) %>% 
  dplyr::mutate(
    treatment = ifelse(
      stringr::str_detect(treatment, "a"), 
      stringr::str_remove(treatment, "a"), 
      treatment
    )
  ) %>% 
  dplyr::mutate(
    treatment = ifelse(
      stringr::str_detect(treatment, "b"), 
      as.integer(stringr::str_remove(treatment, "b")) + 35, 
      treatment
    )
  ) %>% 
  dplyr::mutate(
    treatment = (as.integer(treatment) - 1) %% 5
  ) %>% 
  dplyr::mutate(
    q_class = stringr::str_remove(q_type, "q")
  ) %>% 
  dplyr::mutate(
    q_class = ifelse(
      stringr::str_detect(q_class, "a"), 
      stringr::str_remove(q_class, "a"), 
      q_class
    )
  ) %>% 
  dplyr::mutate(
    q_class = ifelse(
      stringr::str_detect(q_class, "b"), 
      as.integer(stringr::str_remove(q_class, "b")) + 35, 
      q_class
    )
  ) %>% 
  dplyr::mutate(
    q_class = (as.integer(q_class) - 1) %/% 5
  ) 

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
  ) %>% # convert 1 to 2, and 2 to 1
  dplyr::mutate(
    ans = -1 * ans + 2
  )

if (!dir.exists(path_output)) {
  dir.create(
    path_output, 
    recursive = TRUE
  )
}

saveRDS(
  df_clean, 
  fs::path_join(c(path_output, "df_clean.rds"))
)

