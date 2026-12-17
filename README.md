## Data Challenge 4 – Transformers and LLMs

Binary intent classification of Dutch texts: **Inquiry (1)** vs **non-Inquiry (0)**.
Students compare three fine-tuned transformer models (GRO_NLP, RoBERTa, DeBERTaV3),
a majority-voting system and Claude (zero-shot and few-shot prompting).

Open the project in RStudio (on Binder: see `INSTRUCTIONS_BINDER.md` in the main repo).
All paths in the scripts are relative to the project folder, so do not move the files.

### Folder structure

```
data/
  train.xlsx               training split (9,799 texts)
  validation.xlsx          validation split (2,800 texts)
  test.xlsx                test split (1,400 texts) – used for all evaluations
  training_no_labels.csv   the 1,400 test texts without labels (row_id + text), to upload to Claude
  few_shot_examples.csv    3 Inquiry and 3 non-Inquiry examples (from train.xlsx) for the few-shot prompt
prompts/
  zero_shot_prompt.txt     prompt template for Question 3.1
  few_shot_prompt.txt      prompt template for Question 3.2 (examples already filled in)
scripts/
  dc4_tasks_1_2.R          Questions 1 and 2: predicted labels, majority vote, metrics, confusion matrices
  dc4_evaluate_claude.R    Question 3: evaluates Claude's predictions against test.xlsx
output/                    created automatically when the scripts are run
```

The three `.xlsx` files contain the columns `row_id`, `Synthetic Data`, `Inquiry`,
`GRO_NLP_prob_Inquiry`, `roberta_prob_Inquiry` and `debertaV3_prob_Inquiry`.

### Workflow

1. **Questions 1 & 2** – run `scripts/dc4_tasks_1_2.R`.
   Writes the four prediction files and `evaluation_metrics.csv` to `output/`.
2. **Question 3.1 (zero-shot)** – upload `data/training_no_labels.csv` to Claude, paste
   `prompts/zero_shot_prompt.txt`, save Claude's CSV answer as
   `data/claude_zero_shot_predictions.csv`, set `setting <- "zero_shot"` in
   `scripts/dc4_evaluate_claude.R` and run it.
3. **Question 3.2 (few-shot)** – same, with `prompts/few_shot_prompt.txt`, saving the answer as
   `data/claude_few_shot_predictions.csv` and setting `setting <- "few_shot"`.

### Packages

`tidyverse`, `readxl`, `caret`, `knitr` (installed by `install.R` on Binder).
