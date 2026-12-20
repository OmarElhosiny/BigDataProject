# Section (d - Part 1): Univariate & Categorical Data Visualizations

**Owner:** Reem

The analysis covers 7,667 students and 13 variables. It describes how students spend their time, how grades vary and how the distributions compare across stress levels, gaming genres and gender.

## 1. Summary Statistics Table

The team removed 333 distinct records from the original 8,000. The checks covered grades above 100, negative addiction scores and more than 24 combined hours of gaming, study and sleep per day. The cleaned dataset excludes student IDs and temporary validation flags.

The bar chart for age shows counts for each integer age. SD denotes the sample standard deviation. Each histogram counts students in equal-width intervals. In each boxplot, the line marks the median and the box spans the middle 50% of observations. Points beyond the whiskers are potential outliers under the 1.5 × IQR rule.

### Numerical variables

| Variable | Mean | Median | SD | Min | Max |
| --- | ---: | ---: | ---: | ---: | ---: |
| Age (years) | 19.98 | 20.00 | 2.59 | 16.00 | 24.00 |
| Gaming (hours/day) | 4.12 | 4.18 | 2.27 | 0.00 | 8.00 |
| Study (hours/day) | 5.36 | 5.31 | 2.54 | 1.00 | 10.00 |
| Sleep (hours/night) | 6.46 | 6.45 | 1.44 | 4.00 | 9.00 |
| Attendance (%) | 79.80 | 79.54 | 11.58 | 60.00 | 100.00 |
| Social activity (hours/day) | 2.50 | 2.50 | 1.44 | 0.00 | 5.00 |
| Device use (hours/day) | 7.63 | 7.65 | 2.65 | 1.10 | 13.91 |
| Reaction time (ms) | 270.69 | 270.06 | 28.96 | 183.26 | 343.49 |
| Addiction score | 10.02 | 10.08 | 4.87 | 0.00 | 23.01 |
| Grade (out of 100) | 65.08 | 65.97 | 22.02 | 0.00 | 100.00 |

### Key findings

Median grades differed by 35.40 points between the high- and low-stress groups. The corresponding spread across gaming genres was only 0.305 points. These comparisons describe the sample and do not establish cause and effect.

## 2. Distributions (Histograms)

### Figure 1. Gaming hours

![Gaming hours](../Output/Reem_EDA/gaming_hours_histogram.png)

**Observation and interpretation.** Students averaged 4.12 hours of gaming per day. The most common interval was 5 to under 6 hours (1,039 students). The other intervals each contained at least 847 students, so no single interval dominated.

### Figure 2. Academic grades

![Academic grades](../Output/Reem_EDA/grades_histogram.png)

**Observation and interpretation.** Grades extended further toward the low end. The largest group scored 60 to under 70 (1,194 students), closely followed by 90 to 100 (1,179). Overall, 73.78% scored at least 50.

### Figure 3. Study hours

![Study hours](../Output/Reem_EDA/study_hours_histogram.png)

**Observation and interpretation.** Students averaged 5.36 hours of study per day, 1.24 hours more than they spent gaming. The largest group studied 6 to under 7 hours (925 students), while 727 studied 9 to 10 hours.

### Figure 4. Sleep hours

![Sleep hours](../Output/Reem_EDA/sleep_hours_histogram.png)

**Observation and interpretation.** The median was 6.45 hours per night. Counts declined gradually from 1,582 students in the shortest interval to 1,465 in the longest. No single sleep interval accounted for much more than one fifth of the sample.

### Figure 5. Attendance

![Attendance](../Output/Reem_EDA/attendance_histogram.png)

**Observation and interpretation.** Attendance averaged 79.80%. Counts ranged from 914 to 990 students per five-percentage-point interval, indicating a fairly even spread across the observed range of 60% to 100%.

### Figure 6. Gaming addiction scores

![Gaming addiction scores](../Output/Reem_EDA/addiction_score_histogram.png)

**Observation and interpretation.** Scores peaked between 10 and 12, with 1,061 students scoring at least 10 but below 12. Just 78 students scored 20 or more. These are score intervals, not diagnostic categories.

### Figure 7. Social activity

![Social activity](../Output/Reem_EDA/social_activity_histogram.png)

**Observation and interpretation.** Students spent an average of 2.50 hours per day on social activities. Each half-hour interval contained 750 to 783 students, so the distribution was nearly uniform from 0 to 5 hours.

### Figure 8. Device usage

![Device usage](../Output/Reem_EDA/device_usage_histogram.png)

**Observation and interpretation.** Daily device use averaged 7.63 hours. About 61.85% of students reported 5 to under 10 hours. Device use includes gaming, so adding these two measures would count gaming time twice.

### Figure 9. Reaction time

![Reaction time](../Output/Reem_EDA/reaction_time_histogram.png)

**Observation and interpretation.** The median reaction time was 270.06 ms. About 73.24% of responses fell between 240 and under 310 ms. The most common interval was 250 to under 260 ms (858 students).

### Figure 10. Age (discrete bar chart)

![Age](../Output/Reem_EDA/age_distribution.png)

**Observation and interpretation.** Ages ranged from 16 to 24, with a median of 20 years. The largest group (age 16, 881 students) exceeded the smallest (age 20, 830 students) by just 51 students.

## 3. Categorical Bar Charts and Gaming Genre Shares

### Figure 11. Gender

![Gender](../Output/Reem_EDA/gender_distribution.png)

**Observation and interpretation.** Male students accounted for 48.94% of the sample and female students for 47.37%. The Other category accounted for 3.69% (283 students), so comparisons involving this group draw on fewer observations.

### Figure 12. Stress level

![Stress level](../Output/Reem_EDA/stress_level_distribution.png)

**Observation and interpretation.** Medium stress was the most common category (4,077 students, 53.18%). Low stress accounted for 34.09% and high stress for 12.73%. The groups differ substantially in size.

### Figure 13. Students by gaming genre

![Students by gaming genre](../Output/Reem_EDA/gaming_genre_bar.png)

**Observation and interpretation.** First-person shooter (FPS) games were the most common primary genre, with 3,050 students. Role-playing games (RPG) and Casual games were nearly tied at 2,313 and 2,304 students.

### Figure 14. Gaming genre shares

![Gaming genre shares](../Output/Reem_EDA/gaming_genre_distribution.png)

**Observation and interpretation.** FPS accounted for 39.78% of students. Although it was the largest single category, most students reported another primary genre. RPG and Casual together accounted for 60.22%.

## 4. Comparative Boxplots

### Figure 15. Time spent on activities

![Time spent on activities](../Output/Reem_EDA/activities_boxplot.png)

**Observation and interpretation.** Median sleep duration was 6.45 hours, compared with 5.31 hours of study and 4.18 hours of gaming. Study hours had the widest middle spread (IQR 4.33 hours), followed by gaming (3.81) and sleep (2.47).

### Figure 16. Distribution of grades

![Distribution of grades](../Output/Reem_EDA/grades_boxplot.png)

**Observation and interpretation.** The middle 50% of grades ranged from about 49.03 to 82.72. The median was 65.97. The longer lower whisker reflects a tail toward lower grades, with no outliers under the full-sample rule.

### Figure 17. Grades by stress level

![Grades by stress level](../Output/Reem_EDA/grades_by_stress.png)

**Observation and interpretation.** Median grades rose from 46.15 in the low-stress group to 71.36 in the medium group and 81.55 in the high group. A grade of 15.46 was an outlier within the medium group only, because the limits depend on the group.

### Figure 18. Grades by gaming genre

![Grades by gaming genre](../Output/Reem_EDA/grades_by_genre.png)

**Observation and interpretation.** Median grades were 66.115 for Casual, 65.810 for FPS and 65.930 for RPG. The middle halves of the three distributions overlapped substantially, with little visible separation by genre.

### Figure 19. Grades by gender

![Grades by gender](../Output/Reem_EDA/grades_by_gender.png)

**Observation and interpretation.** Median grades were 66.32 for Female, 65.745 for Male and 65.12 for Other. The boxes overlap substantially. The 1.20-point gap between the highest and lowest medians is small relative to the overall grade IQR of 33.695 points.

### Figure 20. Addiction scores by gender

![Addiction scores by gender](../Output/Reem_EDA/addiction_by_gender.png)

**Observation and interpretation.** Median scores were 10.02 for Female, 10.13 for Male and 10.12 for Other. The boxes overlapped closely, and no group showed outliers. Similar sample medians alone do not establish statistical equivalence.

## Reproducibility

Run [the EDA script](../R/02_eda_univariate_reem.R) from the project root using the [cleaned RDS dataset](../Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds). The script saves the [summary statistics](../Output/Reem_EDA/summary_statistics.csv) and the 20 figures in `Output/Reem_EDA/`.
