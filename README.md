# Facebook Ad Conversion Prediction
**Predictive Segmentation & Modeling | R | Random Forest | Naive Bayes**

---

## Overview
Built a machine learning pipeline to predict Facebook ad conversion performance across **1,143 campaigns** using classification models. The goal was to identify which ads would result in **Low, Average, or High** conversions — enabling smarter budget allocation before campaign launch.

---

## Key Results
- **Balanced Random Forest: 78.1% accuracy** (outperformed Naive Bayes on rare high-conversion ads)
- **Top conversion drivers identified:** Impressions, Spend, and Clicks
- **Real-world application:** Model can score new ad campaigns before launch to reduce wasted spend

---

## Problem Statement
Marketing teams often waste budget on ads predicted to underperform. This project addresses that by building a predictive model that classifies ad campaigns into conversion tiers — enabling data-driven budget decisions **before** spending occurs.

---

## Dataset
- **Source:** Facebook Ad Campaign dataset
- **Size:** 1,143 campaigns, 11 variables
- **Target variable:** Approved_Conversion (categorized as Low ≤2, Average <10, High ≥10)

---

## Methodology

### 1. Data Preparation
- Removed ID columns to prevent data leakage
- Created categorical target variable (Low / Average / High conversion)
- Converted demographics (age, gender) to factors
- Train/Test split: 65% / 35%

### 2. Models Built
| Model | Accuracy | Notes |
|-------|----------|-------|
| Naive Bayes | Baseline | Strong on majority class, weak on rare high-conversion ads |
| Balanced Random Forest | **78.1%** | Corrected class imbalance using balanced sampling |

### 3. Class Imbalance Handling
Used balanced sampling in Random Forest (`sampsize`) to ensure the model learned from rare high-conversion campaigns — a critical fix for real-world marketing data.

---

## Key Findings
- **Impressions, Spend, and Clicks** are the strongest predictors of conversion level
- Standard models (Naive Bayes) overpredict the majority class — balanced sampling is essential
- The model can predict the conversion tier of a **new, unseen ad campaign** before launch

---

## Business Recommendation
> Deploy AI-driven campaign scoring pre-launch to flag low-conversion predictions early, enabling reallocation of budget toward higher-performing ad configurations.

---

## Tech Stack
```
Language:  R
Libraries: randomForest, e1071, cluster, mclust, gplots, RColorBrewer
Models:    Naive Bayes, Balanced Random Forest (ntree=3000)
```

---

## Files
| File | Description |
|------|-------------|
| `MRE_Final_Project_Code_Vedha_Tanushre.R` | Complete R script |
| `MRE_PROJECT_Vedha_Tanushre.pptx` | Presentation deck |

---

## Author
**Tanushre Kasandra Thirumal Rao**  
MS Marketing Analytics | Illinois Institute of Technology  
[LinkedIn](https://www.linkedin.com/in/tanushrekt) | tanushrekt1109@gmail.com
