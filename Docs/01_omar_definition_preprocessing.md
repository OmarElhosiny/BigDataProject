# Sections (a, b, c, e): Project Definition & Data Preprocessing
**Owner:** Omar

## a. Project Description
*(Draft the overview of studying how gaming habits, lifestyle, sleep, study hours, and stress impact university students' academic grades.)*

## b. Dataset and Variables Description
- **Raw Dataset:** `Gaming_Academic_Performance.csv` (`8,000` observations, `14` attributes)
- **Cleaned Dataset:** `Gaming_Academic_Performance_cleaned.csv` (`7,667` observations, `13` modeling attributes after dropping `student_id`)

| Attribute | Type | Range / Levels (Cleaned) | Description |
|---|---|---|---|
| `student_id` | Identifier | 1 – 8000 *(dropped in ML data)* | Unique identifier per student |
| `age` | Numeric | 16 – 24 years | Student age |
| `gender` | Categorical (Factor) | `Female`, `Male`, `Other` | Student gender |
| `gaming_hours` | Numeric | 0.00 – 8.00 hrs/day | Average daily hours spent gaming |
| `study_hours` | Numeric | 1.00 – 10.00 hrs/day | Average daily hours spent studying |
| `sleep_hours` | Numeric | 4.00 – 9.00 hrs/day | Average daily hours of sleep |
| `attendance` | Numeric | 60.00% – 100.00% | Class attendance percentage |
| `gaming_genre` | Categorical (Factor) | `Casual`, `FPS`, `RPG` | Primary video game genre played |
| `social_activity` | Numeric | 0.00 – 5.00 hrs/day | Daily social activity hours |
| `device_usage` | Numeric | 1.10 – 13.95 hrs/day | Total daily screen/device usage |
| `reaction_time_ms` | Numeric | 183.26 – 347.87 ms | Measured cognitive reaction time |
| `addiction_score` | Numeric | 0.00 – 23.16 | Gaming addiction severity index |
| `stress_level` | Ordered Category (Factor) | `Low`, `Medium`, `High` | Self-reported stress level |
| `grades` | Numeric (Target) | 0.00 – 100.00 | Final academic grade score |

## c. Problem Definition and Project Objectives
1. Quantify the relationship between daily gaming habits (`gaming_hours`, `addiction_score`, `gaming_genre`) and academic `grades`.
2. Statistically test hypotheses regarding gaming duration, gender, genre, and stress levels on academic performance.
3. Predict student grades using Multiple Linear Regression and classify performance tiers (`Low`, `Medium`, `High`) using Decision Trees.

## e. Applied Data Cleaning and Transformation Methods
1. **Missing & Duplicate Check:** `0` missing values, `0` duplicate rows, `0` duplicate `student_id`s.
2. **IQR Outlier Check:** `0` statistical outliers beyond $1.5 \times \text{IQR}$, demonstrating why domain-specific validation rules were essential.
3. **Domain Validation Filtering (`333` invalid rows removed → `7,667` remaining):**
   - Removed `134` records with invalid `grades > 100`.
   - Removed `107` records with impossible negative `addiction_score < 0`.
   - Removed `98` records where `gaming_hours + study_hours + sleep_hours > 24` hours/day *(accounting for 6 overlapping records across checks, 333 unique invalid records were removed)*.
4. **Transformations:**
   - Rounded `grades` (`1,671` records had >2 decimals) to 2 decimal places.
   - Removed non-predictive `student_id` and temporary validation flags.
   - Encoded `gender`, `gaming_genre`, and `stress_level` (`Low`, `Medium`, `High`) as R factors.
