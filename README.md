# SaaS Product Usage & Churn Analytics

![Project Status](https://img.shields.io/badge/Status-Complete-brightgreen)
![SQL](https://img.shields.io/badge/SQL-MySQL-blue)
![Visualization](https://img.shields.io/badge/Visualization-Tableau-orange)
![Python](https://img.shields.io/badge/Python-3.x-yellow)
![Data](https://img.shields.io/badge/Dataset-677K%20Rows-purple)

## 📌 Project Overview

A full-stack data analytics portfolio project that simulates a real-world SaaS business environment. This project covers the complete analytics pipeline — from synthetic data generation and database design to advanced SQL analysis and interactive Tableau dashboards.

**Core Business Question:**
> *"Can we identify which customers are likely to churn before they actually leave — and what signals predict that behavior?"*

---

## 🎯 Key Business Insights Uncovered

| Metric | Finding |
|--------|---------|
| Enterprise CLV | Rs. 85,066 per customer — 17.6x more valuable than Starter |
| Trial Churn Rate | 40.5% — highest churn segment, onboarding needs urgent fix |
| Silence Window | Active users drop 62–73% in activity 30 days before churning |
| Payment Anomaly | August 2023: 31.51% failure rate — Z-Score of 4.51 detected |
| Revenue Concentration | Top 2 plans (Enterprise + Pro) drive 88% of total MRR |
| Net MRR | Positive for all 24 consecutive months — business never shrank |
| Feature Adoption | Active users use 17–22% more features than churned users |
| RFM Segmentation | Rs. 5,96,631 in MRR currently at risk across segments |

---

## 🗂️ Project Structure

```
saas_churn_project/
│
├── generate_data.ipynb              # Synthetic dataset generation
├── load_data.ipynb                  # MySQL data loading pipeline
├── SaaS_Churn_Analytics.twbx        # Tableau packaged workbook
│
├── dataset/
│   ├── raw/                         # Original generated CSVs
│   │   ├── users.csv
│   │   ├── subscriptions.csv
│   │   ├── features.csv
│   │   ├── payments.csv
│   │   └── events.csv
│   └── processed/                   # Aggregated exports for Tableau
│       ├── mrr_movement.csv
│       ├── churn_by_plan.csv
│       ├── cohort_retention.csv
│       ├── rfm_segments.csv
│       └── feature_adoption.csv
│
└── sql_queries/
    ├── 01_create_tables.sql         # Database schema
    ├── 02_data_cleaning.sql         # Data validation & cleaning
    ├── 03_exploratory.sql           # Exploratory analysis
    ├── 04_kpi_queries.sql           # Business KPI calculations
    └── 05_advanced_sql.sql          # Advanced analytics
```

---

## 📊 Dataset Summary

Fully synthetic dataset generated using Python (Faker library) with realistic business patterns embedded.

| Table | Rows | Description |
|-------|------|-------------|
| users | 10,000 | Customer profiles with acquisition channels |
| subscriptions | 20,000 | Plan history with churn reasons |
| features | 22 | Product feature catalog across 5 tiers |
| payments | 66,102 | Payment transactions with anomaly planted |
| events | 581,055 | User activity log with silence window pattern |
| **Total** | **677,179** | |

**Intentional patterns embedded in data:**
- August 2023: Payment failure spike (32% failure rate)
- Churn silence window: 0–2 events/month in the 30 days before churn
- Plan tier correlation: Higher plans = lower churn = higher engagement

---

## 🛠️ Tech Stack

| Tool | Purpose |
|------|---------|
| Python (Pandas, Faker) | Synthetic data generation |
| MySQL 8.0 | Relational database |
| MySQL Workbench | Database management & SQL execution |
| SQL (Advanced) | Analytics, KPIs, cohort & RFM analysis |
| Tableau Public | Interactive dashboards |
| Jupyter Notebook | Documented data pipeline |

---

## 🗄️ Database Schema

```
users ──────────────── subscriptions
  │                         │
  └──── payments            │
  │                         │
  └──── events         features
```

**Key design decisions:**
- `BIGINT` for events table (581K+ rows)
- Composite index on `(user_id, event_date)` for query performance
- `DECIMAL(10,2)` for all monetary fields
- `CHECK` constraints on status columns
- `VARCHAR(100)` for country field (handles long country names)

---

## 📝 SQL Analysis — 29 Queries Across 4 Files

### 02_data_cleaning.sql (8 queries)
- NULL validation across all 5 tables
- Duplicate detection with business logic
- Date range validation with future date investigation
- Z-score anomaly flags

### 03_exploratory.sql (7 queries)
- Monthly user growth with cumulative window function
- Company size and industry distribution
- Acquisition channel breakdown
- Plan distribution with MRR concentration analysis
- Churn rate by plan type
- Event type and session duration analysis

### 04_kpi_queries.sql (6 queries)
- Monthly Recurring Revenue (MRR) trend
- Revenue by acquisition channel
- Average Revenue Per User (ARPU) by company size
- Monthly churn rate trend
- Feature adoption rate by plan tier
- Customer Lifetime Value (CLV) by plan

### 05_advanced_sql.sql (8 queries)
- **Cohort Retention Matrix** — 12-month retention tracking
- **Churn Risk Scoring** — Rule-based early warning system
- **RFM Segmentation** — 7-segment customer classification
- **Payment Anomaly Detection** — Statistical Z-score analysis
- **Feature Adoption vs Churn** — Correlation analysis
- **Early Churn Warning System** — 30-day silence window detection
- **MRR Movement Analysis** — Gained vs lost MRR waterfall
- **Revenue Cohort Analysis** — Lifetime revenue by signup month

---

## 📈 Tableau Dashboards (5 Dashboards)

### Dashboard 1 — Revenue Overview
- Net MRR trend line (24 months)
- Gained vs Lost MRR bar chart
- New customer acquisition trend

### Dashboard 2 — Churn Analysis
- Churn rate by plan with average reference line
- Active vs churned customers per plan (green/red)

### Dashboard 3 — Customer Segmentation
- RFM segment MRR distribution
- Revenue by industry breakdown (stacked by company size)

### Dashboard 4 — Product Usage
- Feature adoption by category (22 features)
- Average session duration by feature category

### Dashboard 5 — Payment Health
- MRR waterfall (gained, lost, net)
- Churned MRR trend with average reference line

---

## 🔍 Key SQL Concepts Demonstrated

```
✅ Window Functions      — SUM() OVER(), COUNT() OVER()
✅ CTEs                  — WITH clause for readable queries
✅ INNER & LEFT JOINs    — Multi-table analysis
✅ CASE Statements       — Scoring and segmentation logic
✅ Date Functions        — DATEDIFF, TIMESTAMPDIFF, DATE_FORMAT
✅ Statistical Functions — STDDEV, Z-score calculation
✅ Subqueries            — Nested and correlated
✅ Cohort Analysis       — Retention matrix construction
✅ RFM Analysis          — Recency, Frequency, Monetary scoring
✅ Anomaly Detection     — Z-score based flagging
```

---

## 🚀 How to Run This Project

### Prerequisites
- Python 3.x with `pandas`, `faker`, `mysql-connector-python`
- MySQL 8.0+
- Tableau Public or Tableau Desktop

### Step 1 — Generate Dataset
```bash
# Open and run generate_data.ipynb
# This creates all 5 CSVs in dataset/raw/
```

### Step 2 — Set Up Database
```sql
-- Run in MySQL Workbench
SOURCE sql_queries/01_create_tables.sql;
```

### Step 3 — Load Data
```bash
# Open and run load_data.ipynb
# Update MySQL password before running
# Loads all 677,179 rows into saas_churn_db
```

### Step 4 — Run SQL Analysis
```sql
-- Execute in order in MySQL Workbench
SOURCE sql_queries/02_data_cleaning.sql;
SOURCE sql_queries/03_exploratory.sql;
SOURCE sql_queries/04_kpi_queries.sql;
SOURCE sql_queries/05_advanced_sql.sql;
```

### Step 5 — View Dashboards
```
Open SaaS_Churn_Analytics.twbx in Tableau
All data is packaged inside the .twbx file
No additional setup required
```

---

## ⚠️ Important Notes

- Remove MySQL credentials from `load_data.ipynb` before sharing
- The `.twbx` file includes all processed CSVs — no separate data connection needed
- All data is fully synthetic — no real customer information used

---

## 👥 Team

This project was collaboratively built by a team of 4 data analysts.

---

**Om Naik**
- LinkedIn: [linkedin.com/in/om-naik-5200613b0](https://www.linkedin.com/in/om-naik-5200613b0/)
- GitHub: [github.com/omnaik21](https://github.com/omnaik21)

---

**Murali Manohara**
- LinkedIn: [linkedin.com/in/muralimanohara661](https://www.linkedin.com/in/muralimanohara661/)
- GitHub: [github.com/Murali-Manohara](https://github.com/Murali-Manohara)

---

**Kavya Radheshwar**
- LinkedIn: [linkedin.com/in/kavya-radheshwar-0b8003233](https://www.linkedin.com/in/kavya-radheshwar-0b8003233)
- GitHub: [github.com/kavyaradheshwar1](https://github.com/kavyaradheshwar1)

---

**Bhuvana S**
- LinkedIn: [linkedin.com/in/bhuvana-suresh-37137b351](https://www.linkedin.com/in/bhuvana-suresh-37137b351)
- GitHub: [github.com/bhuvana-s25](https://github.com/bhuvana-s25)

---

*Built as a collaborative portfolio project to demonstrate end-to-end data analytics skills across SQL, Python, and Tableau.*
