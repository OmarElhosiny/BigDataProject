# ==========================================================
# Part 2: Exploratory Data Analysis (Univariate & Categorical)
# Owner: Reem | Branch: reem | Doc Section: d (Part 1)
# ==========================================================

# Automatically switch to project root if working directory is inside R/
if (basename(getwd()) == "R") {
  setwd("..")
}

library(dplyr)
library(readr)
library(ggplot2)

# Create dedicated output folder so files never conflict with teammates
out_dir <- "Output/Reem_EDA"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# Load cleaned dataset (RDS preserves factor ordering Low -> Medium -> High)
df <- readRDS("Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")

# TODO 1: Summary statistics table (mean, median, sd, min, max) for numeric columns
# Save to file.path(out_dir, "summary_statistics.csv")

# TODO 2: Histograms / density plots
# Variables: grades, gaming_hours, study_hours, sleep_hours, addiction_score

# TODO 3: Bar charts for categorical variables
# Variables: gender, gaming_genre, stress_level

# TODO 4: Boxplots comparing grades across categories
# grades by gaming_genre, grades by gender, grades by stress_level

cat("Reem's EDA script setup ready. Save plots to:", out_dir, "\n")
