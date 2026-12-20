# ==========================================================
# Part 5: Classification (Decision Tree) & K-Means Clustering
# Owner: Ahmed | Branch: ahmed | Doc Sections: h, i (Tree/K-Means), j
# ==========================================================

# Automatically switch to project root if working directory is inside R/
if (basename(getwd()) == "R") {
  setwd("..")
}

library(dplyr)
library(readr)
library(ggplot2)
# Uncomment after installing:
# library(rpart)
# library(rpart.plot)

# Create dedicated output folder so files never conflict with teammates
out_dir <- "Output/Ahmed_Classification"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Load cleaned dataset
df <- readRDS("Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")

# Create categorical grade_level target for Decision Tree classification
df_class <- df %>%
  mutate(
    grade_level = cut(
      grades,
      breaks = c(-Inf, 60, 80, Inf),
      labels = c("Low", "Medium", "High"),
      right = FALSE
    )
  ) %>%
  select(-grades)

# Shared reproducible 80/20 Train-Test split (MUST match Mark's seed = 42)
set.seed(42)
n <- nrow(df_class)
train_idx <- sample(seq_len(n), size = floor(0.8 * n))
train_data <- df_class[train_idx, ]
test_data  <- df_class[-train_idx, ]

cat("Training set rows:", nrow(train_data), "| Test set rows:", nrow(test_data), "\n")

# TODO 1: Train Decision Tree (rpart) & plot tree
# tree_model <- rpart(grade_level ~ ., data = train_data, method = "class")

# TODO 2: Evaluate on test_data (Confusion Matrix, Accuracy, Precision, Recall)

# TODO 3 (Optional Bonus): K-Means clustering on scaled numeric habit features + Elbow plot
