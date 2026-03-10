-- ============================================
-- PROJECT : SaaS Churn & Product Analytics
-- FILE    : 04_kpi_queries.sql
-- AUTHOR  : Om Naik, Murali Manohara, Kavya Radheshwar, Bhuvana S
-- DATE    : 2025
-- DESC    : Key Performance Indicator queries
--           Metrics that CEOs and VPs track
--           every single week!
-- ============================================

USE saas_churn_db;

-- ----------------------------------------------------------------------------------------------

-- Business Question:


-- "How much predictable revenue do we generate every month? Is it growing?"


-- ============================================
-- QUERY 1: Monthly Recurring Revenue (MRR)
-- Why    : MRR is the single most important
--          metric for any SaaS business!
--          Investors, CEOs track this weekly
-- ============================================

SELECT
    DATE_FORMAT(plan_start_date, '%Y-%m') AS month,
    SUM(mrr_amount) AS new_mrr,
    COUNT(*) AS new_subscriptions,
    ROUND(AVG(mrr_amount), 0) AS avg_deal_size
FROM subscriptions
WHERE status IN ('active', 'churned') AND mrr_amount  > 0 AND plan_start_date BETWEEN '2023-01-01' AND '2024-12-31'
GROUP BY DATE_FORMAT(plan_start_date, '%Y-%m')
ORDER BY month;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Jan 2023  → Rs.15,493   (soft launch - 7 subs)
-- Feb 2023  → Rs.4,57,242 (real launch - 258 subs)
-- Jul 2023  → Rs.5,56,717 (best MRR month!)
-- Nov 2024  → Rs.5,32,744 (best avg deal size)
--
-- KEY INSIGHTS:
-- 1. January 2023 was soft launch
--    Real growth started February 2023
--
-- 2. Best month: July 2023
--    Rs.5,56,717 MRR → 283 subscriptions
--
-- 3. Average deal size Rs.1,474 - Rs.2,213
--    Fluctuates based on monthly plan mix
--
-- 4. Consistent Rs.3,86,000+ every month
--    after launch → stable SaaS business!
--
-- BUSINESS RECOMMENDATION:
-- Investigate what drove July 2023 peak
-- → Replicate that growth strategy!
-- ============================================

-- --------------------------------------------------------------------------------------------------


-- Business Question:


-- "Which channel brings highest VALUE customers? Not just most customers — but most revenue?"


-- ============================================
-- QUERY 2: Revenue by acquisition channel
-- Why    : Volume ≠ Value!
--          Organic might bring most users
--          but paid might bring bigger deals!
--          This query reveals true ROI
--          of each marketing channel
-- ============================================

SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS total_customers,
    SUM(s.mrr_amount) AS total_mrr,
    ROUND(AVG(s.mrr_amount), 0) AS avg_mrr_per_customer,
    ROUND(SUM(s.mrr_amount) * 100.0 / SUM(SUM(s.mrr_amount)) OVER(), 1) AS revenue_percentage
FROM users AS u
JOIN subscriptions AS s
    ON u.user_id = s.user_id
WHERE s.mrr_amount > 0
AND   s.status IN ('active', 'churned')
GROUP BY u.acquisition_channel
ORDER BY total_mrr DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- organic  → 2,194 customers → Rs.38,30,806 → avg Rs.1,746
-- paid     → 1,990 customers → Rs.36,43,510 → avg Rs.1,831
-- referral → 1,326 customers → Rs.24,03,174 → avg Rs.1,812
-- direct   →   920 customers → Rs.16,53,080 → avg Rs.1,797
--
-- KEY INSIGHTS:
-- 1. Revenue rank = Customer rank
--    No surprises in channel ordering
--    Bigger channel = bigger revenue ✅
--
-- 2. BUT avg MRR tells different story!
--    Paid channel has HIGHEST avg MRR
--    at Rs.1,831 vs organic Rs.1,746
--    → Paid ads attract bigger companies!
--
-- 3. Referral avg MRR = Rs.1,812
--    Almost as high as paid!
--    → Referral brings quality customers
--      at ZERO acquisition cost! 🏆
--
-- BUSINESS RECOMMENDATION:
-- Invest more in referral program!
-- → Rs.1,812 avg MRR (almost = paid)
-- → Zero acquisition cost vs paid ads
-- → Best ROI channel in the business!
-- ============================================

-- --------------------------------------------------------------------------------------------------


-- Business Question:


-- "How much revenue does each customer segment generate on average?"


-- ============================================
-- QUERY 3: ARPU by company size
-- Why    : ARPU tells us which customer
--          segment is most valuable!
--          Helps prioritize sales efforts
--          and set pricing strategy
-- ============================================

SELECT
    u.company_size,
    COUNT(DISTINCT u.user_id) AS total_customers,
    ROUND(SUM(s.mrr_amount) / COUNT(DISTINCT u.user_id), 0) AS arpu,
    SUM(s.mrr_amount) AS total_mrr,
    MAX(s.mrr_amount) AS highest_mrr,
    MIN(s.mrr_amount) AS lowest_mrr
FROM users AS u
JOIN subscriptions AS s
    ON u.user_id   = s.user_id
WHERE s.mrr_amount > 0
AND   s.status    IN ('active', 'churned')
GROUP BY u.company_size
ORDER BY arpu DESC;


-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Enterprise → 962 customers  → ARPU Rs.6,140
-- Mid-Market → 2,995 customers→ ARPU Rs.1,466
-- SMB        → 2,473 customers→ ARPU Rs.499
--
-- KEY INSIGHTS:
-- 1. Enterprise ARPU is 12x SMB!
--    One enterprise = 12.3 SMB customers
--    in monthly revenue terms
--
-- 2. Enterprise size companies on pro plan
--    Min MRR = Rs.1,999 (not Rs.7,999)
--    → Upsell opportunity exists!
--
-- 3. SMB locked at Rs.499 starter plan
--    Max = Min = Rs.499
--    → Clear price ceiling for SMB segment
--
-- 4. Enterprise generates 4.7x more revenue
--    than SMB despite having 2.5x fewer
--    customers!
--
-- BUSINESS RECOMMENDATION:
-- 1. Upsell enterprise SIZE companies
--    from pro plan to enterprise plan
--    → Potential Rs.6,000 MRR gain per
--      customer converted!
-- 2. Accept SMB ceiling at Rs.499 —
--    focus SMB strategy on volume
--    not upsell! 
-- ============================================

-- --------------------------------------------------------------------------------------------------


-- Business Question:


-- "Is our churn getting better or worse month over month?"


-- ============================================
-- QUERY 4: Monthly churn rate trend
-- Why    : A single churn rate number
--          hides the trend!
--          We need to know if churn is
--          improving or getting worse
--          over time! Trend > Snapshot!
-- ============================================

SELECT
    DATE_FORMAT(plan_end_date, '%Y-%m') AS churn_month,
    COUNT(*) AS churned_customers,
    SUM(mrr_amount) AS churned_mrr,
    ROUND(AVG(mrr_amount), 0) AS avg_churned_mrr
FROM subscriptions
WHERE status = 'churned'
AND plan_end_date BETWEEN '2023-01-01' AND '2024-12-31'
GROUP BY DATE_FORMAT(plan_end_date, '%Y-%m')
ORDER BY churn_month;


-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Mar 2023 →   7 churned (just launched)
-- Dec 2023 → 127 churned (peak growth churn)
-- 2024     → 117-144 range (stabilized)
-- Dec 2024 → Rs.96,929 MRR lost in one month!
--
-- KEY INSIGHTS:
-- 1. Churn grew naturally with user base
--    from 7 in Mar 2023 to ~130 by end 2023
--    Normal pattern for growing SaaS!
--
-- 2. Churn stabilized in 2024 between
--    117-144 customers per month
--    Shows business is maturing ✅
--
-- 3. Highest churn: Aug & Oct 2024 → 144
--    Lowest churn:  Nov 2024       → 117
--    → Investigate what drove difference!
--
-- 4. Dec 2024 churned MRR = Rs.96,929
--    Nearly Rs.1 lakh revenue lost monthly
--    → Retention program urgently needed!
--
-- BUSINESS RECOMMENDATION:
-- 1. Study November 2024 — what worked?
--    Replicate those retention tactics!
-- 2. Set churn target below 117/month
--    → Current floor = new ceiling goal!
-- ============================================

-- --------------------------------------------------------------------------------------------------


-- Business Question:


-- "Which features are most adopted? Which features are being ignored?"


-- ============================================
-- QUERY 5: Feature adoption rate
-- Why    : Features with low adoption
--          are either poorly designed
--          or poorly marketed!
--          High adoption features = 
--          core value drivers!
-- ============================================

SELECT
    f.feature_name,
    f.feature_category,
    f.min_plan,
    COUNT(DISTINCT e.user_id) AS users_who_used_it,
    COUNT(*) AS total_usage_events,
    ROUND(AVG(e.session_duration), 1) AS avg_session_mins,
    ROUND(COUNT(DISTINCT e.user_id) * 100.0 / SUM(COUNT(DISTINCT e.user_id)) OVER(), 1) AS adoption_pct
FROM features f
LEFT JOIN events e
    ON  f.feature_name = e.feature_name
    AND e.event_type   = 'feature_used'
GROUP BY
    f.feature_name,
    f.feature_category,
    f.min_plan
ORDER BY users_who_used_it DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Core features     → ~4,890 users → 25 mins
-- Collaboration     → ~4,860 users → 26 mins
-- Pro/Advanced      → ~2,220 users → 37 mins
-- Enterprise        →   ~537 users → 50 mins
--
-- KEY INSIGHTS:
-- 1. Core and collaboration equally adopted
--    Starter users immediately use
--    collaboration features ✅
--
-- 2. Session duration grows with plan tier:
--    Free=25min → Pro=37min → Ent=50min
--    Higher plan = deeper engagement!
--
-- 3. 54% drop from starter to pro features
--    Half of users never reach pro tier
--    → Massive upsell opportunity!
--
-- 4. Enterprise features: 50 mins/session
--    Highest engagement in entire product
--    → These users will never leave!
--
-- 5. Zero features with 0 adoption ✅
--    Every feature has real users!
--
-- BUSINESS RECOMMENDATION:
-- 1. Showcase pro features to starter users
--    during onboarding → drive upgrades!
-- 2. Use enterprise feature engagement
--    as proof point in sales pitches!
-- ============================================


-- --------------------------------------------------------------------------------------------------


-- Business Question:


-- "How much is each customer worth over their entire relationship with us?"


-- ============================================
-- QUERY 6: Customer Lifetime Value (CLV)
-- Why    : CLV is the ultimate metric!
--          It tells you the TOTAL revenue
--          a customer generates before
--          they churn. Helps decide how
--          much to spend on acquisition!
-- ============================================

SELECT
    s.plan_type,
    COUNT(DISTINCT s.user_id) AS total_customers,
    ROUND(AVG( DATEDIFF( COALESCE(s.plan_end_date,'2024-12-31'), s.plan_start_date)), 0) AS avg_days_active,
    ROUND(AVG( DATEDIFF( COALESCE(s.plan_end_date,'2024-12-31'), s.plan_start_date)) / 30, 1) AS avg_months_active,
    ROUND(AVG(s.mrr_amount), 0) AS avg_mrr,
    ROUND( AVG(s.mrr_amount) * AVG(DATEDIFF(COALESCE(s.plan_end_date,'2024-12-31'), s.plan_start_date)) / 30, 0) AS avg_clv
FROM subscriptions s
WHERE s.mrr_amount > 0
GROUP BY s.plan_type
ORDER BY avg_clv DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- enterprise → 10.6 months → Rs.85,066 CLV
-- pro        → 10.1 months → Rs.20,257 CLV
-- starter    →  9.7 months →  Rs.4,830 CLV
--
-- KEY INSIGHTS:
-- 1. Enterprise CLV = Rs.85,066
--    Worth spending up to Rs.85,066
--    to acquire ONE enterprise customer!
--
-- 2. Enterprise is 17.6x more valuable
--    than starter over lifetime!
--
-- 3. Higher plan = longer retention
--    Enterprise stays 0.9 months longer
--    than starter = Rs.7,199 extra!
--
-- 4. All plans stay ~10 months
--    Product delivers consistent value
--    across all price points ✅
--
-- BUSINESS RECOMMENDATION:
-- 1. Sales CAC budget should reflect CLV:
--    Enterprise → justify Rs.85,000 CAC
--    Pro        → justify Rs.20,000 CAC
--    Starter    → keep CAC under Rs.5,000
-- 2. Every starter → pro conversion
--    adds Rs.15,427 in lifetime value!
-- ============================================
