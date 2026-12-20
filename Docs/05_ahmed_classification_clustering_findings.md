# Sections (h, i, j): Decision Tree, K-Means & Project Findings

**Owner:** Ahmed

## h. Decision Tree (Custom ID3) & K-Means Justification

### Decision Tree Classification

A custom ID3-style decision tree algorithm was implemented to classify students according to academic performance.

Unlike the original three-class proposal, the implemented model uses a **binary classification target** derived from the `grades` variable:

- **Fail:** `grades < 60`
- **Pass:** `grades >= 60`

The original `grades` column was removed after generating the target to prevent direct target leakage. The `student_id` identifier was also excluded from the predictors.

The model uses the following twelve predictors:

- `age`
- `gender`
- `gaming_hours`
- `study_hours`
- `sleep_hours`
- `attendance`
- `gaming_genre`
- `social_activity`
- `device_usage`
- `reaction_time_ms`
- `addiction_score`
- `stress_level`

The dataset was divided into training and testing subsets using the shared **80/20 split with `set.seed(42)`**, maintaining consistency with the team's experimental setup.

A custom ID3-style algorithm was implemented using entropy and information gain to select splitting variables. Categorical variables are handled through categorical splits, while continuous numerical variables are handled through threshold-based binary splits. This extends the traditional categorical ID3 approach to accommodate the dataset's numerical attributes.

The algorithm was selected because decision trees provide an interpretable classification structure. They represent decisions through understandable feature conditions and thresholds, making it possible to examine how student behavioral and lifestyle characteristics are associated with academic performance.

The learned tree selected `study_hours` as its root splitting variable, with a threshold of approximately **5.705 hours per day**. The next level used `gaming_hours`, with different thresholds depending on the branch.

### K-Means Clustering

K-Means clustering was included as an unsupervised learning technique to identify groups of students with similar gaming habits and behavioral characteristics.

Six numerical variables were selected:

- `gaming_hours`
- `study_hours`
- `sleep_hours`
- `attendance`
- `reaction_time_ms`
- `addiction_score`

The `grades` variable, derived classification target, and student identifiers were excluded so that clusters would be formed using behavioral and lifestyle characteristics rather than academic outcomes.

All six variables were standardized before clustering to prevent differences in measurement scales from dominating the distance calculations.

The Elbow Method and average Silhouette Width were used to examine candidate cluster counts. The highest sampled average silhouette width among the tested candidates selected **K = 2**.

Unlike supervised classification, K-Means was performed on all 7,667 observations with complete values for the selected features. No train/test split was required for this exploratory unsupervised analysis.

The resulting clusters provide an interpretable way to profile students according to their gaming and lifestyle patterns.

## i. Performance Measures & Evaluation (Classification)

The ID3 model was evaluated using the held-out test set containing **1,534 observations**.

The evaluation included a confusion matrix, overall accuracy, and class-wise precision, recall, and F1-score.

### Confusion Matrix

| Actual / Predicted | Fail | Pass |
|---|---:|---:|
| Fail | 548 | 70 |
| Pass | 84 | 832 |

The model correctly classified 1,380 out of 1,534 test observations.

### Overall Performance

| Metric | Result |
|---|---:|
| Accuracy | 89.96% |
| Macro Precision | 89.47% |
| Macro Recall | 89.75% |
| Macro F1-score | 89.60% |

### Class-wise Performance

| Class | Precision | Recall | F1-score |
|---|---:|---:|---:|
| Fail | 86.71% | 88.67% | 87.68% |
| Pass | 92.24% | 90.83% | 91.53% |

The model achieved strong performance across both classes. The relatively close F1-scores indicate that the classifier performed consistently when identifying both failing and passing students.

The model incorrectly classified 70 failing students as passing and 84 passing students as failing. These errors demonstrate that the model is not perfectly accurate, despite its overall strong test performance.

## j. Discussion and Quantification of Relevant Project Findings

### Decision Tree Findings

The custom ID3-style classifier achieved **89.96% test accuracy** and a **89.60% macro F1-score**.

The root node selected `study_hours` with a splitting threshold of approximately 5.705 hours per day, followed by `gaming_hours` in the second level.

This indicates that study time and gaming time provide useful information for distinguishing the two academic performance categories in this dataset.

### K-Means Findings

The K-Means algorithm identified two student behavioral groups among the 7,667 observations.

| Feature | Cluster 1 | Cluster 2 |
|---|---:|---:|
| Number of students | 3,733 | 3,934 |
| Percentage | 48.67% | 51.33% |
| Gaming hours/day | 2.14 | 6.00 |
| Study hours/day | 5.43 | 5.30 |
| Sleep hours/day | 6.46 | 6.45 |
| Attendance | 79.73% | 79.87% |
| Reaction time (ms) | 295.14 | 247.49 |
| Addiction score | 5.97 | 13.87 |

Cluster 1 represents students with lower average gaming activity and lower addiction scores. Cluster 2 represents students with higher average gaming activity and higher addiction scores.

The most noticeable differences between the groups are in gaming hours, addiction score, and reaction time. Their average study hours, sleep duration, and attendance are very similar.

These clusters provide descriptive behavioral profiles and should not be interpreted as academic performance categories or evidence of causal relationships.


### Overall Conclusion

The classification and clustering analyses provide complementary perspectives on the relationship between student behavior and academic performance.

The decision tree demonstrates that behavioral and lifestyle variables can be used to predict whether a student belongs to the Fail or Pass category. K-Means complements this analysis by identifying two groups with distinct gaming activity and addiction-score profiles.

Together, these approaches help characterize student behavior and its association with academic outcomes. However, the results demonstrate predictive and descriptive relationships rather than causal effects.

**Note:** K = 2 was selected because it achieved the highest sampled average silhouette width among the tested candidates. This does not establish that two clusters are universally optimal; the silhouette score and clustering stability should be considered when discussing cluster quality.
