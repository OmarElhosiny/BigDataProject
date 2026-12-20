if (basename(getwd()) == "R") {
  setwd("..")
}

df <- readRDS("Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")

out_dir <- "Output/Youssef_Hypothesis"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

numeric_data <- df[, c("age", "gaming_hours", "study_hours",
                       "sleep_hours", "attendance", "social_activity",
                       "device_usage", "reaction_time_ms",
                       "addiction_score", "grades")]

correlation_matrix <- cor(numeric_data)

print(round(correlation_matrix, 2))

write.csv(correlation_matrix,
          "Output/Youssef_Hypothesis/correlation_matrix.csv")
library(corrplot)

png("Output/Youssef_Hypothesis/correlation_heatmap.png",
    width = 1200, height = 1000)

corrplot(correlation_matrix,
         method = "color",
         addCoef.col = "black",
         tl.col = "black",
         tl.srt = 45)

dev.off()
png("Output/Youssef_Hypothesis/scatter_plots.png",
    width = 1600, height = 1200)

par(mfrow = c(2, 2))

plot(df$gaming_hours, df$grades,
     main = "Gaming Hours vs Grades",
     xlab = "Gaming Hours", ylab = "Grades",
     col = "steelblue", pch = 16, cex = 0.4)
abline(lm(grades ~ gaming_hours, data = df),
       col = "red", lwd = 3)

plot(df$study_hours, df$grades,
     main = "Study Hours vs Grades",
     xlab = "Study Hours", ylab = "Grades",
     col = "steelblue", pch = 16, cex = 0.4)
abline(lm(grades ~ study_hours, data = df),
       col = "red", lwd = 3)

plot(df$addiction_score, df$grades,
     main = "Addiction Score vs Grades",
     xlab = "Addiction Score", ylab = "Grades",
     col = "steelblue", pch = 16, cex = 0.4)
abline(lm(grades ~ addiction_score, data = df),
       col = "red", lwd = 3)

plot(df$sleep_hours, df$grades,
     main = "Sleep Hours vs Grades",
     xlab = "Sleep Hours", ylab = "Grades",
     col = "steelblue", pch = 16, cex = 0.4)
abline(lm(grades ~ sleep_hours, data = df),
       col = "red", lwd = 3)

dev.off()
pearson_test <- cor.test(df$gaming_hours, df$grades,
                         method = "pearson")

print(pearson_test)

if (pearson_test$p.value < 0.05) {
  print("Reject H0")
} else {
  print("Fail to reject H0")
}
print(aggregate(grades ~ stress_level,
                data = df, FUN = mean))

anova_model <- aov(grades ~ stress_level, data = df)

print(summary(anova_model))

if (summary(anova_model)[[1]][["Pr(>F)"]][1] < 0.05) {
  print("Reject H0")
  print(TukeyHSD(anova_model))
} else {
  print("Fail to reject H0")
}
male_grades <- df$grades[df$gender == "Male"]
female_grades <- df$grades[df$gender == "Female"]

print(mean(male_grades))
print(mean(female_grades))

gender_test <- t.test(male_grades, female_grades)

print(gender_test)

if (gender_test$p.value < 0.05) {
  print("Reject H0")
} else {
  print("Fail to reject H0")
}
capture.output(pearson_test,
               file = "Output/Youssef_Hypothesis/pearson_test.txt")

capture.output(summary(anova_model), TukeyHSD(anova_model),
               file = "Output/Youssef_Hypothesis/anova_test.txt")

capture.output(gender_test,
               file = "Output/Youssef_Hypothesis/gender_test.txt")
