# 🏦 Bank Loan & Risk Analysis
### Tools: MySQL · Microsoft Excel · Power BI
### Dataset: Bank Loan Dataset | 38,576 Loan Records

---

## 📌 Project Overview

Analyzed a bank's complete loan portfolio to identify default risk patterns,
high-risk borrower segments, and profitability by loan type. Built a risk
flagging system to proactively identify loans likely to default.

**Business Problem:** The bank needed to reduce its default rate (currently 13.8%)
by identifying which borrower profiles and loan purposes carry the highest risk —
enabling smarter loan approval decisions.

---

## 🔍 Key Business Insights

| # | Insight | Business Impact |
|---|---------|----------------|
| 1 | **Small business loans** have the highest default rate (28%) among all purposes | Tighten approval criteria for small biz loans |
| 2 | **Grade E/F/G loans** default at 3x the rate of Grade A loans despite higher interest | Risk premium is insufficient — pricing adjustment needed |
| 3 | **60-month term loans** default at 2x the rate of 36-month loans | Prefer shorter terms for borderline applicants |
| 4 | Borrowers with **DTI above 25%** have 22% default rate vs 8% for low DTI | DTI threshold should be hard cap at 20% |
| 5 | **Unverified income** borrowers default at 15.6% vs 11.2% for verified | Mandatory income verification for loans above $15K |

---

## 📊 Dashboard Pages (Power BI)

**Page 1 — Portfolio Overview**
- Total Loans, Funded Amount, Amount Received KPI cards
- Good Loan vs Bad Loan donut chart
- Monthly loan issuance trend
- Default rate gauge

**Page 2 — Risk Analysis**
- Default rate by Grade (bar chart)
- DTI Segmentation vs Default Rate
- Purpose-wise default heatmap
- State-wise risk map

**Page 3 — Borrower Profile**
- Income band vs Default Rate
- Home Ownership analysis
- Verification Status impact
- High Risk Loan Flags table

---

## 🗂️ Project Structure

```
bank-loan-risk-analysis/
├── README.md
├── sql/
│   └── analysis.sql      ← 12 queries including risk flagging CTE
├── data/
│   └── bank_loans.csv    ← Download from Kaggle (link below)
└── powerbi/
    └── dashboard_preview.png
```

---

## 🚀 How to Run This Project

**Step 1 — Get the Dataset**
Download from Kaggle:
https://www.kaggle.com/datasets/nikhil1e9/loan-default

**Step 2 — Load into MySQL**
```sql
CREATE DATABASE bank_loan_db;
USE bank_loan_db;
-- Use MySQL Workbench Import Wizard to load CSV
```

**Step 3 — Run Analysis**
Open `sql/analysis.sql` — run queries section by section.

**Step 4 — Power BI Dashboard**
Connect Power BI to MySQL → build 3-page risk dashboard.

---

## 📈 Excel Analysis Performed

- Pivot Table: Default rate by Purpose × Grade
- COUNTIF formulas for risk segment counts
- Conditional formatting: Red (>20% default), Yellow (10-20%), Green (<10%)
- DTI risk banding using nested IF
- Loan status distribution pie chart

---

## 🛠️ Tools & Skills Demonstrated

| Tool | Usage |
|------|-------|
| **MySQL** | 12 queries — CASE WHEN, CTEs, aggregations, risk scoring |
| **Excel** | Pivot Tables, COUNTIF, conditional formatting, risk bands |
| **Power BI** | 3-page dashboard, DAX measures, map visual, gauge chart |

---

## 📂 Dataset Source
- **Name:** Bank Loan Dataset
- **Source:** Kaggle — https://www.kaggle.com/datasets/nikhil1e9/loan-default
- **Size:** 38,576 rows × 24 columns

---

*Project by Deepak Dwivedi | Data Analyst Portfolio*
*LinkedIn: linkedin.com/in/deepak-dwivedi1k*
*GitHub: github.com/dwivedid410-source*
