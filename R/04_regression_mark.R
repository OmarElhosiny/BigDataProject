# ==========================================================
# Part 4: Train/Test Split & Multiple Linear Regression
# Owner: Mark | Branch: mark | Doc Sections: g, h, i (Regression)
# ==========================================================

# Automatically switch to project root if working directory is inside R/
if (basename(getwd()) == "R") {
  setwd("..")
}

library(dplyr)
library(readr)
library(ggplot2)

# Create dedicated output folder so files never conflict with teammates
out_dir <- "Output/Mark_Regression"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Load cleaned dataset
df <- readRDS("Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")

# Shared reproducible 80/20 Train-Test split (MUST match Ahmed's seed = 42)
set.seed(42)
n <- nrow(df)
train_idx <- sample(seq_len(n), size = floor(0.8 * n))
train_data <- df[train_idx, ]
test_data  <- df[-train_idx, ]

cat("Training set rows:", nrow(train_data), "| Test set rows:", nrow(test_data), "\n")

# TODO 1: Fit Multiple Linear Regression model
# lm_model <- lm(grades ~ ., data = train_data)
# summary(lm_model)

# TODO 2: Predict on test_data & compute evaluation metrics (R2, Adjusted R2, RMSE, MAE)

# TODO 3: Diagnostic plots (residuals) & Predicted vs Actual plot saved to out_dir
