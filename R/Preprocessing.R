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

# Helper to render a plot both to a high-res PNG (for report/slides) and RStudio Plots pane
save_and_show_plot <- function(filename, width = 1600, height = 900, res = 150, plot_fn) {
  png(file.path(out_dir, filename), width = width, height = height, res = res)
  plot_fn()
  dev.off()
  if (interactive()) {
    plot_fn()
  }
  cat("Saved preprocessing plot:", file.path(out_dir, filename), "\n")
}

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

cat("\nColumn names:\n")
print(names(data))

cat("\nDataset structure:\n")
str(data)

cat("\nFirst six records:\n")
print(head(data))

cat("\nRaw dataset summary:\n")
print(summary(data))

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

cat("\nStress level categories (raw alphabetical table):\n")
print(table(data$stress_level))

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

# D. Cross-column inconsistencies:
#    (1) Physically impossible daily hours (gaming + study + sleep > 24h)
#    (2) Device usage smaller than gaming hours
exceeded_daily_hours <- data %>%
  filter((gaming_hours + study_hours + sleep_hours) > 24)
cat("\nRecords where gaming + study + sleep > 24 hours:\n")
print(nrow(exceeded_daily_hours))

inconsistent_device <- data %>%
  filter(device_usage < gaming_hours)
cat("\nRecords where device_usage < gaming_hours:\n")
print(nrow(inconsistent_device))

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
# 10. STEP 1 OF CLEANING: Flag & Audit Every Anomaly
# ==========================================
reviewed_data <- data %>%
  mutate(
    invalid_addiction_score = addiction_score < 0,
    grade_out_of_range = grades > 100 | grades < 0,
    exceeded_24_hours = (gaming_hours + study_hours + sleep_hours) > 24
  )

total_unique_invalid <- sum(
  reviewed_data$invalid_addiction_score |
    reviewed_data$grade_out_of_range |
    reviewed_data$exceeded_24_hours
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
    total_unique_invalid
  )
)

cat("\nValidation Summary:\n")
print(validation_summary)

write_csv(reviewed_data, "Output/Omar_preprocessing/Gaming_Academic_Performance_reviewed.csv")
write_csv(validation_summary, "Output/Omar_preprocessing/validation_summary.csv")

# Save all invalid records separately for auditing (retaining student_id and flags)
invalid_records <- reviewed_data %>%
  filter(invalid_addiction_score | grade_out_of_range | exceeded_24_hours)
write_csv(invalid_records, "Output/Omar_preprocessing/invalid_records.csv")

# --- VISUALIZATION 1 (After Step 1: Anomaly Audit & Flagging Overview) ---
save_and_show_plot("01_step1_anomaly_audit_overview.png", width = 1650, height = 820, res = 150, function() {
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par))
  par(mfrow = c(1, 2), mar = c(6, 5, 4, 2))

  # Panel A: Bar chart of audited checks (Domain rules vs Standard checks)
  check_counts <- c(
    "Grades > 100" = nrow(high_grades),
    "Addiction < 0" = nrow(negative_addiction),
    "Hours > 24h" = nrow(exceeded_daily_hours),
    "IQR Outliers" = sum(outlier_summary$Outlier_Count),
    "Missing / Dup" = sum(is.na(data)) + duplicate_count
  )
  bar_cols <- c("tomato", "coral", "goldenrod2", "steelblue3", "steelblue3")
  bp <- barplot(
    check_counts,
    col = bar_cols,
    ylim = c(0, max(check_counts) * 1.25),
    ylab = "Number of Flagged Records",
    main = "Step 1A: Audited Quality Checks (Raw N = 8,000)",
    las = 2,
    cex.names = 0.9
  )
  text(x = bp, y = check_counts + 6, labels = check_counts, font = 2, cex = 0.95)

  # Panel B: Pie chart of Valid vs Flagged Invalid Share (Lab 6 style)
  par(mar = c(4, 2, 4, 3))
  valid_n <- nrow(data) - total_unique_invalid
  slices <- c(valid_n, total_unique_invalid)
  pct <- round(slices / sum(slices) * 100, 2)
  pie_labels <- paste0(
    c("Valid Records\n", "Flagged Invalid\n"),
    slices, " (", pct, "%)"
  )
  pie(
    slices,
    labels = pie_labels,
    radius = 0.65,
    init.angle = 20,
    col = c("darkseagreen3", "tomato"),
    border = "white",
    cex = 0.92,
    main = "Step 1B: Raw Dataset Validity Split"
  )
})

# ==========================================
# 11. STEP 2 OF CLEANING: Enforce Physical & Domain Validity
# ==========================================
valid_domain_data <- reviewed_data %>%
  filter(!invalid_addiction_score & !grade_out_of_range & !exceeded_24_hours)

# --- VISUALIZATION 2 (After Step 2: Before vs After Domain Filtering) ---
save_and_show_plot("02_step2_domain_validity_before_after.png", width = 1800, height = 1050, res = 150, function() {
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par))
  par(mfrow = c(2, 3), mar = c(4.5, 4.5, 3.5, 1.5))

  raw_core_hours <- original_data$gaming_hours + original_data$study_hours + original_data$sleep_hours
  clean_core_hours <- valid_domain_data$gaming_hours + valid_domain_data$study_hours + valid_domain_data$sleep_hours

  # Row 1: BEFORE Cleaning (N = 8,000)
  boxplot(
    original_data$grades,
    ylim = c(0, 122),
    col = "mistyrose",
    ylab = "Grade Score",
    main = "BEFORE: Grades (Max = 118.63)"
  )
  abline(h = 100, col = "red3", lwd = 2, lty = 2)
  text(1, 114, "134 invalid (> 100)", col = "red3", font = 2, cex = 0.9)

  boxplot(
    original_data$addiction_score,
    ylim = c(-5.5, 24.5),
    col = "mistyrose",
    ylab = "Addiction Score",
    main = "BEFORE: Addiction (Min = -4.51)"
  )
  abline(h = 0, col = "red3", lwd = 2, lty = 2)
  text(1, -3.6, "107 invalid (< 0)", col = "red3", font = 2, cex = 0.9)

  hist(
    raw_core_hours,
    prob = TRUE,
    breaks = seq(5, 28, by = 1),
    xlim = c(5, 28),
    ylim = c(0, 0.13),
    col = "mistyrose",
    border = "gray40",
    xlab = "Gaming + Study + Sleep (hrs/day)",
    main = "BEFORE: Core Daily Hours (Max = 26.8)"
  )
  lines(density(raw_core_hours), col = "firebrick", lwd = 2)
  abline(v = 24, col = "red3", lwd = 2, lty = 2)
  text(25.7, 0.10, "98 > 24h", col = "red3", font = 2, cex = 0.85)

  # Row 2: AFTER Cleaning (N = 7,667)
  boxplot(
    valid_domain_data$grades,
    ylim = c(0, 122),
    col = "darkseagreen2",
    ylab = "Grade Score",
    main = "AFTER: Grades Bounded [0, 100]"
  )
  abline(h = 100, col = "darkgreen", lwd = 2, lty = 2)

  boxplot(
    valid_domain_data$addiction_score,
    ylim = c(-5.5, 24.5),
    col = "darkseagreen2",
    ylab = "Addiction Score",
    main = "AFTER: Addiction Bounded [0, 23.01]"
  )
  abline(h = 0, col = "darkgreen", lwd = 2, lty = 2)

  hist(
    clean_core_hours,
    prob = TRUE,
    breaks = seq(5, 28, by = 1),
    xlim = c(5, 28),
    ylim = c(0, 0.13),
    col = "darkseagreen2",
    border = "gray40",
    xlab = "Gaming + Study + Sleep (hrs/day)",
    main = "AFTER: Core Daily Hours (<= 24h)"
  )
  lines(density(clean_core_hours), col = "darkgreen", lwd = 2)
  abline(v = 24, col = "darkgreen", lwd = 2, lty = 2)
})

# ==========================================
# 12. STEP 3 OF CLEANING: Standardize Precision & Drop Leakage Columns
# ==========================================
precision_cleaned_data <- valid_domain_data %>%
  select(-student_id, -invalid_addiction_score, -grade_out_of_range, -exceeded_24_hours) %>%
  mutate(grades = round(grades, 2))

# --- VISUALIZATION 3 (After Step 3: Decimal Precision & Schema Cleanup) ---
save_and_show_plot("03_step3_precision_and_schema_cleanup.png", width = 1650, height = 820, res = 150, function() {
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par))
  par(mfrow = c(1, 2), mar = c(5.5, 5, 4, 2))

  # Panel A: Unrounded (>2 decimals) vs Standardized (<=2 decimals) Grades
  before_unrounded <- sum(round(valid_domain_data$grades, 2) != valid_domain_data$grades)
  after_unrounded  <- sum(round(precision_cleaned_data$grades, 2) != precision_cleaned_data$grades)
  prec_mat <- rbind(
    "<= 2 Decimals (Clean)" = c(nrow(valid_domain_data) - before_unrounded, nrow(precision_cleaned_data) - after_unrounded),
    "> 2 Decimals (Noise)"  = c(before_unrounded, after_unrounded)
  )
  colnames(prec_mat) <- c("Before Rounding", "After round(grades, 2)")
  bp1 <- barplot(
    prec_mat,
    beside = TRUE,
    col = c("skyblue3", "tomato"),
    ylim = c(0, nrow(valid_domain_data) * 1.22),
    ylab = "Number of Student Records",
    main = "Step 3A: Grade Decimal Standardization"
  )
  legend("topleft", legend = rownames(prec_mat), fill = c("skyblue3", "tomato"), bty = "n", cex = 0.9)
  text(x = as.vector(bp1), y = as.vector(prec_mat) + 230, labels = as.vector(prec_mat), font = 2, cex = 0.9)

  # Panel B: Feature Schema Cleanup (Preventing ID & Flag Leakage)
  schema_counts <- c(12, 1, 1, 3)
  schema_names <- c("Clean\nPredictors", "Target\n(grades)", "Dropped\nstudent_id", "Dropped\nAudit Flags")
  bp2 <- barplot(
    schema_counts,
    names.arg = schema_names,
    col = c("steelblue3", "darkseagreen3", "orange2", "tomato"),
    ylim = c(0, 14.8),
    ylab = "Number of Columns",
    main = "Step 3B: Schema Cleanup (17 -> 13 Cols)",
    cex.main = 1.05,
    cex.names = 0.88,
    padj = 0.4
  )
  text(
    x = bp2,
    y = schema_counts + 0.7,
    labels = c("12 (Kept)", "1 (Kept)", "1 (Dropped)", "3 (Dropped)"),
    font = 2,
    cex = 0.88
  )
})

# ==========================================
# 13. STEP 4 OF CLEANING: Encode Factors & Lock Logical Ordering
# ==========================================
cleaned_data <- precision_cleaned_data %>%
  mutate(
    gender = factor(gender),
    gaming_genre = factor(gaming_genre),
    # Level order Low -> Medium -> High keeps plots ordered while keeping standard dummy encoding for lm()
    stress_level = factor(stress_level, levels = c("Low", "Medium", "High"))
  )

# --- VISUALIZATION 4 (After Step 4: Raw Alphabetical vs Ordered Factor Encoding) ---
save_and_show_plot("04_step4_factor_ordering_before_after.png", width = 1650, height = 820, res = 150, function() {
  old_par <- par(no.readonly = TRUE)
  on.exit(par(old_par))
  par(mfrow = c(1, 2), mar = c(5, 4.8, 4, 1.5))

  # Panel A: Raw plain-text character behavior (Alphabetical: High -> Low -> Medium)
  alpha_levels <- sort(unique(as.character(precision_cleaned_data$stress_level)))
  alpha_factor <- factor(precision_cleaned_data$stress_level, levels = alpha_levels)
  alpha_medians <- tapply(precision_cleaned_data$grades, alpha_factor, median)

  boxplot(
    precision_cleaned_data$grades ~ alpha_factor,
    col = c("salmon", "lightgreen", "gold"),
    xlab = "Alphabetical Text Order (Scrambled!)",
    ylab = "Academic Grades",
    cex.main = 1.0,
    main = "Step 4A: BEFORE Factor Ordering (High -> Low -> Med)"
  )
  lines(1:3, alpha_medians, col = "red3", lwd = 2.5, lty = 2)
  points(1:3, alpha_medians, col = "red3", pch = 19, cex = 1.3)

  # Panel B: Properly ordered Factor in cleaned_data (Logical: Low -> Medium -> High)
  ordered_medians <- tapply(cleaned_data$grades, cleaned_data$stress_level, median)

  boxplot(
    grades ~ stress_level,
    data = cleaned_data,
    col = c("lightgreen", "gold", "salmon"),
    xlab = "Ordered Factor Levels (Low -> Medium -> High)",
    ylab = "Academic Grades",
    cex.main = 1.0,
    main = "Step 4B: AFTER Factor Ordering (True Trend Revealed)"
  )
  lines(1:3, ordered_medians, col = "navy", lwd = 2.5)
  points(1:3, ordered_medians, col = "navy", pch = 19, cex = 1.3)
})

# ==========================================
# 14. Final Verification & Export (.CSV and .RDS)
# ==========================================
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

cat("\nPreprocessing completed successfully. Clean files and 4 diagnostic plots saved in Output/Omar_preprocessing/.\n")
