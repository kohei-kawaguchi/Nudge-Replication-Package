# Plot regression result ------------------------------------------

rm(list = ls())
gc()
gc()

# load packages --------------------------------------------------

source("R/load_packages.R")
devtools::load_all()

# set paths ------------------------------------------------------
path_input <- 
  here::here(
    "cleaned", 
    "online_experiment"
  )
path_output <- 
  here::here(
    "docs/figuretable", 
    "online_experiment"
  )
path_docs <- 
  here::here(
    "docs", 
    "figuretable"
  )

# Functions now loaded via devtools::load_all()

# load data -----------------------------------------------------

df <- 
  readRDS(
    fs::path_join(c(path_input, "df_clean.rds"))
  ) %>% 
  dplyr::filter(q_class != 10) %>% 
  dplyr::mutate(
    q_class = q_class %% 5,  # aggregate by the theme
    treatment = as.factor(treatment),
    q_class = as.factor(q_class)
  )

# run linear regression ------------------------------------------

df_rf_test <- 
  summarize_rf_test(df)

# make plot -----------------------------------------------------

df_coef <- 
  df_rf_test %>% 
  dplyr::select(-p_value) %>% 
  dplyr::mutate(
    q_class = dplyr::case_when(
      q_class == 0 ~ "Charity",
      q_class == 1 ~ "Health",
      q_class == 2 ~ "Organ donation",
      q_class == 3 ~ "Saving",
      q_class == 4 ~ "Environment"
    )
  )

g1 <- 
  df_coef %>% 
  dplyr::filter(treatment == 1) %>% 
  ggplot(
    aes(
      x = factor(treatment), 
      color = factor(q_class), 
      fill = factor(q_class), 
      shape = factor(q_class)
    )
  ) +
  geom_hline(
    yintercept = 0, 
    color = "#d3d3d3", 
    linetype = "dashed"
  ) + 
  geom_point(
    aes(y = coef_diff), 
    position = position_dodge(width = 0.4), 
    size = 2
  ) +
  geom_errorbar(
    aes(
      ymin = coef_diff - se_diff, 
      ymax = coef_diff + se_diff
    ),
    position = position_dodge(width = 0.4), 
    width = 0.3
  ) +
  ggprism::theme_prism() + 
  coord_cartesian(clip = "off") +
  ggprism::scale_colour_prism(palette = "colors") + 
  ggprism::scale_fill_prism(palette = "colors") +
  ggprism::scale_shape_prism(palette = "filled") +
  labs(
    x = "Treatment", 
    y = "Baseline Effect", 
    color = "", 
    fill = "", 
    shape = ""
  ) +
  scale_x_discrete(
    labels = c("Baseline"),
    breaks = c(0)
  ) +
  theme_linedraw() +
  theme(
    text = element_text(size = 12, "Helvetica"),
    axis.title = element_text(
      size = 16, 
      "Helvetica", 
      face = "bold"
    ), 
    legend.position = "bottom",
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_blank(),
    panel.grid.minor.x = element_blank(),
    panel.grid.minor.y = element_blank()
  )

g2 <- 
  df_coef %>% 
  dplyr::filter(treatment != 1) %>% 
  ggplot(
    aes(
      x = factor(treatment), 
      color = factor(q_class), 
      fill = factor(q_class), 
      shape = factor(q_class)
    )
  ) +
  geom_hline(
    yintercept = 0, 
    color = "#d3d3d3", 
    linetype = "dashed"
  ) + 
  geom_point(
    aes(y = coef_diff), 
    position = position_dodge(width = 0.4), 
    size = 2
  ) +
  geom_errorbar(
    aes(
      ymin = coef_diff - se_diff, 
      ymax = coef_diff + se_diff
    ),
    position = position_dodge(width = 0.4), 
    width = 0.3
  ) +
  ggprism::theme_prism() + 
  coord_cartesian(clip = "off") +
  ggprism::scale_colour_prism(palette = "colors") + 
  ggprism::scale_fill_prism(palette = "colors") +
  ggprism::scale_shape_prism(palette = "filled") +
  labs(
    x = "Treatment", 
    y = "Additional Effect Against Baseline", 
    color = "", 
    fill = "", 
    shape = ""
  ) +
  scale_x_discrete(
    labels = c("Ease", "Endowment", "Endorsement"),
    breaks = c(2, 3, 4)
  ) +
  theme_linedraw() +
  theme(
    text = element_text(size = 12, "Helvetica"),
    axis.title = element_text(
      size = 16, 
      "Helvetica", 
      face = "bold"
    ), 
    legend.position = "bottom",
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_blank(),
    panel.grid.minor.x = element_blank(),
    panel.grid.minor.y = element_blank()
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

ggplot2::ggsave(
  fs::path_join(c(path_output, "modality_linear_and_diff.png")), 
  plot = g1 + g2 + 
    patchwork::plot_layout(widths = c(1, 3)) + 
    patchwork::plot_layout(guides = "collect") &
    theme(legend.position = "bottom"),
  width = 8, 
  height = 6
)

ggplot2::ggsave(
  fs::path_join(c(path_docs, "modality_linear_and_diff.png")), 
  plot = g1 + g2 + 
    patchwork::plot_layout(widths = c(1, 3)) + 
    patchwork::plot_layout(guides = "collect") &
    theme(legend.position = "bottom"),
  width = 8, 
  height = 6
)


# make inference ------------------------------------------------

# p-value
df_adjusted_bonferonni_holm <- 
  df_rf_test %>% 
  dplyr::select(q_class, treatment, p_value) %>% 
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
  file = fs::path_join(c(path_output, "df_adjusted_bonferonni_holm_online_exp.rds"))
)
