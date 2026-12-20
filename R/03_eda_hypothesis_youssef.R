# ==========================================================
# Part 3: Bivariate EDA & Hypothesis Testing
# Owner: Youssef | Branch: youssef | Doc Sections: d (Part 2), f
# ==========================================================

# Automatically switch to project root if working directory is inside R/
if (basename(getwd()) == "R") {
  setwd("..")
}

library(dplyr)
library(readr)
library(ggplot2)

# Create dedicated output folder so files never conflict with teammates
out_dir <- "Output/Youssef_Hypothesis"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Load cleaned dataset (RDS preserves factor ordering Low -> Medium -> High)
df <- readRDS("Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")

# TODO 1: Correlation matrix & heatmap for numeric variables

# TODO 2: Scatter plots with trend lines (geom_smooth(method = "lm"))
# gaming_hours vs grades, study_hours vs grades, addiction_score vs grades, sleep_hours vs grades

# TODO 3: Hypothesis Testing (alpha = 0.05) — state H0, H1, test statistic, p-value, decision
# Test 1: cor.test(df$gaming_hours, df$grades, method = "pearson")
# Test 2: ANOVA on grades across gaming_genre or stress_level -> summary(aov(grades ~ stress_level, data = df))
# Test 3: Two-sample t-test (Male vs Female grades) or Chi-square test (chisq.test(table(df$gaming_genre, df$stress_level)))

cat("Youssef's EDA & Hypothesis Testing script setup ready. Save outputs to:", out_dir, "\n")
