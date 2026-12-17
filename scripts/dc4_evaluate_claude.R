# ============================================================
# Data Challenge 4 — Claude Prediction Evaluation
# Compares Claude's CSV predictions against true labels (.xlsx)
# ============================================================

library(tidyverse)
library(readxl)
library(caret)
library(knitr)

# ── 0. Load data ─────────────────────────────────────────────
# Choose which Claude output to evaluate: "zero_shot" or "few_shot".
# Save Claude's CSV output in the data folder as
#   data/claude_zero_shot_predictions.csv   (Question 3.1)
#   data/claude_few_shot_predictions.csv    (Question 3.2)
setting <- "zero_shot"

claude_preds <- read_csv(paste0("data/claude_", setting, "_predictions.csv"))
true_labels  <- read_xlsx("data/test.xlsx")

dir.create("output", showWarnings = FALSE)

# ── 1. Harmonise & join ───────────────────────────────────────
# Convert Claude's text labels → binary integers to match true labels
# Map: "Inquiry" → 1, "non-Inquiry" → 0
claude_preds <- claude_preds |>
  mutate(pred_label = case_when(
    pred_label == "Inquiry"     ~ 1L,
    pred_label == "non-Inquiry" ~ 0L,
    .default = NA_integer_
  ))

# Warn if any unrecognised labels exist
if (any(is.na(claude_preds$pred_label))) {
  warning("⚠  Some pred_label values could not be mapped — check for typos.")
}

# Join on row_id, keeping only rows present in both files
df <- inner_join(true_labels, claude_preds, by = "row_id")

cat(sprintf("✔  Matched %d rows out of %d predictions and %d true labels.\n",
            nrow(df), nrow(claude_preds), nrow(true_labels)))

# ── 2. Evaluate ───────────────────────────────────────────────
truth <- factor(df$Inquiry,    levels = c(0, 1))
preds <- factor(df$pred_label, levels = c(0, 1))

cm <- confusionMatrix(preds, truth, positive = "1")

metrics <- tibble(
  Model       = paste("Claude", setting),
  Accuracy    = cm$overall["Accuracy"],
  Precision   = cm$byClass["Precision"],
  Recall      = cm$byClass["Recall"],
  F1          = cm$byClass["F1"],
  Specificity = cm$byClass["Specificity"]
) |>
  mutate(across(where(is.numeric), \(x) round(x, 4)))

# ── 3. Print results ──────────────────────────────────────────
cat("\n── Confusion Matrix ──\n")
print(cm$table)

cat("\n── Performance Metrics ──\n")
print(kable(metrics, caption = "Claude classification metrics"))

# ── 4. Save outputs ───────────────────────────────────────────
out_file <- paste0("output/claude_", setting, "_evaluation_metrics.csv")
write_csv(metrics, out_file)
cat(sprintf("\n✔  Metrics saved to %s\n", out_file))