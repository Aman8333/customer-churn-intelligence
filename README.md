# Customer Churn Prediction & Retention Intelligence

An end-to-end, portfolio-ready machine learning project that predicts bank customer churn, segments customers by churn risk, explains predictions using SHAP, generates transparent rule-based retention recommendations, and serves results through a FastAPI backend and Streamlit dashboard backed by PostgreSQL.

## Project Objective

Banks lose significant revenue when customers close their accounts. This system is designed to:

1. Analyze historical bank customer data using Python and PostgreSQL/SQL.
2. Identify key behavioral patterns associated with customer churn.
3. Predict individual customer churn probabilities using a leak-free Scikit-learn pipeline.
4. Segment customers into configurable **Low**, **Medium**, and **High** risk categories.
5. Explain global feature importance and individual customer predictions using **SHAP**.
6. Generate simple, transparent, rule-based retention recommendations.
7. Serve real-time predictions and explanations through a **FastAPI** REST API.
8. Present insights, predictions, explanations, and basic monitoring in a **Streamlit** dashboard.
9. Track ML experiments with **MLflow**, test with **Pytest**, and package with **Docker**.

## Dataset

- **Name:** Bank Customer Churn Modelling Dataset (`Churn_Modelling.csv`)
- **Source:** [Kaggle – Churn Modelling](https://www.kaggle.com/datasets/shrutimechlearn/churn-modelling)
- **Size:** ~10,000 customer records
- **Target Variable:** `Exited` (`1` = churned, `0` = retained)
- **Excluded Identifier Columns:** `RowNumber`, `CustomerId`, `Surname` (not used as predictors)

Place the downloaded CSV file at:

```text
data/raw/Churn_Modelling.csv
```

## Technology Stack

| Category | Technologies |
| --- | --- |
| **Programming Language** | Python 3.12 |
| **Data Analysis & Manipulation** | Pandas, NumPy |
| **Database & SQL** | PostgreSQL, SQL |
| **Machine Learning** | Scikit-learn (`LogisticRegression`, `DecisionTreeClassifier`, `RandomForestClassifier`, `RandomizedSearchCV`, Cross-Validation, `Pipeline`, `ColumnTransformer`) |
| **Explainable AI** | SHAP |
| **Experiment Tracking** | MLflow |
| **Backend API** | FastAPI |
| **Dashboard / Frontend** | Streamlit |
| **Data Visualization** | Matplotlib, Seaborn, Plotly |
| **Model Persistence** | Joblib |
| **Testing** | Pytest |
| **Deployment** | Docker |
| **Version Control** | Git, GitHub |

Supporting Python runtime packages: `uvicorn` (runs FastAPI), `psycopg2-binary` (PostgreSQL driver), `python-dotenv` (loads `.env` credentials), `requests` (dashboard-to-API HTTP calls), `jupyter` & `ipykernel` (notebooks).

## Project Structure

```text
.
├── data/
│   ├── raw/                  # Original Churn_Modelling.csv
│   └── processed/            # Cleaned/intermediate datasets (if needed)
├── notebooks/                # Step-by-step analysis & modeling notebooks
├── src/
│   ├── data/                 # Data loading & PostgreSQL import
│   ├── preprocessing/        # Feature selection & Scikit-learn Pipeline
│   ├── models/               # Training, tuning, evaluation & risk bucketing
│   ├── explainability/       # SHAP global & local explanation logic
│   └── recommendations/      # Rule-based retention recommendations
├── api/                      # FastAPI backend & validation schemas
├── dashboard/                # Streamlit multi-page interactive dashboard
│   └── pages/
├── models/                   # Saved ML pipeline (churn_pipeline.pkl)
├── tests/                    # Pytest unit & API tests
├── sql/                      # PostgreSQL analytics queries
├── requirements.txt
├── Dockerfile
├── .env.example
├── .gitignore
└── README.md
```

## Development Status

- [x] **Phase 1:** Project Setup (structure, environment, dependencies)
- [x] **Phase 2:** Exploratory Data Analysis (EDA)
- [ ] **Phase 3:** SQL & PostgreSQL Analytics
- [ ] **Phase 4:** Data Preprocessing Pipeline
- [ ] **Phase 5:** Model Training, Tuning & Evaluation
- [ ] **Phase 6:** Explainable AI (SHAP)
- [ ] **Phase 7:** Risk Segmentation & Retention Rules
- [ ] **Phase 8:** FastAPI Backend & PostgreSQL Logging
- [ ] **Phase 9:** Streamlit Dashboard (5 Pages)
- [ ] **Phase 10:** MLflow Experiment Tracking & Monitoring
- [ ] **Phase 11:** Pytest Testing & Docker Packaging
- [ ] **Phase 12:** Final Documentation & Resume Summary

## Local Setup (Phase 1)

```powershell
# Create a virtual environment using Python 3.12
py -3.12 -m venv .venv

# Activate the virtual environment (Windows PowerShell)
.\.venv\Scripts\Activate.ps1

# Install dependencies
python -m pip install --upgrade pip
pip install -r requirements.txt
```

Copy `.env.example` to `.env` and fill in your local PostgreSQL credentials once Phase 3 begins.
