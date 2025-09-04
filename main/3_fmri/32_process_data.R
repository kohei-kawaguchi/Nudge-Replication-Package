# Process the data -----------------------------------------------

rm(list = ls())
gc()
gc()

# load packages --------------------------------------------------

source("R/load_packages.R")

# set paths ------------------------------------------------------
path_input <- 
  here::here("cleaned", "fmri")
path_output <- 
  here::here("cleaned", "fmri")

# settings -----------------------------------------------------

delete_id <- c(
  "VB2024030101FK", # Did not understand the instructions
  "VB2024021301SA" # Slept in the middle of the experiment
)

# Process time course data -----------------------------------------------------
df_time_course <- 
  readr::read_csv(fs::path_join(c(path_input, "df_time_course.csv")))

# Omit unnecessary ids
df_time_course <- df_time_course %>% 
  dplyr::filter(!(id %in% delete_id))

# Omit the q_type == 29 of VA2024032803NS
df_time_course <- 
  df_time_course %>% 
  dplyr::filter(!(id == "VA2024032803NS" & run == 2))  


# compute standard deviation
df_std <- 
  df_time_course %>% 
  dplyr::filter(treatment == 0) %>% 
  dplyr::group_by(id) %>% 
  dplyr::summarize(
    ease_std = sd(ease, na.rm = TRUE),
    endowment_std = sd(endowment, na.rm = TRUE),
    endorsement_std = sd(endorsement, na.rm = TRUE)
  ) %>% 
  dplyr::ungroup() %>% 
  dplyr::select(
    id, 
    ease_std, 
    endowment_std, 
    endorsement_std
  )

# demean
df_congnition <- 
  df_time_course %>% 
  dplyr::group_by(
    id, 
    q_type, 
    q_class, 
    treatment
  ) %>% 
  dplyr::arrange(time) %>% 
  dplyr::summarize(
    ease = max(ease) - dplyr::first(ease),
    endowment = max(endowment) - dplyr::first(endowment),
    endorsement = max(endorsement) - dplyr::first(endorsement)
  ) %>% 
  dplyr::ungroup()

# de std
df_congnition <- 
  df_congnition %>% 
  dplyr::left_join(
    df_std, 
    by = "id"
  ) %>% 
  dplyr::mutate(
    ease = ease / ease_std,
    endowment = endowment / endowment_std,
    endorsement = endorsement / endorsement_std
  ) %>% 
  dplyr::select(-c(
    ease_std, 
    endowment_std, 
    endorsement_std
  ))

saveRDS(
  df_congnition,
  fs::path_join(c(path_output, "df_congnition.rds"))
)

# Process answer data -----------------------------------------------------

df_answer <- 
  readr::read_csv(fs::path_join(c(path_input, "df_answer.csv")))

# Omit unnecessary ids
df_answer <- df_answer %>% 
  dplyr::filter(!(id %in% delete_id))

# Omit the 2nd run of VA2024032803NS
df_answer <- 
  df_answer %>% 
  dplyr::filter(!(id == "VA2024032803NS" & run == 2))

df_answer <- 
  df_answer %>% 
  dplyr::mutate(
    ans = ifelse(
      (ans %in% c(1, 2)) & (q_class == 1 | q_class == 6), 
      abs(-1 * ans + 3), 
      ans
    )
  ) %>% 
  dplyr::mutate(
    ans = dplyr::case_when(
      (is.na(ans) | ans == 0) & (treatment == 0) ~ NA,
      (is.na(ans) | ans == 0) & (treatment != 0) ~ 1,
      TRUE ~ ans
    )
  ) %>% 
  dplyr::mutate(
    ans = -1 * ans + 2  # nudged option is 1, non-nudged option is 0
  ) %>% 
  tidyr::drop_na(ans)

saveRDS(
  df_answer,  
  fs::path_join(c(path_output, "df_answer.rds"))
)
