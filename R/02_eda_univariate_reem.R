# Step 1: Load the cleaned dataset
if (basename(getwd()) == "R") {
  setwd("..")
}

out_dir <- "Output/Reem_EDA"

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

df <- readRDS("Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")


# Verify the cleaned dataset
print(dim(df))
print(head(df))
str(df)

print(c(
  Missing = sum(is.na(df)),
  Duplicates = sum(duplicated(df)),
  InvalidGrades = sum(df$grades < 0 | df$grades > 100),
  NegativeScores = sum(df$addiction_score < 0),
  HoursAbove24 = sum(round(df$gaming_hours +
                             df$study_hours +
                             df$sleep_hours, 2) > 24)
))

stopifnot(nrow(df) == 7667,
          ncol(df) == 13,
          !anyNA(df))

stopifnot(identical(levels(df$stress_level),
                    c("Low", "Medium", "High")))


# Step 2: Descriptive Statistics
numerical_data <- df[, c("age",
                         "gaming_hours",
                         "study_hours",
                         "sleep_hours",
                         "attendance",
                         "social_activity",
                         "device_usage",
                         "reaction_time_ms",
                         "addiction_score",
                         "grades")]

descriptive_stats <- data.frame(
  Variable = names(numerical_data),
  Mean = round(sapply(numerical_data, mean), 2),
  Median = round(sapply(numerical_data, median), 2),
  SD = round(sapply(numerical_data, sd), 2),
  Min = sapply(numerical_data, min),
  Max = sapply(numerical_data, max),
  row.names = NULL
)

print(descriptive_stats)

write.csv(descriptive_stats,
          file.path(out_dir, "summary_statistics.csv"),
          row.names = FALSE)


# Step 3: Gaming Hours Distribution
print(summary(df$gaming_hours))
print(sd(df$gaming_hours))

png(file.path(out_dir, "gaming_hours_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$gaming_hours,
          main = "Distribution of Gaming Hours",
          xlab = "Gaming (hours/day)",
          ylab = "Number of Students",
          col = "skyblue",
          border = "black",
          breaks = 0:8,
          right = FALSE)

dev.off()

print(h$counts)


# Step 4: Grades Distribution
print(summary(df$grades))
print(sd(df$grades))

png(file.path(out_dir, "grades_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$grades,
          main = "Distribution of Academic Grades",
          xlab = "Grade (out of 100)",
          ylab = "Number of Students",
          col = "lightgreen",
          border = "black",
          breaks = seq(0, 100, 10),
          right = FALSE)

dev.off()

print(h$counts)


# Step 5: Study Hours Distribution
print(summary(df$study_hours))
print(sd(df$study_hours))

png(file.path(out_dir, "study_hours_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$study_hours,
          main = "Distribution of Study Hours",
          xlab = "Study (hours/day)",
          ylab = "Number of Students",
          col = "plum",
          border = "black",
          breaks = 1:10,
          right = FALSE)

dev.off()

print(h$counts)


# Step 6: Sleep Hours Distribution
print(summary(df$sleep_hours))
print(sd(df$sleep_hours))

png(file.path(out_dir, "sleep_hours_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$sleep_hours,
          main = "Distribution of Sleep Hours",
          xlab = "Sleep (hours/night)",
          ylab = "Number of Students",
          col = "lightsalmon",
          border = "black",
          breaks = 4:9,
          right = FALSE)

dev.off()

print(h$counts)


# Step 7: Attendance Distribution
print(summary(df$attendance))
print(sd(df$attendance))

png(file.path(out_dir, "attendance_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$attendance,
          main = "Student Attendance",
          xlab = "Attendance (%)",
          ylab = "Number of Students",
          col = "lightgoldenrod",
          border = "black",
          breaks = seq(60, 100, 5),
          right = FALSE)

dev.off()

print(h$counts)


# Step 8: Boxplots
# 8.1 Gaming, Study and Sleep Hours
activities <- df[, c("gaming_hours",
                     "study_hours",
                     "sleep_hours")]

print(summary(activities))

print(sapply(activities, IQR))

print(sapply(activities,
             function(x) length(boxplot.stats(x)$out)))

png(file.path(out_dir, "activities_boxplot.png"),
    width = 1200, height = 800, res = 130)

boxplot(activities,
        names = c("Gaming", "Study", "Sleep"),
        main = "Distribution of Student Activities",
        ylab = "Hours",
        col = c("skyblue", "plum", "lightsalmon"))

dev.off()


# 8.2 Academic Grades Boxplot
print(summary(df$grades))

print(IQR(df$grades))

print(boxplot.stats(df$grades)$out)

png(file.path(out_dir, "grades_boxplot.png"),
    width = 1200, height = 800, res = 130)

boxplot(df$grades,
        main = "Academic Grades",
        ylab = "Grade (out of 100)",
        col = "lightgreen")

dev.off()


# Step 9: Categorical Variables Visualization
# Define consistent colors
gender_cols <- c(Female = "lightpink",
                 Male = "skyblue",
                 Other = "plum")

genre_cols <- c(Casual = "lightgreen",
                FPS = "skyblue",
                RPG = "lightsalmon")

stress_cols <- c(Low = "lightgreen",
                 Medium = "gold",
                 High = "salmon")


# 9.1 Gender Distribution
gender_counts <- table(df$gender)

gender_percentages <- round(prop.table(gender_counts) * 100, 2)

print(gender_counts)
print(gender_percentages)

png(file.path(out_dir, "gender_distribution.png"),
    width = 1200, height = 800, res = 130)

barplot(gender_counts,
        main = "Gender Distribution",
        xlab = "Gender",
        ylab = "Number of Students",
        col = gender_cols[names(gender_counts)],
        ylim = c(0, max(gender_counts) * 1.15))

dev.off()


# 9.2 Gaming Genre Distribution
genre_counts <- table(df$gaming_genre)

genre_percentages <- round(prop.table(genre_counts) * 100, 2)

print(genre_counts)
print(genre_percentages)


# Gaming Genre Bar Chart
png(file.path(out_dir, "gaming_genre_bar.png"),
    width = 1200, height = 800, res = 130)

barplot(genre_counts,
        main = "Students by Gaming Genre",
        xlab = "Gaming Genre",
        ylab = "Number of Students",
        col = genre_cols[names(genre_counts)],
        ylim = c(0, max(genre_counts) * 1.15))

dev.off()


# Gaming Genre Pie Chart
genre_labels <- paste0(names(genre_counts),
                       "\n",
                       genre_percentages, "%")

png(file.path(out_dir, "gaming_genre_distribution.png"),
    width = 1200, height = 800, res = 130)

pie(genre_counts,
    labels = genre_labels,
    main = "Gaming Genre Distribution",
    col = genre_cols[names(genre_counts)],
    border = "white")

dev.off()


# 9.3 Stress Level Distribution
stress_counts <- table(df$stress_level)

stress_percentages <- round(prop.table(stress_counts) * 100, 2)

print(stress_counts)
print(stress_percentages)

png(file.path(out_dir, "stress_level_distribution.png"),
    width = 1200, height = 800, res = 130)

barplot(stress_counts,
        main = "Stress Level Distribution",
        xlab = "Stress Level",
        ylab = "Number of Students",
        col = stress_cols[names(stress_counts)],
        ylim = c(0, max(stress_counts) * 1.15))

dev.off()


# Step 10: Age Distribution
age_counts <- table(df$age)

age_percentages <- round(prop.table(age_counts) * 100, 2)

print(age_counts)
print(age_percentages)

png(file.path(out_dir, "age_distribution.png"),
    width = 1200, height = 800, res = 130)

barplot(age_counts,
        main = "Age Distribution of Students",
        xlab = "Age (years)",
        ylab = "Number of Students",
        col = "lightseagreen",
        ylim = c(0, max(age_counts) * 1.15))

dev.off()


# Step 11: Addiction Score Distribution
print(summary(df$addiction_score))
print(sd(df$addiction_score))

png(file.path(out_dir, "addiction_score_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$addiction_score,
          main = "Gaming Addiction Scores",
          xlab = "Addiction Score",
          ylab = "Number of Students",
          col = "lightcoral",
          border = "black",
          breaks = seq(0, 24, 2),
          right = FALSE)

dev.off()

print(h$counts)


# Step 12: Remaining Numerical Variables
# 12.1 Social Activity Distribution
print(summary(df$social_activity))
print(sd(df$social_activity))

png(file.path(out_dir, "social_activity_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$social_activity,
          main = "Social Activity",
          xlab = "Social Activity (hours/day)",
          ylab = "Number of Students",
          col = "khaki",
          border = "black",
          breaks = seq(0, 5, 0.5),
          right = FALSE)

dev.off()

print(h$counts)


# 12.2 Device Usage Distribution
print(summary(df$device_usage))
print(sd(df$device_usage))

png(file.path(out_dir, "device_usage_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$device_usage,
          main = "Device Usage",
          xlab = "Device Usage (hours/day)",
          ylab = "Number of Students",
          col = "lightsteelblue",
          border = "black",
          breaks = 1:14,
          right = FALSE)

dev.off()

print(h$counts)


# 12.3 Reaction Time Distribution
print(summary(df$reaction_time_ms))
print(sd(df$reaction_time_ms))

png(file.path(out_dir, "reaction_time_histogram.png"),
    width = 1200, height = 800, res = 130)

h <- hist(df$reaction_time_ms,
          main = "Reaction Time",
          xlab = "Reaction Time (ms)",
          ylab = "Number of Students",
          col = "thistle",
          border = "black",
          breaks = seq(180, 350, 10),
          right = FALSE)

dev.off()

print(h$counts)


# Step 13: Numerical vs Categorical Variables
# 13.1 Grades by Stress Level
print(aggregate(grades ~ stress_level,
                data = df, FUN = mean))

print(aggregate(grades ~ stress_level,
                data = df, FUN = median))

print(tapply(df$grades, df$stress_level,
             function(x) boxplot.stats(x)$out))

png(file.path(out_dir, "grades_by_stress.png"),
    width = 1200, height = 800, res = 130)

boxplot(grades ~ stress_level,
        data = df,
        main = "Grades by Stress Level",
        xlab = "Stress Level",
        ylab = "Grades",
        col = stress_cols[levels(df$stress_level)])

dev.off()


# 13.2 Grades by Gaming Genre
print(aggregate(grades ~ gaming_genre,
                data = df, FUN = mean))

print(aggregate(grades ~ gaming_genre,
                data = df, FUN = median))

print(tapply(df$grades, df$gaming_genre,
             function(x) boxplot.stats(x)$out))

png(file.path(out_dir, "grades_by_genre.png"),
    width = 1200, height = 800, res = 130)

boxplot(grades ~ gaming_genre,
        data = df,
        main = "Grades by Gaming Genre",
        xlab = "Gaming Genre",
        ylab = "Grades",
        col = genre_cols[levels(df$gaming_genre)])

dev.off()


# 13.3 Addiction Score by Gender
print(aggregate(addiction_score ~ gender,
                data = df, FUN = mean))

print(aggregate(addiction_score ~ gender,
                data = df, FUN = median))

print(tapply(df$addiction_score, df$gender,
             function(x) boxplot.stats(x)$out))

png(file.path(out_dir, "addiction_by_gender.png"),
    width = 1200, height = 800, res = 130)

boxplot(addiction_score ~ gender,
        data = df,
        main = "Addiction Score by Gender",
        xlab = "Gender",
        ylab = "Addiction Score",
        col = gender_cols[levels(df$gender)])

dev.off()


# 13.4 Grades by Gender
print(aggregate(grades ~ gender,
                data = df, FUN = mean))

print(aggregate(grades ~ gender,
                data = df, FUN = median))

print(tapply(df$grades, df$gender,
             function(x) boxplot.stats(x)$out))

png(file.path(out_dir, "grades_by_gender.png"),
    width = 1200, height = 800, res = 130)

boxplot(grades ~ gender,
        data = df,
        main = "Grades by Gender",
        xlab = "Gender",
        ylab = "Grades",
        col = gender_cols[levels(df$gender)])

dev.off()


# EDA Completed
cat("EDA complete. Results saved in", out_dir, "\n")
