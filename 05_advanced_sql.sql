-- ============================================
-- PROJECT : SaaS Churn & Product Analytics
-- FILE    : 05_advanced_sql.sql
-- AUTHOR  : Om Naik, Murali Manohara, Kavya Radheshwar, Bhuvana S
-- DATE    : 2025
-- DESC    : Advanced SQL analysis queries
--           Cohort analysis, RFM scoring,
--           anomaly detection and churn
--           prediction signals
-- ============================================


USE saas_churn_db;

-- -----------------------------------------------------------------------------

-- Business Question:

-- "Of all customers who signed up in the same month — how many are still here
-- 1, 2, 3 months later?"


-- ============================================
-- QUERY 1: Cohort Retention Matrix
-- Why    : The MOST important analysis
--          in any SaaS business!
--          Shows exactly when customers
--          drop off after signing up!
-- ============================================

SELECT
    DATE_FORMAT(u.signup_date, '%Y-%m')     AS cohort_month,
    COUNT(DISTINCT u.user_id)               AS cohort_size,
    SUM(CASE WHEN TIMESTAMPDIFF(MONTH,
        u.signup_date, s.plan_end_date) >= 1
        OR s.status = 'active'
        THEN 1 ELSE 0 END)                  AS month_1,
    SUM(CASE WHEN TIMESTAMPDIFF(MONTH,
        u.signup_date, s.plan_end_date) >= 3
        OR s.status = 'active'
        THEN 1 ELSE 0 END)                  AS month_3,
    SUM(CASE WHEN TIMESTAMPDIFF(MONTH,
        u.signup_date, s.plan_end_date) >= 6
        OR s.status = 'active'
        THEN 1 ELSE 0 END)                  AS month_6,
    SUM(CASE WHEN TIMESTAMPDIFF(MONTH,
        u.signup_date, s.plan_end_date) >= 12
        OR s.status = 'active'
        THEN 1 ELSE 0 END)                  AS month_12
FROM users u
JOIN subscriptions s
    ON  u.user_id    = s.user_id
WHERE s.mrr_amount   > 0
GROUP BY DATE_FORMAT(u.signup_date, '%Y-%m')
ORDER BY cohort_month
LIMIT 12;


-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Jan 2023 cohort → 94.7% retained at month 12
-- Dec 2023 cohort → 77.5% retained at month 12
--
-- KEY INSIGHTS:
-- 1. Early cohorts retain best
--    Jan-Apr 2023 → 94-96% at month 12
--    Early adopters are most loyal!
--
-- 2. Retention declining over time
--    17% drop from Jan to Dec 2023 cohort
--    → Product market fit weakening?
--    → Attracting wrong customers?
--
-- 3. Month 1 churn spike in late cohorts
--    Dec 2023: lost 28 customers in month 1
--    → Onboarding needs urgent fix!
--
-- 4. Best cohort: March 2023
--    298 customers + best retention!
--
-- BUSINESS RECOMMENDATION:
-- 1. Study Jan-Mar 2023 cohort behavior
--    What made them so loyal?
--    Replicate that experience!
-- 2. Fix month 1 onboarding immediately
--    Losing customers in month 1 =
--    never gave product a real chance!
-- ============================================

-- -----------------------------------------------------------------------------


-- Business Question:

-- "Which active customers are most likely to churn in the next 30 days?"


-- ============================================
-- QUERY 2: Churn Risk Scoring
-- Why    : Predicting churn BEFORE it
--          happens lets us save customers!
--          We score each user based on
--          their recent activity levels
-- ============================================

SELECT
    u.user_id,
    u.company_name,
    u.company_size,
    s.plan_type,
    s.mrr_amount,

    -- Days since last activity
    DATEDIFF('2024-12-31', MAX(e.event_date)) AS days_since_active,

    -- Total events in last 30 days
    SUM(CASE WHEN e.event_date >= DATE_SUB('2024-12-31', INTERVAL 30 DAY) THEN 1 ELSE 0 END) AS events_last_30_days,

    -- Total events in last 90 days
    SUM(CASE WHEN e.event_date >= DATE_SUB('2024-12-31', INTERVAL 90 DAY) THEN 1 ELSE 0 END) AS events_last_90_days,

    -- Risk score based on activity
    CASE
        WHEN DATEDIFF('2024-12-31',
             MAX(e.event_date)) > 30
             THEN 'HIGH RISK 🔴'
        WHEN DATEDIFF('2024-12-31',
             MAX(e.event_date)) > 14
             THEN 'MEDIUM RISK 🟡'
        ELSE 'LOW RISK 🟢'
    END AS churn_risk
FROM users u
JOIN subscriptions s
    ON  u.user_id = s.user_id
JOIN events e
    ON  u.user_id = e.user_id
WHERE s.status  = 'active' AND   s.mrr_amount   > 0
GROUP BY
    u.user_id,
    u.company_name,
    u.company_size,
    s.plan_type,
    s.mrr_amount
ORDER BY days_since_active DESC
LIMIT 20;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- HIGH RISK   → 0 customers  (30+ days silent)
-- MEDIUM RISK → 14 customers (15-19 days silent)
-- LOW RISK    → 6 customers  (12-14 days silent)
--
-- KEY INSIGHTS:
-- 1. ALL at-risk customers are on starter plan
--    → Confirms starter retention problem!
--
-- 2. Medium risk users: only 4-7 events
--    in last 30 days vs normal 4-8
--    → Sitting at bottom of activity range
--    → Going silent before churning!
--
-- 3. No HIGH RISK customers currently
--    → Good health signal for active base!
--
-- 4. 14 medium risk customers × Rs.499
--    = Rs.6,986 MRR at risk right now!
--
-- BUSINESS RECOMMENDATION:
-- 1. Trigger immediate outreach to
--    14 medium risk customers today!
-- 2. Offer starter → pro upgrade incentive
--    → Moving them up reduces churn risk
--      from 35.7% to 20.4%!
-- 3. Assign account managers to check in
--    with any customer silent 14+ days!
-- ============================================

-- -----------------------------------------------------------------------------

-- Business Question:

-- "Who are our best customers? Who needs attention? Who is about to leave?"


-- ============================================
-- QUERY 3: RFM Customer Segmentation
-- Why    : RFM is the gold standard for
--          customer segmentation!
--          Used by every major company
--          from Amazon to Netflix!
--          R = Recency  (how recently active?)
--          F = Frequency(how often active?)
--          M = Monetary (how much do they pay?)
-- ============================================

WITH rfm_scores AS (
    SELECT
        u.user_id,
        u.company_name,
        u.company_size,
        s.plan_type,
        s.mrr_amount,
        DATEDIFF((SELECT MAX(event_date) FROM events),MAX(e.event_date)) AS recency_days,
        COUNT(e.event_id) AS frequency,
        s.mrr_amount AS monetary
    FROM users u
    JOIN subscriptions s 
    ON u.user_id = s.user_id
    JOIN events e        
    ON u.user_id = e.user_id
    WHERE s.status = 'active' AND  s.mrr_amount > 0
    GROUP BY
        u.user_id, u.company_name,
        u.company_size, s.plan_type,
        s.mrr_amount
)
SELECT
    rfm_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(monetary), 0) AS avg_mrr,
    SUM(monetary) AS total_mrr,
    ROUND(AVG(frequency), 0) AS avg_events
FROM (
    SELECT
        user_id,
        company_name,
        company_size,
        plan_type,
        mrr_amount AS monetary,
        recency_days,
        frequency,
        CASE
            -- Champion: Most recent + Most active + High paying
            WHEN recency_days < 345 AND frequency > 200 AND monetary >= 1999
            THEN 'Champion 🏆'

            -- Loyal: Recent + Good activity + Any paid plan
            WHEN recency_days < 345 AND frequency > 50 AND monetary >= 499
            THEN 'Loyal Customer 💚'

            -- Potential: Recent but low activity
            WHEN recency_days < 345 AND frequency <= 50
            THEN 'Potential Loyalist 🌱'

            -- Power User: Very active but not recent
            WHEN frequency > 200 AND monetary >= 1999
            THEN 'Power User 💪'

            -- At Risk: Inactive + Low activity
            WHEN recency_days > 360 AND frequency < 50
            THEN 'At Risk 🔴'

            -- Big Spender At Risk: High MRR but inactive
            WHEN recency_days > 360 AND monetary >= 1999
            THEN 'Big Spender At Risk 💰🔴'

            ELSE 'Regular Customer 📊'
        END AS rfm_segment
    FROM rfm_scores
) segments
GROUP BY rfm_segment
ORDER BY total_mrr DESC;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Regular Customer  → 2,252 → Rs.30,70,748 MRR
-- Power User        →   466 → Rs.22,69,534 MRR
-- Loyal Customer    →   794 → Rs.14,59,706 MRR
-- Champion          →   247 → Rs.11,71,753 MRR
-- Potential Loyalist→   320 →  Rs.4,82,180 MRR
-- Big Spender Risk  →   157 →  Rs.4,09,843 MRR
-- At Risk           →   212 →  Rs.1,86,788 MRR
--
-- KEY INSIGHTS:
-- 1. Power Users (466) generate Rs.22,69,534
--    despite being only 10% of customers!
--    274 avg events = most engaged segment
--
-- 2. Champions (247) = elite tier
--    Rs.4,744 avg MRR + 280 avg events
--    Your most valuable customers!
--
-- 3. Regular customers = 50% of base
--    Only 83 avg events → underengaged
--    → Biggest engagement opportunity!
--
-- 4. Total at risk MRR = Rs.5,96,631
--    Needs immediate retention action!
--
-- 5. Potential Loyalists paying but
--    not engaging → perfect upsell target!
--
-- BUSINESS RECOMMENDATION:
-- Priority 1 → Protect Power Users + Champions
--              Rs.33,41,287 combined MRR at stake!
-- Priority 2 → Engage Regular customers more
--              Convert even 20% to Loyal =
--              massive revenue uplift!
-- Priority 3 → Save Big Spender At Risk NOW
--              Rs.4,09,843 MRR in danger!
-- ============================================

-- -----------------------------------------------------------------------------

-- Business Question:

-- "Are there any months where payment failures spiked abnormally?"


-- ============================================
-- QUERY 4: Payment Anomaly Detection
-- Why    : Sudden payment failure spikes
--          signal infrastructure problems!
--          We planted an August 2023 anomaly
--          in our data — let's detect it
--          using statistical analysis!
-- ============================================

WITH monthly_stats AS (
    SELECT
        DATE_FORMAT(payment_date, '%Y-%m') AS payment_month,
        COUNT(*) AS total_payments,
        SUM(CASE WHEN payment_status = 'failed' THEN 1 ELSE 0 END) AS failed_payments,
        ROUND(SUM(CASE WHEN payment_status = 'failed' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS failure_rate
    FROM payments
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m')
),
stats AS (
    SELECT
        AVG(failure_rate) AS avg_failure_rate,
        STDDEV(failure_rate) AS stddev_failure_rate
    FROM monthly_stats
)
SELECT
    m.payment_month,
    m.total_payments,
    m.failed_payments,
    m.failure_rate,
    ROUND(s.avg_failure_rate, 2) AS avg_rate,
    ROUND(s.stddev_failure_rate, 2) AS stddev_rate,
    ROUND((m.failure_rate - s.avg_failure_rate) / s.stddev_failure_rate, 2) AS z_score,
    CASE
        WHEN (m.failure_rate - s.avg_failure_rate) / s.stddev_failure_rate > 2
        THEN '🚨 ANOMALY DETECTED!'
        WHEN (m.failure_rate - s.avg_failure_rate) / s.stddev_failure_rate > 1
        THEN '⚠️ Slightly High'
        ELSE '✅ Normal'
    END AS anomaly_flag
FROM monthly_stats m
CROSS JOIN stats s
ORDER BY m.payment_month;


-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Normal failure rate  → 8.98% avg
-- Standard deviation   → 4.99%
--
-- ANOMALIES DETECTED:
-- Aug 2023 → 31.51% failure rate!
--            Z-Score = 4.51 🚨
--            575 failed out of 1,825
--            4.51 std deviations above avg
--            → Payment gateway failure!
--
-- Dec 2025 → 25.00% but only 4 payments
--            → Small sample, not real anomaly
--
-- Jan 2023 → 14.29% but only 7 payments
--            → First month, small sample
--
-- KEY INSIGHTS:
-- 1. SQL successfully detected planted
--    August 2023 anomaly using Z-scores!
--    31.51% vs normal 8.98% = 3.5x spike!
--
-- 2. 575 failed payments in August 2023
--    → Revenue impact = 575 × avg MRR
--    → Potentially Rs.10+ lakhs at risk!
--
-- 3. All other 22 months perfectly normal
--    → Payment infrastructure is reliable!
--
-- BUSINESS RECOMMENDATION:
-- 1. Set automated alert when failure
--    rate Z-Score exceeds 2.0
-- 2. August 2023 post-mortem needed
--    → What caused the gateway failure?
--    → How to prevent recurrence?
-- ============================================


-- -----------------------------------------------------------------------------


-- Business Question:

-- "Do users who adopt more features churn less? Which features predict retention?"

-- ============================================
-- QUERY 5: Feature adoption vs churn
-- Why    : If feature usage correlates
--          with retention we know WHICH
--          features to push during
--          onboarding to reduce churn!
-- ============================================

WITH user_feature_stats AS (
    SELECT
        s.user_id,
        s.status,
        s.plan_type,
        s.mrr_amount,

        -- Count distinct features used
        COUNT(DISTINCT e.feature_name) AS features_used,

        -- Total events
        COUNT(e.event_id) AS total_events

    FROM subscriptions s
    LEFT JOIN events e
        ON  s.user_id = e.user_id
        AND e.event_type = 'feature_used'
    WHERE s.mrr_amount   > 0
    AND   s.plan_type   != 'free'
    GROUP BY
        s.user_id,
        s.status,
        s.plan_type,
        s.mrr_amount
)
SELECT
    status,
    plan_type,
    COUNT(*) AS total_users,
    ROUND(AVG(features_used), 1) AS avg_features_used,
    ROUND(AVG(total_events), 1) AS avg_total_events,
    ROUND(AVG(mrr_amount), 0) AS avg_mrr
FROM user_feature_stats
GROUP BY status, plan_type
ORDER BY plan_type, status;


-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Enterprise: active=18.0 features vs churned=15.3
-- Pro:        active=14.0 features vs churned=12.0
-- Starter:    active= 7.2 features vs churned= 5.9
--
-- KEY INSIGHTS:
-- 1. HYPOTHESIS CONFIRMED!
--    Active users use 17-22% MORE features
--    than churned users across all plans!
--
-- 2. Activity gap is even larger:
--    Active users generate 2x more events
--    than churned users did!
--
-- 3. Starter has largest feature gap (22%)
--    → Feature adoption is most critical
--      for retaining starter customers!
--
-- 4. Enterprise churners still used
--    15.3 features → churned for
--    non-engagement reasons (price/competition)
--
-- BUSINESS RECOMMENDATION:
-- 1. Set feature adoption targets:
--    Starter  → push to 7+ features in month 1
--    Pro      → push to 14+ features in month 1
--    Enterprise→ push to 18+ features in month 1
-- 2. Trigger alerts when user drops below
--    these thresholds → at risk signal!
-- 3. Build onboarding checklist around
--    top features for each plan tier!
-- ============================================

-- -----------------------------------------------------------------------------

-- Business Question:

-- "Can we identify users showing churn behavior 30 days BEFORE they actually cancel?"

-- ============================================
-- QUERY 6: Early Churn Warning System
-- Why    : This is the CORE of our project!
--          Detecting churn 30 days early
--          gives us time to intervene
--          and save the customer!
--          Remember our silence window?
--          Churned users go quiet 30 days
--          before cancelling! 🎯
-- ============================================

WITH monthly_activity AS (
    SELECT
        e.user_id,
        DATE_FORMAT(e.event_date, '%Y-%m')  AS activity_month,
        COUNT(*) AS monthly_events
    FROM events e
    GROUP BY
        e.user_id,
        DATE_FORMAT(e.event_date, '%Y-%m')
),
churn_signals AS (
    SELECT
        s.user_id,
        s.plan_type,
        s.mrr_amount,
        s.status,
        s.plan_end_date,

        -- Activity 60 days before churn
        AVG(CASE WHEN s.status = 'churned' AND m.activity_month =
                DATE_FORMAT(DATE_SUB(s.plan_end_date,INTERVAL 60 DAY),'%Y-%m')
            THEN m.monthly_events END) AS events_60_days_before,

        -- Activity 30 days before churn
        AVG(CASE WHEN s.status = 'churned'
            AND m.activity_month =
                DATE_FORMAT(DATE_SUB(s.plan_end_date, INTERVAL 30 DAY),'%Y-%m')
            THEN m.monthly_events END) AS events_30_days_before,

        -- Activity in churn month
        AVG(CASE WHEN s.status = 'churned'
            AND m.activity_month = DATE_FORMAT(s.plan_end_date,'%Y-%m')
            THEN m.monthly_events END)AS events_churn_month

    FROM subscriptions s
    LEFT JOIN monthly_activity m
        ON s.user_id = m.user_id
    WHERE s.status     = 'churned'
    AND   s.mrr_amount > 0
    GROUP BY
        s.user_id,
        s.plan_type,
        s.mrr_amount,
        s.status,
        s.plan_end_date
)
SELECT
    plan_type,
    COUNT(*)                                AS churned_users,
    ROUND(AVG(events_60_days_before), 1)    AS avg_events_60d_before,
    ROUND(AVG(events_30_days_before), 1)    AS avg_events_30d_before,
    ROUND(AVG(events_churn_month), 1)       AS avg_events_churn_month
FROM churn_signals
GROUP BY plan_type
ORDER BY plan_type;


-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Enterprise: 18.8 → 15.6 → 5.1 events
-- Pro:        10.5 →  9.0 → 3.2 events
-- Starter:     5.3 →  4.7 → 2.0 events
--
-- KEY INSIGHTS:
-- 1. SILENCE WINDOW CONFIRMED!
--    All plans show 62-73% activity drop
--    before churning!
--    Churn is predictable! 🎯
--
-- 2. Best intervention window =
--    30-60 days before churn
--    Customer still active enough
--    to respond to outreach!
--
-- 3. Churn month = too late!
--    Only 2-5 events = customer
--    has mentally already left!
--
-- 4. Enterprise easiest to save:
--    73% drop is very visible signal
--    Account manager can spot it
--    immediately! 💎
--
-- BUSINESS RECOMMENDATION:
-- 1. Alert system: flag any customer
--    whose monthly events drop by 40%+
--    vs their personal average!
-- 2. Trigger outreach at 30d signal:
--    Enterprise → dedicated account manager
--    Pro        → customer success call
--    Starter    → automated email campaign
-- 3. Never wait for churn month —
--    by then it's already too late!
-- ============================================

-- -----------------------------------------------------------------------------


-- Business Question:

-- "Each month how much MRR did we gain from new customers vs lose from churned customers?"


-- ============================================
-- QUERY 7: MRR Movement Analysis
-- Why    : Understanding NEW MRR vs
--          CHURNED MRR each month shows
--          if business is growing or
--          shrinking in real terms!
--          Called "MRR Waterfall" in SaaS!
-- ============================================

WITH new_mrr AS (
    SELECT
        DATE_FORMAT(plan_start_date, '%Y-%m') AS mrr_month,
        SUM(mrr_amount) AS gained_mrr,
        COUNT(*) AS new_customers
    FROM subscriptions
    WHERE mrr_amount  > 0 AND   plan_start_date BETWEEN '2023-01-01' AND '2024-12-31'
    GROUP BY DATE_FORMAT(plan_start_date, '%Y-%m')
),
churned_mrr AS (
    SELECT
        DATE_FORMAT(plan_end_date, '%Y-%m')   AS mrr_month,
        SUM(mrr_amount)                         AS lost_mrr,
        COUNT(*)                                AS churned_customers
    FROM subscriptions
    WHERE status  = 'churned' AND mrr_amount > 0 AND plan_end_date BETWEEN '2023-01-01' AND '2024-12-31'
    GROUP BY DATE_FORMAT(plan_end_date, '%Y-%m')
)
SELECT
    n.mrr_month,
    n.new_customers,
    n.gained_mrr,
    COALESCE(c.churned_customers, 0) AS churned_customers,
    COALESCE(c.lost_mrr, 0) AS lost_mrr,
    n.gained_mrr -
        COALESCE(c.lost_mrr, 0) AS net_mrr,
    CASE
        WHEN n.gained_mrr - COALESCE(c.lost_mrr, 0) > 0
        THEN '📈 Growing'
        ELSE '📉 Shrinking'
    END AS mrr_trend
FROM new_mrr n
LEFT JOIN churned_mrr c
    ON n.mrr_month = c.mrr_month
ORDER BY n.mrr_month;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- All 24 months → Net MRR positive ✅
-- Best net month → Feb 2023 Rs.4,57,242
-- Worst lost MRR → Mar 2024 Rs.1,12,915
-- Dec 2024 lost  → Rs.96,929 (2nd highest)
--
-- KEY INSIGHTS:
-- 1. Business NEVER went MRR negative!
--    24 consecutive months of growth!
--    New MRR always > Churned MRR ✅
--
-- 2. Lost MRR grew 10x over 2 years:
--    Mar 2023 → Rs.9,496
--    Dec 2024 → Rs.96,929
--    → Natural growth side effect but
--      needs monitoring!
--
-- 3. Net MRR slowly declining:
--    Early 2023 → Rs.4-5 lakhs/month
--    Late  2024 → Rs.3-4 lakhs/month
--    → Churn gradually eating into growth!
--
-- 4. March 2024 worst churn month:
--    Rs.1,12,915 lost in one month!
--    → Investigate what caused spike!
--
-- BUSINESS RECOMMENDATION:
-- 1. Net MRR still healthy but trend
--    is declining → act before it
--    turns negative!
-- 2. Target: keep lost MRR below
--    Rs.80,000/month going forward!
-- 3. Focus on enterprise retention —
--    one enterprise saves = Rs.7,999
--    recovered immediately! 🎯
-- ============================================

-- -------------------------------------------------------------------------------------------

-- Business Question:

-- "How much revenue does each signup cohort generate over their lifetime?"


-- ============================================
-- QUERY 8: Revenue Cohort Analysis
-- Why    : Shows which signup cohorts
--          generate most lifetime revenue!
--          Combines cohort analysis with
--          revenue to show TRUE customer
--          value by acquisition month!
-- ============================================

WITH cohort_revenue AS (
    SELECT
        DATE_FORMAT(u.signup_date, '%Y-%m') AS cohort_month,
        COUNT(DISTINCT u.user_id) AS cohort_size,
        SUM(s.mrr_amount) AS total_mrr,
        SUM(CASE WHEN s.status = 'active'
                 THEN s.mrr_amount
                 ELSE 0 END) AS active_mrr,
        SUM(CASE WHEN s.status = 'churned'
                 THEN s.mrr_amount
                 ELSE 0 END) AS churned_mrr,
        COUNT(CASE WHEN s.status = 'active'
                   THEN 1 END) AS active_customers,
        COUNT(CASE WHEN s.status = 'churned'
                   THEN 1 END) AS churned_customers
    FROM users u
    JOIN subscriptions s
        ON  u.user_id = s.user_id
    WHERE s.mrr_amount  > 0
    GROUP BY DATE_FORMAT(u.signup_date, '%Y-%m')
)
SELECT
    cohort_month,
    cohort_size,
    active_customers,
    churned_customers,
    total_mrr,
    active_mrr,
    churned_mrr,
    ROUND(active_mrr * 100.0 / total_mrr, 1) AS pct_mrr_retained,
    ROUND(total_mrr / cohort_size, 0) AS avg_revenue_per_user
FROM cohort_revenue
ORDER BY cohort_month
LIMIT 12;

-- ============================================
-- RESULTS & INTERPRETATION
-- ============================================
-- Best retention  → Mar 2023 cohort → 86.3%
-- Worst retention → Apr 2023 cohort → 78.0%
-- Best ARPU       → Jan 2023 cohort → Rs.2,096
-- Largest cohort  → Mar 2023        → 298 users
--
-- KEY INSIGHTS:
-- 1. March 2023 = best cohort overall
--    Largest size + best retention!
--    Worth studying what drove this!
--
-- 2. Early cohorts (Jan, Sep) have
--    highest ARPU → better quality
--    customers in early months!
--
-- 3. August 2023 weak retention (78.5%)
--    Matches payment anomaly month!
--    Failed payments → lost customers!
--
-- 4. All cohorts retain 78-86% MRR
--    → Consistent revenue quality
--      across all signup months ✅
--
-- BUSINESS RECOMMENDATION:
-- 1. Study March 2023 acquisition strategy
--    → Replicate what brought best cohort!
-- 2. Fix payment failures immediately
--    → Aug 2023 shows direct impact
--      on cohort revenue retention!
-- 3. Focus on improving ARPU for
--    later cohorts → gap vs early
--    cohorts = upsell opportunity!
-- ============================================