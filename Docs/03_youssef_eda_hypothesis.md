# Bivariate EDA and Hypothesis Testing

Author: Youssef Ahmed Mohamed

## 1. Correlation Analysis

Pearson correlation was calculated between the 10 numerical
variables using the cleaned dataset of 7,667 students.

![Correlation Heatmap](../Output/Youssef_Hypothesis/correlation_heatmap.png)

| Variable | Correlation with Grades |
|---|---:|
| Study Hours | 0.73 |
| Gaming Hours | -0.57 |
| Reaction Time | 0.54 |
| Addiction Score | -0.52 |
| Device Usage | -0.49 |
| Sleep Hours | 0.23 |
| Attendance | 0.12 |

Study hours have the strongest positive correlation with
grades among the selected variables. Gaming hours and
addiction score have negative correlations with grades.

## 2. Scatter Plots

![Scatter Plots](../Output/Youssef_Hypothesis/scatter_plots.png)

- Gaming Hours: Grades tend to decrease as gaming hours increase.
- Study Hours: Grades tend to increase as study hours increase.
- Addiction Score: Higher addiction scores are associated with lower grades.
- Sleep Hours: There is a weak positive relationship with grades.

## 3. Hypothesis Testing

The significance level used for all tests is 0.05.

### 3.1 Pearson Correlation Test

H0: There is no linear correlation between gaming hours and grades.

H1: There is a linear correlation between gaming hours and grades.

- Correlation coefficient: -0.5732
- T-statistic: -61.245
- Degrees of freedom: 7665
- P-value: < 2.2e-16
- Decision: Reject H0.

There is a statistically significant negative correlation
between gaming hours and academic grades.

### 3.2 One-Way ANOVA

H0: Mean grades are equal across all stress levels.

H1: At least one stress level has a different mean grade.

- F-statistic: 1657
- Degrees of freedom: 2 and 7664
- P-value: < 2e-16
- Decision: Reject H0.

There is a statistically significant difference in mean
grades across stress levels.

#### Tukey Post-Hoc Test

| Comparison | Mean Difference |
|---|---:|
| Medium - Low | 23.28 |
| High - Low | 31.62 |
| High - Medium | 8.34 |

All three comparisons were statistically significant.

### 3.3 Welch Two-Sample T-Test

H0: Male and female students have equal mean grades.

H1: Male and female students have different mean grades.

- Male mean: 64.80
- Female mean: 65.42
- T-statistic: -1.2133
- P-value: 0.225
- Decision: Fail to reject H0.

There is insufficient evidence of a significant difference
between male and female students' mean grades.

## 4. Conclusion

Study hours are positively associated with grades, while
gaming hours and addiction scores are negatively associated
with grades. Mean grades also differ across stress levels.

The analysis does not establish causation. Statistical test
assumptions were not formally verified.
