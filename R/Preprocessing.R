# Automatically switch to project root if working directory is inside R/
if (basename(getwd()) == "R") {
  setwd("..")
}

# ==========================================
# 1. Load Required Libraries & Setup
# ==========================================
library(dplyr)
library(readr)

# Ensure dedicated Output folder exists
out_dir <- "Output/Omar_preprocessing"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# ==========================================
# 2. Import the Original Dataset
# ==========================================
data <- read_csv("Data/Gaming_Academic_Performance.csv", show_col_types = FALSE)

# Keep an untouched copy of the original dataset
original_data <- data

# ==========================================
# 3. Inspect Dataset Structure
# ==========================================
cat("Dataset dimensions:\n")
print(dim(data))

cat("\nDataset structure:\n")
str(data)

cat("\nFirst six records:\n")
print(head(data))

# ==========================================
# 4. Check Missing Values & Duplicates
# ==========================================
missing_values <- colSums(is.na(data))
cat("\nMissing values per column:\n")
print(missing_values)

duplicate_count <- sum(duplicated(data))
cat("\nNumber of duplicate rows:\n")
print(duplicate_count)

duplicate_ids <- sum(duplicated(data$student_id))
cat("\nNumber of duplicated student IDs:\n")
print(duplicate_ids)

# ==========================================
# 5. Check Data Types & Categorical Values
# ==========================================
cat("\nData types:\n")
print(sapply(data, class))

cat("\nGender categories:\n")
print(unique(data$gender))

cat("\nGaming genre categories:\n")
print(unique(data$gaming_genre))

cat("\nStress level categories:\n")
print(unique(data$stress_level))

# ==========================================
# 6. Domain Validity Checks (Suspicious Values)
# ==========================================
# A. Addiction scores below zero
negative_addiction <- data %>%
  filter(addiction_score < 0)
cat("\nNegative addiction scores:\n")
print(nrow(negative_addiction))

# B. Grades outside valid [0, 100] range
high_grades <- data %>%
  filter(grades > 100)
negative_grades <- data %>%
  filter(grades < 0)
cat("\nGrades above 100:\n")
print(nrow(high_grades))
cat("\nGrades below 0:\n")
print(nrow(negative_grades))

# C. Attendance outside valid [0, 100] range
invalid_attendance <- data %>%
  filter(attendance < 0 | attendance > 100)
cat("\nInvalid attendance (<0 or >100):\n")
print(nrow(invalid_attendance))

# D. Physically impossible daily hours (gaming + study + sleep > 24h)
exceeded_daily_hours <- data %>%
  filter((gaming_hours + study_hours + sleep_hours) > 24)
cat("\nRecords where gaming + study + sleep > 24 hours:\n")
print(nrow(exceeded_daily_hours))

# E. Grades with excessive decimal precision (> 2 decimal places)
unrounded_grades_count <- sum(round(data$grades, 2) != data$grades)
cat("\nRecords with >2 decimal places in grades:\n")
print(unrounded_grades_count)

# ==========================================
# 7. IQR Outlier Detection
# ==========================================
numerical_data <- data %>%
  select(where(is.numeric)) %>%
  select(-student_id)

outlier_summary <- data.frame(
  Variable = character(),
  Lower_Bound = numeric(),
  Upper_Bound = numeric(),
  Outlier_Count = integer()
)

for (column in names(numerical_data)) {
  Q1 <- quantile(numerical_data[[column]], 0.25, na.rm = TRUE)
  Q3 <- quantile(numerical_data[[column]], 0.75, na.rm = TRUE)
  IQR_value <- IQR(numerical_data[[column]], na.rm = TRUE)

  lower_bound <- Q1 - 1.5 * IQR_value
  upper_bound <- Q3 + 1.5 * IQR_value

  outlier_count <- sum(
    numerical_data[[column]] < lower_bound |
      numerical_data[[column]] > upper_bound,
    na.rm = TRUE
  )

  outlier_summary <- rbind(
    outlier_summary,
    data.frame(
      Variable = column,
      Lower_Bound = lower_bound,
      Upper_Bound = upper_bound,
      Outlier_Count = outlier_count
    )
  )
}

cat("\nIQR Outlier Analysis:\n")
print(outlier_summary)

# ==========================================
# 8. Create & Save Data Quality Summary
# ==========================================
quality_summary <- data.frame(
  Check = c(
    "Total records",
    "Total columns",
    "Missing values",
    "Duplicate rows",
    "Duplicate student IDs",
    "Negative addiction scores (< 0)",
    "Grades above 100",
    "Grades below 0",
    "Invalid attendance (< 0 or > 100)",
    "Daily hours > 24 (gaming + study + sleep)",
    "Unrounded grades (> 2 decimals)"
  ),
  Result = c(
    nrow(data),
    ncol(data),
    sum(is.na(data)),
    duplicate_count,
    duplicate_ids,
    nrow(negative_addiction),
    nrow(high_grades),
    nrow(negative_grades),
    nrow(invalid_attendance),
    nrow(exceeded_daily_hours),
    unrounded_grades_count
  )
)

cat("\nData Quality Summary:\n")
print(quality_summary)

# Save identified suspicious records & summaries
write_csv(negative_addiction, "Output/Omar_preprocessing/negative_addiction_records.csv")
write_csv(high_grades, "Output/Omar_preprocessing/grades_above_100_records.csv")
write_csv(exceeded_daily_hours, "Output/Omar_preprocessing/exceeded_daily_hours_records.csv")
write_csv(outlier_summary, "Output/Omar_preprocessing/outlier_analysis.csv")
write_csv(quality_summary, "Output/Omar_preprocessing/data_quality_summary.csv")

cat("\nInitial data quality assessment completed.\n")

# ==========================================
# 9. Investigating Suspicious Values
# ==========================================
cat("\nNegative Addiction Score Records:\n")
print(
  data %>%
    filter(addiction_score < 0) %>%
    select(student_id, age, gaming_hours, study_hours, addiction_score, grades) %>%
    arrange(addiction_score)
)

cat("\nGrades Above 100:\n")
print(
  data %>%
    filter(grades > 100) %>%
    select(student_id, age, study_hours, attendance, addiction_score, grades) %>%
    arrange(desc(grades))
)

cat("\nExceeded Daily Hours (> 24h):\n")
print(
  data %>%
    mutate(total_core_hours = gaming_hours + study_hours + sleep_hours) %>%
    filter(total_core_hours > 24) %>%
    select(student_id, gaming_hours, study_hours, sleep_hours, total_core_hours, grades) %>%
    arrange(desc(total_core_hours))
)

cat("\nNumerical Variable Ranges:\n")
range_summary <- data %>%
  summarise(
    across(
      where(is.numeric),
      list(
        Minimum = ~min(.x, na.rm = TRUE),
        Maximum = ~max(.x, na.rm = TRUE),
        Mean = ~mean(.x, na.rm = TRUE)
      )
    )
  )
print(range_summary)

cat("\nCategorical Value Frequencies:\n")
print(table(data$gender))
print(table(data$gaming_genre))
print(table(data$stress_level))

# ==========================================
# 10. Data Validation and Cleaning Flags
# ==========================================
reviewed_data <- data %>%
  mutate(
    invalid_addiction_score = addiction_score < 0,
    grade_out_of_range = grades > 100 | grades < 0,
    exceeded_24_hours = (gaming_hours + study_hours + sleep_hours) > 24
  )

validation_summary <- data.frame(
  Issue = c(
    "Negative addiction scores",
    "Grades out of range (< 0 or > 100)",
    "Gaming + study + sleep > 24 hours",
    "Total unique invalid records"
  ),
  Count = c(
    sum(reviewed_data$invalid_addiction_score),
    sum(reviewed_data$grade_out_of_range),
    sum(reviewed_data$exceeded_24_hours),
    sum(
      reviewed_data$invalid_addiction_score |
        reviewed_data$grade_out_of_range |
        reviewed_data$exceeded_24_hours
    )
  )
)

cat("\nValidation Summary:\n")
print(validation_summary)

write_csv(reviewed_data, "Output/Omar_preprocessing/Gaming_Academic_Performance_reviewed.csv")
write_csv(validation_summary, "Output/Omar_preprocessing/validation_summary.csv")

cat("\nData validation completed successfully.\n")

# ==========================================
# 11. Clean, Transform, and Export Dataset
# ==========================================
# Save all invalid records separately for auditing (retaining student_id and flags)
invalid_records <- reviewed_data %>%
  filter(invalid_addiction_score | grade_out_of_range | exceeded_24_hours)

write_csv(invalid_records, "Output/Omar_preprocessing/invalid_records.csv")

# Filter valid observations, drop helper flags & student_id, round grades, and encode factors
cleaned_data <- reviewed_data %>%
  filter(!invalid_addiction_score & !grade_out_of_range & !exceeded_24_hours) %>%
  select(-student_id, -invalid_addiction_score, -grade_out_of_range, -exceeded_24_hours) %>%
  mutate(
    grades = round(grades, 2),
    gender = factor(gender),
    gaming_genre = factor(gaming_genre),
    # Level order Low -> Medium -> High keeps plots ordered while keeping standard dummy encoding for lm()
    stress_level = factor(stress_level, levels = c("Low", "Medium", "High"))
  )

# Display cleaning results
cat("\nFinal Cleaning Results:\n")
cat("Original records:", nrow(original_data), "\n")
cat("Removed invalid records:", nrow(invalid_records), "\n")
cat("Remaining clean records:", nrow(cleaned_data), "\n")
cat("Final column count:", ncol(cleaned_data), "\n\n")

cat("Cleaned Dataset Structure:\n")
str(cleaned_data)

cat("\nCleaned Dataset Summary:\n")
print(summary(cleaned_data))

# Save final cleaned dataset as CSV (deliverable) and RDS (preserves factor levels for teammates)
write_csv(cleaned_data, "Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.csv")
saveRDS(cleaned_data, "Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")

cat("\nPreprocessing completed successfully. Clean files saved in Output/Omar_preprocessing/.\n")
