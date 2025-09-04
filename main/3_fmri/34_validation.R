#------------------#
# Validation Regression
# ---------------------------#
rm(list=ls())
gc()
gc()
# ---------------------------#
source("R/load_packages.R")
#----------------------------#
# Load functions
path_input <- here::here("cleaned", "fmri")
path_output<- here::here("docs/figuretable", "fmri")
source(here::here("R", "utils.R"))
#----------------------------#

# read data -----------------------------------------------------------
df <- readRDS(fs::path_join(c(path_input, "df_congnition.rds"))) %>% 
  dplyr::left_join(
    readRDS(fs::path_join(c(path_input, "df_answer.rds"))) %>% 
      dplyr::select(
        id, 
        q_type, 
        ans
      ), 
    by = c("id", "q_type")
  ) %>% 
  dplyr::filter(!is.na(ans)) %>% 
  dplyr::mutate(q_class = q_class %% 5)  %>% # aggregate by the theme 
  dplyr::mutate(treatment = as.factor(treatment),
            q_class = as.factor(q_class)) %>% 
  assertr::verify(length(unique(id)) == 30) %>%
  assertr::verify(
    ease >= 0 & 
    endowment >= 0 & 
    endorsement >= 0
  )


# Validation Regression -----------------------------------------------------
df_result <- summarize_validation(df)

df_result <- 
  data.frame(
    Estimate = df_result[2, c(1,3,5)] %>% t(),
    `p-value` = df_result[2, c(2,4,6)] %>% t()
  )
colnames(df_result) <- c("Estimate", "p-value")
rownames(df_result) <- c("Ease", "Endowment", "Endorsement")

saveRDS(
  df_result,
  file = fs::path_join(c(path_output, "df_subsample_validation_fMRI.rds"))
)

# df_result %>% 
#   kableExtra::kbl(
#     format = "latex",
#     booktabs = TRUE,
#     escape = FALSE,
#     digits = 3
#   ) %>%
#   kableExtra::save_kable(
#     file = fs::path_join(c(path_output, "df_subsample_validation_fMRI.tex"))
#   )