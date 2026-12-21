if (basename(getwd()) == "R") {
  setwd("..")
}

out_dir <- "Output/Mark_Regression"

dir.create(
  out_dir,
  recursive = TRUE,
  showWarnings = FALSE
)


# Load data

df <- readRDS("Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")


# Train and test split

source("R/train_test_split.R")

sets <- train_test_split(df)

train_data <- sets$train
test_data <- sets$test

nrow(train_data)
nrow(test_data)


# Multiple Linear Regression

fit <- lm(
  grades ~ age +
    gender +
    gaming_hours +
    study_hours +
    sleep_hours +
    attendance +
    gaming_genre +
    social_activity +
    device_usage +
    reaction_time_ms +
    addiction_score +
    stress_level,
  data = train_data
)




# Prediction

predicted <- predict(fit, newdata = test_data)

actual <- test_data$grades


# Training metrics

R2 <- summary(fit)$r.squared

Train_RMSE <- sqrt(mean(residuals(fit)^2))

Train_MAE <- mean(abs(residuals(fit)))


# Test metrics

Test_R2 <- 1 - sum((actual - predicted)^2) /
  sum((actual - mean(actual))^2)

RMSE <- sqrt(mean((actual - predicted)^2))

MAE <- mean(abs(actual - predicted))


# Predict the training mean for every test student

baseline <- mean(train_data$grades)

Baseline_MAE <- mean(abs(actual - baseline))

Improvement <- 100 * (Baseline_MAE - MAE) / Baseline_MAE

R2
Test_R2
Train_MAE
RMSE
MAE


# Actual vs Predicted

png(file.path(out_dir, "Actual_vs_Predicted.png"))

plot(
  actual,
  predicted,
  main = "Actual vs Predicted Grades",
  xlab = "Actual Grades",
  ylab = "Predicted Grades",
  col = "blue",
  pch = 16
)

abline(0, 1, col = "red")

dev.off()


# Prediction error ranges

errors <- abs(actual - predicted)

counts <- c(
  sum(errors <= 5),
  sum(errors > 5 & errors <= 10),
  sum(errors > 10)
)

percent <- counts / length(errors) * 100

png(file.path(out_dir, "Error_Ranges.png"))

barplot(

  percent,
  names.arg = c("0-5", "Over 5 to 10", "Above 10"),
  col = c("lightgreen", "lightblue", "orange"),
  main = "Prediction Error Distribution",
  xlab = "Absolute Error",
  ylab = "Percentage",
  ylim = c(0, 60)


)

dev.off()


# Gaming hours vs grades

hours <- cut(
  test_data$gaming_hours,
  breaks = c(0, 2, 4, 6, 8),
  include.lowest = TRUE
)

actual_mean <- tapply(actual, hours, mean)

predicted_mean <- tapply(predicted, hours, mean)

group_MAE <- tapply(errors, hours, mean)

gaming_results <- data.frame(
  Students = as.numeric(table(hours)),
  Actual = actual_mean,
  Predicted = predicted_mean,
  MAE = group_MAE
)

write.csv(
  gaming_results,
  file.path(out_dir, "Gaming_Errors.csv")
)

png(file.path(out_dir, "Gaming_and_Grades.png"))

barplot(
  rbind(actual_mean, predicted_mean),
  beside = TRUE,
  col = c("lightblue", "lightgreen"),
  names.arg = c("0-2", "2-4", "4-6", "6-8"),
  legend.text = c("Actual", "Predicted"),
  main = "Gaming Hours vs Grades",
  xlab = "Gaming Hours",
  ylab = "Average Grades",
  ylim = c(0, 100)
)

dev.off()


# Training vs testing RMSE

png(file.path(out_dir, "Train_vs_Test_RMSE.png"))

barplot(
  c(Train_RMSE, RMSE),
  names.arg = c("Training", "Testing"),
  col = c("lightblue", "lightgreen"),
  main = "Training vs Testing RMSE",
  ylab = "RMSE"
)

dev.off()


# Save results

results <- data.frame(
  R2,
  Test_R2,
  Train_RMSE,
  RMSE,
  Train_MAE,
  MAE,
  Baseline_MAE,
  Improvement
)

write.csv(
  results,
  file.path(out_dir, "Evaluation.csv"),
  row.names = FALSE
)

predictions <- data.frame(
  actual,
  predicted
)

write.csv(
  predictions,
  file.path(out_dir, "Predictions.csv"),
  row.names = FALSE
)





