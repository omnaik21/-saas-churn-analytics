-- ============================================
-- PROJECT : SaaS Churn & Product Analytics
-- FILE    : 02_data_cleaning.sql
-- AUTHOR  : Om Naik, Murali Manohara, Kavya Radheshwar, Bhuvana S
-- DATE    : 2025
-- DESC    : Data quality checks and cleaning
--           queries before analysis begins
-- ============================================

USE saas_churn_db;

-- -- "Is our data complete? Any missing values?"

-- ============================================

-- QUERY 1: Check NULL values in users table
-- Why    : Dirty data = wrong insights
--          Always check quality first!
-- ============================================

SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN company_name IS NULL 
             THEN 1 ELSE 0 END) AS null_company_name,
    SUM(CASE WHEN industry IS NULL 
             THEN 1 ELSE 0 END) AS null_industry,
    SUM(CASE WHEN country IS NULL 
             THEN 1 ELSE 0 END) AS null_country,
    SUM(CASE WHEN signup_date IS NULL 
             THEN 1 ELSE 0 END) AS null_signup_date,
    SUM(CASE WHEN acquisition_channel IS NULL 
             THEN 1 ELSE 0 END) AS null_channel,
    SUM(CASE WHEN company_size IS NULL 
             THEN 1 ELSE 0 END) AS null_company_size,
    SUM(CASE WHEN account_manager IS NULL
             THEN 1 ELSE 0 END) AS null_account_manager,
    SUM(CASE WHEN created_at IS NULL
             THEN 1 ELSE 0 END) AS null_created_at
FROM users;

-- ======================================================
-- RESULTS & INTERPRETATION
-- ======================================================

-- There is no null value


-- ------------------------------------------------------------------------------------
-- ============================================
-- QUERY 2: NULL check on subscriptions table
-- Why    : churn_reason and plan_end_date
--          should have NULLs for active users
--          Let's verify the counts are correct!
-- ============================================

SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN plan_type IS NULL
             THEN 1 ELSE 0 END) AS null_plan_type,
    SUM(CASE WHEN mrr_amount IS NULL
             THEN 1 ELSE 0 END) AS null_mrr,
    SUM(CASE WHEN plan_start_date IS NULL
             THEN 1 ELSE 0 END) AS null_start_date,
    SUM(CASE WHEN plan_end_date IS NULL
             THEN 1 ELSE 0 END) AS null_end_date,
    SUM(CASE WHEN status IS NULL
             THEN 1 ELSE 0 END) AS null_status,
    SUM(CASE WHEN churn_reason IS NULL
             THEN 1 ELSE 0 END) AS null_churn_reason,
    SUM(CASE WHEN upgraded_from IS NULL
             THEN 1 ELSE 0 END) AS null_upgraded_from
FROM subscriptions;

-- ======================================================
-- RESULTS & INTERPRETATION
-- ======================================================
-- total_rows        = 20,000  ✅ All rows loaded
-- null_plan_type    = 0       ✅ Every sub has a plan
-- null_mrr          = 0       ✅ Every sub has amount
-- null_start_date   = 0       ✅ Every sub has start
-- null_end_date     = 6,758   ✅ EXPECTED — these are
--                               currently active users
--                               NULL = no end date yet
-- null_status       = 0       ✅ Every sub has status
-- null_churn_reason = 16,758  ✅ EXPECTED — users who
--                               never churned have
--                               no churn reason
-- null_upgraded_from= 10,000  ✅ EXPECTED — one free
--                               plan row per user
--                               has no previous plan
-- ========================================================
-- ----------------------------------------------------------------------------------

-- ============================================
-- QUERY 3: NULL check on payments table
-- Why    : Verify all billing records are
--          complete — no missing invoices
--          or payment statuses
-- ============================================

SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN payment_date IS NULL
             THEN 1 ELSE 0 END) AS null_payment_date,
    SUM(CASE WHEN amount IS NULL
             THEN 1 ELSE 0 END) AS null_amount,
    SUM(CASE WHEN payment_status IS NULL
             THEN 1 ELSE 0 END) AS null_status,
    SUM(CASE WHEN invoice_id IS NULL
             THEN 1 ELSE 0 END) AS null_invoice_id
FROM payments;
-- ======================================================
-- RESULTS & INTERPRETATION
-- ======================================================

-- There is no null value

-- ----------------------------------------------------------------------------------

-- ============================================
-- QUERY 4: NULL check on events table
-- Why    : Verify all activity logs are
--          complete. feature_name SHOULD
--          have NULLs — only feature_used
--          events have a feature name!
-- ============================================

SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN event_date IS NULL
             THEN 1 ELSE 0 END) AS null_event_date,
    SUM(CASE WHEN event_type IS NULL
             THEN 1 ELSE 0 END) AS null_event_type,
    SUM(CASE WHEN feature_name IS NULL
             THEN 1 ELSE 0 END) AS null_feature_name,
    SUM(CASE WHEN session_duration IS NULL
             THEN 1 ELSE 0 END) AS null_session_duration
FROM events;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- total_rows            = 581,055  ✅ All loaded
-- null_event_date       = 0        ✅ Complete
-- null_event_type       = 0        ✅ Complete
-- null_feature_name     = 384,799  ✅ EXPECTED!
--                         Only feature_used events
--                         have a feature name.
--                         login, api_call, export,
--                         support_ticket, invite_sent
--                         all have NULL here — correct!
--                         581,055 - 196,256 = 384,799
-- null_session_duration = 0        ✅ Complete
-- ============================================

-- ---------------------------------------------------------------------------------

-- ============================================
-- QUERY 5: Duplicate check on users table
-- Why    : Duplicate users would inflate
--          all our analysis metrics!
--          One company = exactly one row
-- ============================================

SELECT
    company_name,
    COUNT(*) AS occurrences
FROM users
GROUP BY company_name
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

-- ============================================
-- QUERY 5b: Investigate suspected duplicates
-- Why    : Same company name ≠ duplicate!
--          Two "Smith Inc" in different
--          countries are different companies!
-- ============================================

SELECT
    company_name,
    industry,
    country,
    company_size,
    signup_date,
    COUNT(*) AS occurrences
FROM users
GROUP BY
    company_name,
    industry,
    country,
    company_size,
    signup_date
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Query 5  showed same company names
-- appearing multiple times — looked like
-- duplicates at first glance!
--
-- Query 5b revealed these are actually
-- DIFFERENT companies that share a name
-- but operate in different countries
-- and industries.
--
-- Example: "Smith Inc" appears 18 times
-- but each row has unique country +
-- industry + signup_date combination.
--
-- Conclusion: ZERO real duplicates ✅
-- No data cleaning action required!
-- ============================================

-- ---------------------------------------------------------------------------------

-- ============================================
-- QUERY 6: Date range validation
-- Why    : Wrong dates break time series
--          analysis completely!
--          Signup dates must be between
--          Jan 2023 and Dec 2024 only
-- ============================================

SELECT
    'users' AS table_name,
    MIN(signup_date) AS earliest_date,
    MAX(signup_date) AS latest_date,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN signup_date < '2023-01-01'
             THEN 1 ELSE 0 END) AS before_launch,
    SUM(CASE WHEN signup_date > '2024-12-31'
             THEN 1 ELSE 0 END) AS future_dates
FROM users

UNION ALL

SELECT
    'subscriptions' AS table_name,
    MIN(plan_start_date) AS earliest_date,
    MAX(plan_start_date) AS latest_date,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN plan_start_date < '2023-01-01'
             THEN 1 ELSE 0 END) AS before_launch,
    SUM(CASE WHEN plan_start_date > '2025-12-31'
             THEN 1 ELSE 0 END) AS future_dates
FROM subscriptions

UNION ALL

SELECT
    'payments' AS table_name,
    MIN(payment_date) AS earliest_date,
    MAX(payment_date) AS latest_date,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN payment_date < '2023-01-01'
             THEN 1 ELSE 0 END) AS before_launch,
    SUM(CASE WHEN payment_date > '2024-12-31'
             THEN 1 ELSE 0 END) AS future_dates
FROM payments

UNION ALL

SELECT
    'events' AS table_name,
    MIN(event_date) AS earliest_date,
    MAX(event_date) AS latest_date,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN event_date < '2023-01-01'
             THEN 1 ELSE 0 END) AS before_launch,
    SUM(CASE WHEN event_date > '2024-12-31'
             THEN 1 ELSE 0 END) AS future_dates
FROM events;

-- ============================================
-- QUERY 6b: Investigate future dated records
-- Why    : Payments and events go beyond
--          2024-12-31 — is this valid or error?
-- ============================================

SELECT
    DATE_FORMAT(payment_date, '%Y-%m')  AS month,
    COUNT(*) AS payment_count
FROM payments
WHERE payment_date > '2024-12-31'
GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
ORDER BY month;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- payments future dates  = 2,379  ✅ VALID
-- events future dates    = 35,832 ✅ VALID
--
-- These are NOT errors!
-- Users who signed up late in 2024
-- have active subscriptions extending
-- into 2025 — perfectly normal!
--
-- The declining count month by month
-- shows natural churn over time:
-- 511 active in Jan 2025
-- dropping to just 4 by Dec 2025
--
-- No data cleaning action required! ✅
-- ============================================