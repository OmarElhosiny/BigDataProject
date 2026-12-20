# ==========================================================
# Master Pipeline Runner (Final Integration)
# Course: Big Data Analytics (CSE 484 / CSE 486)
# ==========================================================

if (basename(getwd()) == "R") {
  setwd("..")
}

cat("=== Step 1: Data Cleaning & Preprocessing (Omar) ===\n")
source("R/Preprocessing.R")

cat("\n=== Step 2: Univariate & Categorical EDA (Reem) ===\n")
source("R/02_eda_univariate_reem.R")

cat("\n=== Step 3: Bivariate EDA & Hypothesis Testing (Youssef) ===\n")
source("R/03_eda_hypothesis_youssef.R")

cat("\n=== Step 4: Multiple Linear Regression (Mark) ===\n")
source("R/04_regression_mark.R")

cat("\n=== Step 5: Decision Tree Classification & K-Means (Ahmed) ===\n")
source("R/DecisionTree_ID3.R")
source("R/KMeans_Clustering.R")

cat("\n=== Full Big Data Analytics Pipeline Completed ===\n")
