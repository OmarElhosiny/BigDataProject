# Impact of Gaming Habits on Students' Academic Performance

**Course:** Big Data Analytics (CSE 484 / CSE 486) — Ain Shams University & University of East London  
**Dataset:** `Data/Gaming_Academic_Performance.csv` (8,000 raw records, 14 attributes → 7,667 clean records, 13 modeling attributes)

---

## Team Members, Branches & Ownership

To work **simultaneously without merge conflicts**, every team member works on their own **Git branch**, edits their own **R script**, saves outputs into their own **`Output/<Name>_*/` subfolder**, and writes their report draft in their own **`Docs/` file**:

| Member | Git Branch | R Script | Output Folder | Documentation File (Deliverable Sections) |
|---|---|---|---|---|
| **Omar** | `omar` | `R/Preprocessing.R` | `Output/Omar_preprocessing/` | `Docs/01_omar_definition_preprocessing.md` *(a, b, c, e)* |
| **Reem** | `reem` | `R/02_eda_univariate_reem.R` | `Output/Reem_EDA/` | `Docs/02_reem_eda_univariate.md` *(d - Part 1)* |
| **Youssef** | `youssef` | `R/03_eda_hypothesis_youssef.R` | `Output/Youssef_Hypothesis/` | `Docs/03_youssef_eda_hypothesis.md` *(d - Part 2, f)* |
| **Mark** | `mark` | `R/04_regression_mark.R` | `Output/Mark_Regression/` | `Docs/04_mark_regression.md` *(g, h, i - Regression)* |
| **Ahmed** | `ahmed` | `R/05_classification_kmeans_ahmed.R` | `Output/Ahmed_Classification/` | `Docs/05_ahmed_classification_findings.md` *(h, i - Tree/K-Means, j)* |

---

## Getting Started (For All Team Members)

### 1. Clone the Repository & Switch to Your Branch
Open Terminal / Git Bash and run:

```bash
git clone https://github.com/OmarElhosiny/BigDataProject.git
cd BigDataProject

# Switch to your personal branch (replace <your-name> with omar, reem, youssef, mark, or ahmed):
git checkout <your-name>
```

### 2. Open in RStudio & Install Required Packages
Double-click **`BigDataProject.Rproj`** to open the project in RStudio, then run once in the R Console:

```r
install.packages(c("dplyr", "readr", "ggplot2", "corrplot", "rpart", "rpart.plot", "caret"))
```

### 3. Load the Cleaned Dataset
Omar's cleaned dataset is already generated in `Output/Omar_preprocessing/`:
- **`Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds`** *(Recommended in R — preserves factor types and `Low -> Medium -> High` ordering for `stress_level`)*
- **`Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.csv`** *(CSV deliverable)*

```r
df <- readRDS("Output/Omar_preprocessing/Gaming_Academic_Performance_cleaned.rds")
```

> **Important for Mark & Ahmed:** Both `R/04_regression_mark.R` and `R/05_classification_kmeans_ahmed.R` are pre-configured with `set.seed(42)` and an identical 80/20 train/test split (`6,133` train / `1,534` test rows) so your model results can be directly compared.

---

## Daily Git Workflow (Zero Conflicts)

1. **Pull latest updates from `main` before starting work:**
   ```bash
   git checkout <your-name>
   git pull origin main
   ```
2. **Edit only your assigned R script, `Docs/` file, and `Output/<Name>_*/` folder.**
3. **Save, commit, and push your changes to your branch:**
   ```bash
   git add .
   git commit -m "Describe what you added"
   git push origin <your-name>
   ```
4. **Merge into `main`:** Open a Pull Request on GitHub from `<your-name>` → `main` when a milestone is ready.
