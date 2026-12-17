# ============================================================
# Data Challenge 4 — Questions 1 & 2
# Binary Intent Classification: Inquiry (1) vs. non-Inquiry (0)
# ============================================================

library(tidyverse)
library(caret)        # confusionMatrix()
library(knitr)        # kable() for tidy tables
library(readxl)       # read_xlsx()

# ── 0. Load data ─────────────────────────────────────────────
df <- read_xlsx("data/test.xlsx")   # test set with the three model probabilities

dir.create("output", showWarnings = FALSE)

# ============================================================
# QUESTION 1: Model Predictions & Majority Voting
# ============================================================

# Convert probability → label using threshold 0.5
# ŷ(x) = 1 if p(x) > 0.5, else 0

predictions <- df |>
  mutate(
    pred_GRO_NLP   = if_else(GRO_NLP_prob_Inquiry   > 0.5, 1L, 0L),
    pred_RoBERTa   = if_else(roberta_prob_Inquiry    > 0.5, 1L, 0L),
    pred_DeBERTaV3 = if_else(debertaV3_prob_Inquiry  > 0.5, 1L, 0L)
  ) |>
  # Majority vote: predict 1 if at least 2 out of 3 models predict 1
  mutate(
    vote_sum    = pred_GRO_NLP + pred_RoBERTa + pred_DeBERTaV3,
    pred_MajVot = if_else(vote_sum >= 2, 1L, 0L)
  )

# Preview
predictions |>
  select(row_id, starts_with("pred_"), vote_sum) |>
  head(10) |>
  kable(caption = "Q1: Predicted labels (first 10 rows)")

# Export predicted labels per model
walk(
  list(
    list(name = "GRO_NLP",        col = "pred_GRO_NLP"),
    list(name = "RoBERTa",        col = "pred_RoBERTa"),
    list(name = "DeBERTaV3",      col = "pred_DeBERTaV3"),
    list(name = "MajorityVoting", col = "pred_MajVot")
  ),
  \(m) {
    predictions |>
      select(row_id, pred_label = all_of(m$col)) |>
      write_csv(paste0("output/predictions_", m$name, ".csv"))
  }
)

cat("✔  Prediction files written.\n")

# ============================================================
# QUESTION 2: Evaluate Model Performance
# ============================================================

# Helper: compute metrics + confusion matrix for one model
evaluate_model <- function(data, pred_col, truth_col = "Inquiry", model_name) {
  
  truth <- factor(data[[truth_col]], levels = c(0, 1))
  preds <- factor(data[[pred_col]],  levels = c(0, 1))
  
  cm  <- confusionMatrix(preds, truth, positive = "1")
  
  # Extract scalar metrics
  metrics <- tibble(
    Model       = model_name,
    Accuracy    = cm$overall["Accuracy"],
    Precision   = cm$byClass["Precision"],
    Recall      = cm$byClass["Recall"],          # = Sensitivity
    F1          = cm$byClass["F1"],
    Specificity = cm$byClass["Specificity"]
  )
  
  list(metrics = metrics, cm = cm)
}

# Run evaluation for all four systems
models <- list(
  list(col = "pred_GRO_NLP",   name = "GRO NLP"),
  list(col = "pred_RoBERTa",   name = "RoBERTa"),
  list(col = "pred_DeBERTaV3", name = "DeBERTaV3"),
  list(col = "pred_MajVot",    name = "Majority Voting")
)

results <- map(models, \(m) evaluate_model(predictions, m$col, model_name = m$name))

# ── 2a. Summary metrics table ─────────────────────────────────
metrics_table <- map(results, "metrics") |>
  list_rbind() |>
  mutate(across(where(is.numeric), \(x) round(x, 4)))

cat("\n── Q2: Performance Metrics ──\n")
print(kable(metrics_table, caption = "Classification metrics across all four systems"))

# ── 2b. Confusion matrices ────────────────────────────────────
cat("\n── Q2: Confusion Matrices ──\n")
walk2(results, models, \(res, m) {
  cat(sprintf("\n▸ %s\n", m$name))
  print(res$cm$table)
})

# ── 2c. Save metrics to CSV ───────────────────────────────────
write_csv(metrics_table, "output/evaluation_metrics.csv")
cat("\n✔  Metrics saved to output/evaluation_metrics.csv\n")