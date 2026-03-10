-- ============================================
-- PROJECT : SaaS Churn & Product Analytics
-- FILE    : 03_exploratory.sql
-- AUTHOR  : Om Naik, Murali Manohara, Kavya Radheshwar, Bhuvana S
-- DATE    : 2025
-- DESC    : Exploratory analysis queries
--           Understanding data distributions
--           and basic business patterns
-- ============================================

USE saas_churn_db;

-- ----------------------------------------------------------------------------------------------

-- Business Question:
-- "How many new customers signed up each month? Is our business growing?"

-- ============================================
-- QUERY 1: Monthly user signups
-- Why    : Understanding growth trajectory
--          is the first thing any business
--          wants to know!
-- ============================================

SELECT
    DATE_FORMAT(signup_date, '%Y-%m') AS signup_month,
    COUNT(*) AS new_signups,
    SUM(COUNT(*))OVER( ORDER BY DATE_FORMAT(signup_date, '%Y-%m')) AS cumulative_users
FROM users
GROUP BY DATE_FORMAT(signup_date, '%Y-%m')
ORDER BY signup_month;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Steady growth of 390-453 signups/month
-- Best month  : July 2024     → 453 signups
-- Worst month : November 2023 → 395 signups
-- Hit 5,000 users  : January 2024
-- Hit 10,000 users : December 2024
-- Doubled user base in exactly 12 months!
-- Conclusion: Healthy, stable user growth ✅
-- ============================================

-- ----------------------------------------------------------------------------------------------

-- Business Question:
-- "What type of companies are our customers? SMB, Mid-Market or Enterprise?"

-- ============================================
-- QUERY 2: Customer distribution by
--          company size
-- Why    : Helps understand who our
--          core customer is and which
--          segment to focus sales on!
-- ============================================

SELECT
    company_size,
    COUNT(*) AS total_customers,
    ROUND(COUNT(*) * 100.0 /  SUM(COUNT(*)) OVER(), 1) AS percentage -- over() will calculate all rows
FROM users
GROUP BY company_size
ORDER BY total_customers DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- SMB        → 6,043 customers → 60.4%
-- Mid-Market → 2,995 customers → 30.0%
-- Enterprise →   962 customers →  9.6%
--
-- KEY INSIGHTS:
-- 1. SMB is our largest customer segment
--    at 60% — typical for early stage SaaS
--    products with lower price points
--
-- 2. Mid-Market at 30% shows we are
--    successfully moving upmarket
--    beyond just small businesses
--
-- 3. Enterprise at 9.6% is small but
--    MOST VALUABLE segment —
--    they pay Rs.7,999/month vs
--    Rs.499 for SMB customers!
--
-- 4. Distribution perfectly matches
--    our target market strategy:
--    60% / 30% / 10% split ✅
--
-- BUSINESS RECOMMENDATION:
-- Focus retention efforts on Enterprise
-- segment — losing ONE enterprise customer
-- = losing 16 SMB customers worth of revenue!
-- ============================================

-- ----------------------------------------------------------------------------------------------

-- Business Question:

-- "Which channel brings in the most customers? Where should we invest our marketing budget?"

-- ============================================
-- QUERY 3: Customer acquisition by channel
-- Why    : Understanding which channels
--          bring most customers helps
--          allocate marketing budget
--          more effectively!
-- ============================================

SELECT
    acquisition_channel,
    COUNT(*) AS total_customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS percentage,
    SUM(COUNT(*)) OVER (ORDER BY COUNT(*) DESC) AS running_total
FROM users
GROUP BY acquisition_channel
ORDER BY total_customers DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- organic  → 3,403 → 34.0% ← #1 channel
-- paid     → 3,048 → 30.5% ← #2 channel
-- referral → 2,076 → 20.8% ← #3 channel
-- direct   → 1,473 → 14.7% ← #4 channel
--
-- KEY INSIGHTS:
-- 1. Organic is #1 — product quality
--    drives word of mouth growth
--
-- 2. Top 2 channels bring 64.5%
--    of all customers combined
--
-- 3. Referral at 20.8% is strong —
--    these users typically retain best
--
-- 4. Direct at 14.7%
--    Users who typed URL directly
--    Usually brand-aware customers
--
-- BUSINESS RECOMMENDATION:
-- Invest more in referral program —
-- referral users cost less to acquire
-- AND retain longer than paid users!
-- ============================================

-- ----------------------------------------------------------------------------------------------


-- Business Question:

-- "Which plans are most popular? Where is our revenue concentrated?"

-- ============================================
-- QUERY 4: Subscription plan distribution
-- Why    : Understanding plan mix helps
--          identify upsell opportunities
--          and revenue concentration risk!
-- ============================================

SELECT
    s.plan_type,
    COUNT(*) AS total_subscriptions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS percentage,
    SUM(s.mrr_amount) AS total_mrr,
    ROUND(AVG(s.mrr_amount), 0) AS avg_mrr
FROM subscriptions AS s
WHERE s.status = 'active'
GROUP BY s.plan_type
ORDER BY total_mrr DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- enterprise →   602 subs →  8.9% → Rs.48,15,398 MRR
-- pro        → 1,773 subs → 26.2% → Rs.35,44,227 MRR
-- starter    → 2,276 subs → 33.7% → Rs.11,35,724 MRR
-- trial      → 1,071 subs → 15.8% → Rs.0
-- free       → 1,036 subs → 15.3% → Rs.0
--
-- KEY INSIGHTS:
-- 1. Enterprise paradox — only 8.9% of
--    customers generate 50.7% of revenue!
--
-- 2. Top 2 plans (enterprise + pro)
--    generate 88% of total MRR combined
--    → High revenue concentration risk!
--
-- 3. 31.1% of active users pay nothing
--    (free + trial) → massive upsell
--    opportunity worth pursuing!
--
-- 4. Total Active MRR = Rs.94,95,349
--
-- BUSINESS RECOMMENDATION:
-- 1. Protect enterprise customers at all costs
--    → Losing 1 enterprise = losing 16 SMBs!
-- 2. Build upsell campaign for 2,107
--    free/trial users → convert to starter!
-- ============================================

-- ----------------------------------------------------------------------------------------------


-- Business Question:

-- "Which plan has the highest churn rate? Where are we losing customers most?"

-- ============================================
-- QUERY 5: Churn rate by plan type
-- Why    : Identifying which plans churn
--          most helps focus retention
--          efforts where they matter most!
-- ============================================

SELECT
    plan_type,
    COUNT(*) AS total_subs,
    
    SUM(CASE WHEN status = 'churned' THEN 1 ELSE 0 END) AS churned,
    
    SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) AS active,
    
    ROUND( SUM(CASE WHEN status = 'churned' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS churn_rate_pct
FROM subscriptions
WHERE plan_type NOT IN ('free')
GROUP BY plan_type
ORDER BY churn_rate_pct DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- trial      → 40.5% churn ← Most at risk
-- starter    → 35.7% churn
-- pro        → 20.4% churn
-- enterprise →  9.3% churn ← Most loyal
--
-- KEY INSIGHTS:
-- 1. Perfect churn ladder — higher plan
--    = lower churn rate every time!
--    Shows product value increases
--    with plan tier ✅
--
-- 2. Trial churn at 40.5% is alarming
--    → 728 users tried and left
--    → Onboarding needs improvement!
--
-- 3. Enterprise at 9.3% is rock solid
--    → Only 62 customers lost
--    → High switching cost keeps them!
--
-- 4. Starter has highest ABSOLUTE churn
--    → 1,262 customers lost
--    → Most urgent retention priority!
--
-- BUSINESS RECOMMENDATION:
-- 1. Fix trial onboarding experience
--    → Reduce 40.5% trial churn
-- 2. Build starter → pro upsell campaign
--    → Moving starter to pro cuts
--      churn from 35.7% to 20.4%!
-- ============================================
-- ---------------------------------------------------------------------------------------------------------------------


-- Business Question:

-- "Which industries do our customers come from? Where should sales focus prospecting?"


-- ============================================
-- QUERY 6: Customer distribution by industry
-- Why    : Knowing which industries we
--          serve most helps sales team
--          target the right prospects!
-- ============================================

SELECT
    industry,
    COUNT(*) AS total_customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS percentage,
    SUM(CASE WHEN company_size = 'Enterprise' THEN 1 ELSE 0 END) AS enterprise_count
FROM users
GROUP BY industry
ORDER BY total_customers DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Marketing  → 1,304 customers → 13.0%
-- Education  → 1,270 customers → 12.7%
-- Healthcare → 1,268 customers → 12.7%
-- Logistics  → 1,263 customers → 12.6% → 137 enterprise!
-- SaaS       → 1,258 customers → 12.6%
-- E-Commerce → 1,241 customers → 12.4%
-- HR Tech    → 1,233 customers → 12.3%
-- FinTech    → 1,163 customers → 11.6% → 128 enterprise!
--
-- KEY INSIGHTS:
-- 1. Very even distribution across all
--    industries — healthy diversification!
--    No single industry dependency risk
--
-- 2. Logistics has most enterprise customers
--    (137) despite being 4th in total
--    → High value segment to prioritize!
--
-- 3. FinTech has fewest total customers
--    but second highest enterprise count
--    → Quality over quantity segment!
--
-- BUSINESS RECOMMENDATION:
-- Sales team should prioritize Logistics
-- and FinTech for enterprise prospecting
-- → Highest enterprise conversion rate!
-- ============================================

-- ------------------------------------------------------------------------------------------------------------------


-- Business Question:


-- "How are users interacting with our product? What do they do most?"


-- ============================================
-- QUERY 7: Product usage by event type
-- Why    : Understanding HOW users engage
--          with product reveals what they
--          value most — and what's ignored!
-- ============================================

SELECT
    event_type,
    COUNT(*) AS total_events,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) AS percentage,
    ROUND(AVG(session_duration), 1) AS avg_session_mins,
    COUNT(DISTINCT user_id) AS unique_users
FROM events
GROUP BY event_type
ORDER BY total_events DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- feature_used   → 196,256 → 33.8% → 6,204 users
-- login          → 157,527 → 27.1% → 6,200 users
-- api_call       →  85,403 → 14.7% → 2,766 users
-- export         →  57,822 → 10.0% → 5,896 users
-- invite_sent    →  55,133 →  9.5% → 5,914 users
-- support_ticket →  28,914 →  5.0% → 5,420 users
--
-- KEY INSIGHTS:
-- 1. Feature usage is #1 event type
--    → Users actively engage with product
--
-- 2. API users spend 39.1 mins/session
--    → Highest engagement metric!
--    → Power users = lowest churn risk
--
-- 3. 5,914 users sent invites
--    → Strong collaboration adoption
--    → Collaborative users retain better
--
-- 4. Support tickets only 5% of events
--    → Product is intuitive ✅
--
-- BUSINESS RECOMMENDATION:
-- 1. Identify and nurture API users —
--    they are your most engaged segment!
-- 2. Encourage invite_sent behavior —
--    collaborative users churn less!
-- ============================================
