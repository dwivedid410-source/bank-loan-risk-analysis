-- ============================================================
-- PROJECT: Bank Loan & Risk Analysis
-- Author : Deepak Dwivedi
-- Tools  : MySQL + Excel + Power BI
-- Dataset: Bank Loan Dataset (38,576 records)
-- ============================================================

-- ── SETUP ────────────────────────────────────────────────────
CREATE DATABASE IF NOT EXISTS bank_loan_db;
USE bank_loan_db;

CREATE TABLE IF NOT EXISTS bank_loans (
    id                      INT PRIMARY KEY,
    issue_date              DATE,
    loan_amount             DECIMAL(10,2),
    funded_amount           DECIMAL(10,2),
    int_rate                DECIMAL(5,4),
    installment             DECIMAL(10,2),
    grade                   VARCHAR(2),
    sub_grade               VARCHAR(3),
    emp_length              VARCHAR(20),
    home_ownership          VARCHAR(20),
    annual_income           DECIMAL(12,2),
    verification_status     VARCHAR(30),
    loan_status             VARCHAR(30),
    purpose                 VARCHAR(50),
    dti                     DECIMAL(6,3),
    total_payment           DECIMAL(12,2),
    term                    VARCHAR(20),
    address_state           VARCHAR(5)
);

-- NOTE: Import CSV via MySQL Workbench → Table Data Import Wizard


-- ============================================================
-- ANALYSIS 1: Overall Loan Portfolio KPIs
-- ============================================================
SELECT
    COUNT(id)                                       AS total_applications,
    ROUND(SUM(loan_amount), 2)                      AS total_funded_amount,
    ROUND(SUM(total_payment), 2)                    AS total_amount_received,
    ROUND(AVG(int_rate) * 100, 2)                   AS avg_interest_rate_pct,
    ROUND(AVG(dti) * 100, 2)                        AS avg_dti_pct,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaulted_loans,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct
FROM bank_loans;


-- ============================================================
-- ANALYSIS 2: Good Loans vs Bad Loans
-- ============================================================
SELECT
    CASE
        WHEN loan_status IN ('Fully Paid', 'Current') THEN 'Good Loan'
        ELSE 'Bad Loan (Default)'
    END                                             AS loan_category,
    COUNT(id)                                       AS total_loans,
    ROUND(COUNT(id) / (SELECT COUNT(*) FROM bank_loans) * 100, 2) AS percentage,
    ROUND(SUM(loan_amount), 2)                      AS total_funded,
    ROUND(SUM(total_payment), 2)                    AS total_received
FROM bank_loans
GROUP BY loan_category;


-- ============================================================
-- ANALYSIS 3: Default Rate by Loan Purpose
-- KEY INSIGHT: Which loan purposes default the most?
-- ============================================================
SELECT
    purpose,
    COUNT(id)                                       AS total_loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct,
    ROUND(AVG(int_rate) * 100, 2)                   AS avg_interest_rate,
    ROUND(AVG(loan_amount), 2)                      AS avg_loan_amount
FROM bank_loans
GROUP BY purpose
ORDER BY default_rate_pct DESC;


-- ============================================================
-- ANALYSIS 4: Default Rate by Grade (Risk Tier)
-- ============================================================
SELECT
    grade,
    COUNT(id)                                       AS total_loans,
    ROUND(AVG(int_rate) * 100, 2)                   AS avg_interest_rate_pct,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct,
    ROUND(SUM(loan_amount), 2)                      AS total_exposure,
    CASE
        WHEN AVG(int_rate) > 0.20 THEN '🔴 High Risk'
        WHEN AVG(int_rate) > 0.13 THEN '🟡 Medium Risk'
        ELSE '🟢 Low Risk'
    END                                             AS risk_tier
FROM bank_loans
GROUP BY grade
ORDER BY grade;


-- ============================================================
-- ANALYSIS 5: Monthly Loan Issuance Trend
-- ============================================================
SELECT
    DATE_FORMAT(issue_date, '%Y-%m')                AS month,
    COUNT(id)                                       AS loans_issued,
    ROUND(SUM(loan_amount), 2)                      AS total_funded,
    ROUND(AVG(int_rate) * 100, 2)                   AS avg_interest_rate,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults
FROM bank_loans
GROUP BY DATE_FORMAT(issue_date, '%Y-%m')
ORDER BY month;


-- ============================================================
-- ANALYSIS 6: Default Rate by Home Ownership
-- ============================================================
SELECT
    home_ownership,
    COUNT(id)                                       AS total_loans,
    ROUND(AVG(loan_amount), 2)                      AS avg_loan_amount,
    ROUND(AVG(annual_income), 2)                    AS avg_annual_income,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct
FROM bank_loans
GROUP BY home_ownership
ORDER BY default_rate_pct DESC;


-- ============================================================
-- ANALYSIS 7: Income vs Loan Amount vs Default
-- ============================================================
SELECT
    CASE
        WHEN annual_income < 40000  THEN 'Low Income (<40K)'
        WHEN annual_income < 80000  THEN 'Mid Income (40K-80K)'
        WHEN annual_income < 120000 THEN 'Upper Mid (80K-120K)'
        ELSE 'High Income (120K+)'
    END                                             AS income_band,
    COUNT(id)                                       AS total_loans,
    ROUND(AVG(loan_amount), 2)                      AS avg_loan_amount,
    ROUND(AVG(dti) * 100, 2)                        AS avg_dti_pct,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct
FROM bank_loans
GROUP BY income_band
ORDER BY default_rate_pct DESC;


-- ============================================================
-- ANALYSIS 8: Term Analysis (36 month vs 60 month)
-- ============================================================
SELECT
    term,
    COUNT(id)                                       AS total_loans,
    ROUND(SUM(loan_amount), 2)                      AS total_funded,
    ROUND(AVG(int_rate) * 100, 2)                   AS avg_interest_rate,
    ROUND(AVG(dti) * 100, 2)                        AS avg_dti,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct
FROM bank_loans
GROUP BY term;


-- ============================================================
-- ANALYSIS 9: State-wise Default Risk
-- ============================================================
SELECT
    address_state,
    COUNT(id)                                       AS total_loans,
    ROUND(SUM(loan_amount), 2)                      AS total_exposure,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct
FROM bank_loans
GROUP BY address_state
ORDER BY default_rate_pct DESC
LIMIT 15;


-- ============================================================
-- ANALYSIS 10: DTI Risk Segmentation
-- High DTI = high chance of default
-- ============================================================
SELECT
    CASE
        WHEN dti < 0.10 THEN 'Low DTI (<10%)'
        WHEN dti < 0.20 THEN 'Medium DTI (10-20%)'
        WHEN dti < 0.30 THEN 'High DTI (20-30%)'
        ELSE 'Very High DTI (30%+)'
    END                                             AS dti_segment,
    COUNT(id)                                       AS total_loans,
    ROUND(AVG(loan_amount), 2)                      AS avg_loan_amount,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct
FROM bank_loans
GROUP BY dti_segment
ORDER BY default_rate_pct DESC;


-- ============================================================
-- ANALYSIS 11: Verification Status Impact
-- ============================================================
SELECT
    verification_status,
    COUNT(id)                                       AS total_loans,
    ROUND(AVG(loan_amount), 2)                      AS avg_loan_amount,
    ROUND(AVG(int_rate) * 100, 2)                   AS avg_interest_rate,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END) AS defaults,
    ROUND(SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
          / COUNT(id) * 100, 2)                     AS default_rate_pct
FROM bank_loans
GROUP BY verification_status
ORDER BY default_rate_pct DESC;


-- ============================================================
-- ANALYSIS 12: High Risk Loan Flagging (CTE)
-- Flags loans that meet 3+ risk criteria
-- ============================================================
WITH risk_flags AS (
    SELECT
        id,
        loan_amount,
        purpose,
        grade,
        dti,
        loan_status,
        (CASE WHEN grade IN ('E','F','G')    THEN 1 ELSE 0 END) AS flag_bad_grade,
        (CASE WHEN dti > 0.25               THEN 1 ELSE 0 END) AS flag_high_dti,
        (CASE WHEN int_rate > 0.20          THEN 1 ELSE 0 END) AS flag_high_rate,
        (CASE WHEN term = ' 60 months'      THEN 1 ELSE 0 END) AS flag_long_term,
        (CASE WHEN home_ownership = 'RENT'  THEN 1 ELSE 0 END) AS flag_renter
    FROM bank_loans
)
SELECT
    id,
    loan_amount,
    purpose,
    grade,
    loan_status,
    (flag_bad_grade + flag_high_dti + flag_high_rate + flag_long_term + flag_renter) AS risk_score,
    CASE
        WHEN (flag_bad_grade + flag_high_dti + flag_high_rate + flag_long_term + flag_renter) >= 4
            THEN '🔴 Very High Risk'
        WHEN (flag_bad_grade + flag_high_dti + flag_high_rate + flag_long_term + flag_renter) = 3
            THEN '🟠 High Risk'
        WHEN (flag_bad_grade + flag_high_dti + flag_high_rate + flag_long_term + flag_renter) = 2
            THEN '🟡 Medium Risk'
        ELSE '🟢 Low Risk'
    END AS risk_category
FROM risk_flags
ORDER BY risk_score DESC
LIMIT 20;
