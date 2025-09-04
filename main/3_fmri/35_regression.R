# Test ------------------------------------------------------------

rm(list = ls())
gc()
gc()

# load packages --------------------------------------------------

source("R/load_packages.R")
devtools::load_all()

# set paths ------------------------------------------------------

path_input <- 
  here::here("cleaned", "fmri")
path_output <- 
  here::here("docs/figuretable", "fmri")

# load data -----------------------------------------------------

df <- 
  readRDS(fs::path_join(c(path_input, "df_congnition.rds"))) %>% 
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
  dplyr::mutate(
    q_class = q_class %% 5,  # aggregate by the theme 
    treatment = as.factor(treatment),
    q_class = as.factor(q_class)
  ) %>% 
  verify(length(unique(id)) == 30) %>%
  verify(
    ease >= 0 & 
    endowment >= 0 & 
    endorsement >= 0
  )

# Choice on the Treatment ---------------------------------------

df_rf_test <- 
  summarize_rf_test(df)

df_adjusted_bonferonni_holm <- 
  df_rf_test %>% 
  dplyr::select(
    q_class, 
    treatment, 
    p_value
  ) %>% 
  tidyr::pivot_wider(
    names_from = q_class, 
    values_from = p_value
  ) %>% 
  dplyr::select(-treatment)

# BH pvalue
for (i in 1:nrow(df_adjusted_bonferonni_holm)) {
  pvalue_col <- 1:4
  df_adjusted_bonferonni_holm[i, pvalue_col] <- 
    p.adjust(
      p = df_adjusted_bonferonni_holm[i, pvalue_col],
      method = "holm"
    ) %>% 
    t()
}

df_adjusted_bonferonni_holm <- 
  df_adjusted_bonferonni_holm %>% 
  as.data.frame()

rownames(df_adjusted_bonferonni_holm) <- 
  c(
    "Baseline v.s. Control", 
    "Baseline v.s. Ease", 
    "Baseline v.s. Endowment", 
    "Baseline v.s. Endorsement"
  )

colnames(df_adjusted_bonferonni_holm) <- 
  c(
    "Charity", 
    "Health", 
    "Organ Donation", 
    "Saving", 
    "Environment"
  )

saveRDS(
  df_adjusted_bonferonni_holm,
  file = fs::path_join(c(path_output, "df_adjusted_bonferonni_holm_fMRI.rds"))
)

# df_adjusted_bonferonni_holm %>% 
#   kableExtra::kbl(
#     format = "latex",
#     booktabs = TRUE,
#     escape = FALSE,
#     digits = 3
#   ) %>%
#   kableExtra::save_kable(
#     file = fs::path_join(c(path_output, "df_adjusted_bonferonni_holm_linear_fMRI.tex"))
#   )

# 2SLS: Choice on the Emotion with instrument of Treatment ---------

df_result <- 
  summarize_step2(df)

df_result <- df_result %>%
  dplyr::slice(2:dplyr::n())

colnames(df_result) <- c("", "Estimate", "p-value", "F-stat")

saveRDS(
  df_result,
  file = fs::path_join(c(path_output, "df_2SLS_fMRI.rds"))
)

# df_result %>%
#   kableExtra::kbl(
#     format = "latex",
#     booktabs = TRUE,
#     escape = FALSE,
#     digits = 3
#   ) %>%
#   kableExtra::save_kable(
#     file = fs::path_join(c(path_output, "df_2SLS_fMRI.tex"))
#   )