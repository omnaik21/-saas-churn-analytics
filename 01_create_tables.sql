-- ============================================
-- PROJECT  : SaaS Churn & Product Analytics
-- STEP     : 1 — Database Creation
-- AUTHOR   : Om Naik, Murali Manohara, Kavya Radheshwar, Bhuvana S
-- DATE     : 2025
-- ============================================

-- Step 1: Create the database
CREATE DATABASE IF NOT EXISTS saas_churn_db
CHARACTER SET utf8mb4                -- Store any language + emoji
COLLATE utf8mb4_unicode_ci;          -- Compare text case-insensitively



-- CHARACTER SET  →  What LANGUAGE can this cabinet store?
-- COLLATE        →  How should it SORT and COMPARE files?
-- utf8mb4 simply means: "This database can store ANY character from ANY language in the world"

-- Step 2: Select it as active database   
USE saas_churn_db;

-- Step 3: Confirm it exists
SHOW DATABASES;

-- ----------------------------------------------------------------------------------------

-- ============================================
-- TABLE 1: users
-- Description: Master customer account list
-- Every SaaS company that signs up = 1 row
-- ============================================

CREATE TABLE users (
    user_id              INT           NOT NULL AUTO_INCREMENT,
    company_name         VARCHAR(100)  NOT NULL,
    industry             VARCHAR(50),
    country              VARCHAR(50),
    signup_date          DATE          NOT NULL,
    acquisition_channel  VARCHAR(50),
    company_size         VARCHAR(20),
    account_manager      VARCHAR(100),
    created_at           TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,

    -- PRIMARY KEY uniquely identifies each row
    -- AUTO_INCREMENT means MySQL assigns IDs automatically
    PRIMARY KEY (user_id)
);

-- ----------------------------------------------------------------------------------------------

-- ============================================
-- TABLE 2: features
-- Description: Product feature catalog
-- Fixed list of 22 features by plan tier
-- ============================================

CREATE TABLE features (
    feature_id        INT           NOT NULL AUTO_INCREMENT,
    feature_name      VARCHAR(100)  NOT NULL,
    feature_category  VARCHAR(50),
    min_plan          VARCHAR(20),
    release_date      DATE,

    PRIMARY KEY (feature_id),

    -- UNIQUE ensures no duplicate feature names
    UNIQUE KEY uq_feature_name (feature_name)
);

-- ---------------------------------------------------------------------------------------------------

-- ============================================
-- TABLE 3: subscriptions
-- Description: Complete plan history per user
-- One user = multiple rows (plan changes)
-- ============================================

CREATE TABLE subscriptions (
    subscription_id   INT             NOT NULL AUTO_INCREMENT,
    user_id           INT             NOT NULL,
    plan_type         VARCHAR(20)     NOT NULL,
    mrr_amount        DECIMAL(10,2),
    plan_start_date   DATE            NOT NULL,
    plan_end_date     DATE,
    status            VARCHAR(20)     NOT NULL,
    churn_reason      VARCHAR(100),
    upgraded_from     VARCHAR(20),

    PRIMARY KEY (subscription_id),

    -- FOREIGN KEY links user_id here
    -- to user_id in the users table
    -- MySQL will REJECT any user_id that
    -- doesn't exist in users table!
    CONSTRAINT fk_sub_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    -- CHECK ensures only valid statuses
    -- get inserted into this column
    CONSTRAINT chk_status
        CHECK (status IN ('active','churned',
                          'upgraded','paused'))
);


-- ------------------------------------------------------------------------------------------------

-- ============================================
-- TABLE 4: payments
-- Description: Monthly billing records
-- One row = one billing attempt per month
-- ============================================

CREATE TABLE payments (
    payment_id      INT           NOT NULL AUTO_INCREMENT,
    user_id         INT           NOT NULL,
    payment_date    DATE          NOT NULL,
    amount          DECIMAL(10,2) NOT NULL,
    payment_status  VARCHAR(20)   NOT NULL,
    invoice_id      VARCHAR(50),

    PRIMARY KEY (payment_id),

    -- Links payment to the user who paid
    CONSTRAINT fk_pay_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    -- No two payments can have same invoice
    UNIQUE KEY uq_invoice (invoice_id),

    -- Only valid payment statuses allowed
    CONSTRAINT chk_payment_status
        CHECK (payment_status IN (
            'successful', 'failed', 'refunded'
        ))
);
--  -------------------------------------------------------------------------------------------

-- ============================================
-- TABLE 5: events
-- Description: Every product interaction log
-- Biggest table — 581,055 rows
-- One row = one user action in the product
-- ============================================

CREATE TABLE events (
    event_id          BIGINT        NOT NULL AUTO_INCREMENT,
    user_id           INT           NOT NULL,
    event_date        DATE          NOT NULL,
    event_type        VARCHAR(50)   NOT NULL,
    feature_name      VARCHAR(100),
    session_duration  INT,

    PRIMARY KEY (event_id),

    -- Links event to the user who triggered it
    CONSTRAINT fk_event_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    -- INDEX on event_date speeds up date range queries
    -- We will filter by date A LOT in our SQL analysis
    INDEX idx_event_date (event_date),

    -- INDEX on user_id + date together
    -- Makes cohort queries much faster
    INDEX idx_user_date (user_id, event_date)
);

-- -----------------------------------------------------------------------------------------------

-- MySQL has a security setting that blocks loading local CSV files by default.

-- Enable local file loading
SET GLOBAL local_infile = 1;

-- verifying it is enabled
SHOW GLOBAL VARIABLES LIKE 'local_infile';
-- ---------------------------------------------------------------------------------------------

