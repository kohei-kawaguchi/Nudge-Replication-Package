# Subsample Validation ---------------------------------------------------------------------

#' Summarize the results of subsample validation
#' 
#' @param df A data frame containing treatment and response data
#' @return A data frame with estimated coefficients and p-values
#' @export
#' @importFrom dplyr bind_rows tibble
#' @importFrom stats lm df.residual pt
#' @importFrom lmtest coeftest
#' @importFrom sandwich vcovHC
summarize_validation <- 
  function(df) {
  #' This function summarizes the results of subsample validation.
  #' Regress congnition responses (ease, endowment, endorsement) on the constant and the treatment dummy corresponding to the congnition.
  #'
  #' @param df: A data frame
  #'
  #' @return A data frame with estimated coefficients and p-values
  
  emotion_names <- c("ease", "endowment", "endorsement")
  df_return <- data.frame()
  for(i in seq_along(emotion_names)) {
      emotion_name <- emotion_names[i]
      df_subsample <- df %>% 
        dplyr::filter(treatment %in% c(1, i+1))

      print(nrow(df_subsample))

      # Estimate the model
      formula <- stats::as.formula(paste0(tolower(emotion_name), "~ 1 + treatment"))
      model <- stats::lm(formula, data = df_subsample)
      model_summary <- lmtest::coeftest(model, vcov = sandwich::vcovHC(model, type = "HC1"))

      df_return_i <- model_summary[, c("Estimate", "Pr(>|t|)")]
      df_return_i <- df_return_i %>% 
        as.data.frame() %>% 
        dplyr::rename(
          "Estimate" = "Estimate",
          "p-value" = "Pr(>|t|)"
      )
      df_return_i[, "p-value"] <- (df_return_i[, "Estimate"] > 0) * (df_return_i[, "p-value"]/2) + (df_return_i[, "Estimate"] <= 0) * (1 - df_return_i[, "p-value"]/2)
      
      if(i == 1) {
          df_return <- df_return_i
      } else {
          df_return <- cbind(df_return, df_return_i)
      }
  }

  return(df_return)
}

# Instrumental Variables Analysis -----------------------------------

#' Perform 2SLS regression analysis
#' 
#' @param df A data frame containing treatment, response, and instrument data
#' @return A tibble with estimated coefficients and p-values
#' @export
#' @importFrom dplyr tibble
#' @importFrom AER ivreg
#' @importFrom lmtest coeftest
#' @importFrom sandwich vcovHC
#' @importFrom lmtest waldtest
summarize_step2 <- 
  function(df) {
    #' This function summarizes the results of 2SLS regression.
    #' Regress binary answer on congnition responses (ease, endowment, endorsement) using treatments dummy (control, baseline, ease, endowment, endorsement) as instruments.
    #'
    #' @param df: A data frame
    #'
    #' @return A data frame with estimated coefficients and p-values

    # Perform 2SLS regression
    model <- 
      AER::ivreg(
        formula = ans ~ ease + endowment + endorsement | 
                     -1 + treatment:q_class,
        data = df
      )
    
    # Calculate robust standard errors
    vcov_matrix <- 
      sandwich::vcovHC(
        model, 
        type = "HC1"
      )
    
    model_summary <- 
      lmtest::coeftest(
        model, 
        vcov = vcov_matrix
      )
    
    # Calculate one-sided p-values
    p_values <- 
      (model_summary[, "Estimate"] > 0) * model_summary[, "Pr(>|t|)"] / 2 +
      (model_summary[, "Estimate"] <= 0) * (1 - model_summary[, "Pr(>|t|)"] / 2)
    
    f_stat <- c(0)
    for(
      emotion_name in c("ease", "endowment", "endorsement")
    ) {
        # first-stage:
        model <- lm(formula = paste0(emotion_name, " ~ -1 + treatment:q_class"), data = df)
        # null first-stage (i.e. exclude IVs):
        model_null <- lm(formula = paste0(emotion_name, " ~ -1"), data = df)
        # Test
        f_stat <- c(f_stat, lmtest::waldtest(model, model_null, vcov = sandwich::vcovHC(model, type="HC0"))$F[2])
    }

    # Return results
    dplyr::tibble(
      term = c(
        "(Intercept)", 
        "Ease", 
        "Endowment", 
        "Endorsement"
      ),
      estimate = model_summary[, "Estimate"],
      p_value = p_values,
      f_stat = f_stat
    )
  }

# Reduced Form ---------------------------------------------------------------------

#' Perform reduced form regression analysis
#' 
#' @param df A data frame containing treatment and response data
#' @return A data frame with estimated coefficients and p-values
#' @export
#' @importFrom dplyr bind_rows tibble
#' @importFrom stats lm df.residual pt
#' @importFrom lmtest coeftest
#' @importFrom sandwich vcovHC
summarize_rf_test <- 
  function(df) {
    #' Regress binary answer on treatments dummy (control, baseline, ease, endowment, endorsement)
    #' 
    #' @param df: A data frame
    #'
    #' @return A data frame with estimated coefficients and p-values

    # reduced form regression
    model <- 
      stats::lm(
        formula = ans ~ treatment:q_class - 1, 
        data = df
      )
    
    # variance-covariance matrix after adjusting for heteroscedasticity
    vcov_matrix <- 
      sandwich::vcovHC(
        model, 
        type = "HC1"
      )
    
    model_summary <- 
      lmtest::coeftest(
        model, 
        vcov = vcov_matrix
      )

    # summarize the results of testing the difference between treatment coefficients
    df_result <- 
      data.frame()
    
    for (i in 0:4) {
      q_type_i <- 
        paste0("q_class", i)
      
      for (j in 1:4) {
        # Get treatment strings
        string_baseline <- 
          ifelse(
            j == 1,
            paste(
              "treatment0", 
              q_type_i, 
              sep = ":"
            ),
            paste(
              "treatment1", 
              q_type_i, 
              sep = ":"
            )
          )
        
        string_treatment <- 
          paste(
            paste0("treatment", j), 
            q_type_i, 
            sep = ":"
          )
        
        # Calculate differences
        coef_diff <- 
          model_summary[string_treatment, "Estimate"] -
          model_summary[string_baseline, "Estimate"]
        
        se_diff <- 
          sqrt(
            vcov_matrix[string_treatment, string_treatment] +
            vcov_matrix[string_baseline, string_baseline] -
            2 * vcov_matrix[string_treatment, string_baseline]
          )
        
        # Calculate test statistics
        t_val <- 
          coef_diff / se_diff
        
        df_resid <- 
          stats::df.residual(model)
        
        # Store results
        df_result <- 
          df_result %>%
          dplyr::bind_rows(
            dplyr::tibble(
              q_class = i,
              treatment = j,
              coef_diff = coef_diff,
              se_diff = se_diff,
              p_value = stats::pt(
                t_val, 
                df = df_resid, 
                lower.tail = FALSE
              )
            )
          )
      }
    }
    
    return(df_result)
  }