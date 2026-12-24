-- ============================================================================
-- Phase 3: Customer Churn SQL Analytics (PostgreSQL)
-- Database: churn_intelligence
-- Table:    customers
-- ============================================================================

-- 1. Total customer count
-- Business purpose: Confirm total customer base size loaded in PostgreSQL.
SELECT COUNT(*) AS total_customers
FROM customers;


-- 2. Total churned vs retained customers
-- Business purpose: See the raw count of customers who left vs stayed.
SELECT
    CASE WHEN exited = 1 THEN 'Churned' ELSE 'Retained' END AS customer_status,
    COUNT(*) AS customer_count
FROM customers
GROUP BY exited
ORDER BY exited;


-- 3. Overall churn rate (%)
-- Business purpose: Establish the bank's baseline churn KPI.
SELECT
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers;


-- 4. Churn rate by geography
-- Business purpose: Identify which country markets experience the highest churn.
SELECT
    geography,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY geography
ORDER BY churn_rate_pct DESC;


-- 5. Churn rate by gender
-- Business purpose: Measure demographic differences in customer churn.
SELECT
    gender,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY gender
ORDER BY churn_rate_pct DESC;


-- 6. Churn rate by age group
-- Business purpose: Pinpoint life-stage age brackets with elevated churn risk.
SELECT
    CASE
        WHEN age < 30 THEN '18-29'
        WHEN age BETWEEN 30 AND 39 THEN '30-39'
        WHEN age BETWEEN 40 AND 49 THEN '40-49'
        WHEN age BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY age_group
ORDER BY age_group;


-- 7. Churn rate by number of products
-- Business purpose: Check whether holding more bank products lowers or raises churn.
SELECT
    num_of_products,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY num_of_products
ORDER BY num_of_products;


-- 8. Churn rate by active membership
-- Business purpose: Quantify how strongly customer engagement relates to retention.
SELECT
    CASE WHEN is_active_member = 1 THEN 'Active' ELSE 'Inactive' END AS membership_status,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY is_active_member
ORDER BY churn_rate_pct DESC;


-- 9. Average customer balance (overall, churned vs retained)
-- Business purpose: Understand whether the bank is losing higher-balance deposits.
SELECT
    CASE WHEN exited = 1 THEN 'Churned' ELSE 'Retained' END AS customer_status,
    COUNT(*) AS total_customers,
    ROUND(AVG(balance), 2) AS avg_balance,
    ROUND(SUM(balance), 2) AS total_balance
FROM customers
GROUP BY exited
ORDER BY exited;


-- 10. Average balance and zero-balance count by geography
-- Business purpose: Check regional balance differences (verifying Phase 2's Germany finding).
SELECT
    geography,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN balance = 0 THEN 1 ELSE 0 END) AS zero_balance_customers,
    ROUND(100.0 * SUM(CASE WHEN balance = 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS zero_balance_pct,
    ROUND(AVG(balance), 2) AS avg_balance
FROM customers
GROUP BY geography
ORDER BY avg_balance DESC;


-- 11. Customer distribution and churn rate by tenure
-- Business purpose: Check if new or long-term customers churn differently.
SELECT
    tenure,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY tenure
ORDER BY tenure;


-- 12. Churn rate by credit score band
-- Business purpose: Test whether lower credit scores correlate with higher churn.
SELECT
    CASE
        WHEN credit_score < 500 THEN '<500'
        WHEN credit_score BETWEEN 500 AND 599 THEN '500-599'
        WHEN credit_score BETWEEN 600 AND 699 THEN '600-699'
        WHEN credit_score BETWEEN 700 AND 799 THEN '700-799'
        ELSE '800+'
    END AS credit_band,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY credit_band
ORDER BY credit_band;


-- 13. High-risk segment profile: Country + Active Status + Age 40+
-- Business purpose: Spot combined segments where retention teams should focus first.
SELECT
    geography,
    CASE WHEN is_active_member = 1 THEN 'Active' ELSE 'Inactive' END AS membership_status,
    CASE WHEN age >= 40 THEN 'Age 40+' ELSE 'Age <40' END AS age_bracket,
    COUNT(*) AS total_customers,
    SUM(exited) AS churned_customers,
    ROUND(100.0 * SUM(exited) / COUNT(*), 2) AS churn_rate_pct
FROM customers
GROUP BY geography, is_active_member, age_bracket
ORDER BY churn_rate_pct DESC;


-- 14. Top 10 highest-balance churned customers with 3+ products or inactive status
-- Business purpose: Surface concrete high-value churn cases for retention investigation.
SELECT
    customer_id,
    geography,
    gender,
    age,
    balance,
    num_of_products,
    is_active_member,
    credit_score
FROM customers
WHERE exited = 1
  AND balance > 100000
  AND (num_of_products >= 3 OR is_active_member = 0)
ORDER BY balance DESC
LIMIT 10;
