---
marp: true
theme: uncover
paginate: true
backgroundColor: #111
color: #f0f0f0
style: |
  section {
    font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, 'Open Sans', 'Helvetica Neue', sans-serif;
    background: linear-gradient(135deg, #0f2027 0%, #203a43 50%, #2c5364 100%);
    font-size: 24px;
    letter-spacing: -0.02em;
    text-align: left;
    padding: 40px;
  }
  h1 {
    color: #FFD166;
    font-weight: 800;
    font-size: 1.6em;
    text-shadow: 0 4px 10px rgba(255, 209, 102, 0.3);
    margin-bottom: 0.2em;
    text-align: center;
  }
  h2 {
    color: #2496ED;
    font-weight: 600;
    font-size: 1.2em;
    margin-bottom: 0.4em;
    text-align: center;
  }
  strong {
    color: #FFD166;
  }
  code {
    background-color: rgba(255,255,255,0.1);
    color: #2496ED;
    padding: 0.1em 0.3em;
    border-radius: 6px;
    font-family: 'Fira Code', monospace;
  }
  pre {
    background: rgba(0,0,0,0.4);
    border: 1px solid rgba(255,255,255,0.1);
    border-radius: 12px;
    padding: 15px;
    box-shadow: 0 10px 30px rgba(0,0,0,0.3);
  }
  .logos {
    display: flex;
    justify-content: center;
    align-items: center;
    gap: 50px;
    margin: 30px 0;
    background: rgba(255,255,255,0.05);
    padding: 20px;
    border-radius: 20px;
    backdrop-filter: blur(10px);
    box-shadow: 0 8px 32px 0 rgba(0, 0, 0, 0.3);
  }
  .logos img {
    height: 80px;
    transition: transform 0.3s ease;
  }
  ul {
    list-style-type: none;
    padding: 0;
  }
  li {
    margin-bottom: 6px;
    padding-left: 1.2em;
    position: relative;
  }
  li::before {
    content: "▹";
    color: #2496ED;
    position: absolute;
    left: 0;
    font-weight: bold;
  }
  /* Slide specific centering for cover */
  section.cover {
    text-align: center;
    display: flex;
    flex-direction: column;
    justify-content: center;
    align-items: center;
  }
---

<!-- _class: cover -->

# End-to-End BI Solution
## Credit Card Transaction Analytics

<div class="logos">
  <img src="https://www.postgresql.org/media/img/about/press/elephant.png" alt="PostgreSQL" />
  <img src="https://dka575ofm4ao0.cloudfront.net/pages-transactional_logos/retina/233858/logo.png" alt="Metabase" style="background: white; border-radius: 12px; padding: 8px;" />
  <img src="https://upload.wikimedia.org/wikipedia/commons/c/c3/Python-logo-notext.svg" alt="Python" />
  <img src="https://www.docker.com/wp-content/uploads/2022/03/vertical-logo-monochromatic.png" alt="Docker" />
</div>

**PostgreSQL** | **Metabase** | **Python (ETL)** | **Docker**

<br>

[github.com/ofurkancoban](https://github.com/ofurkancoban)

---

# Project Overview

**Objective:**
Analyze 13.3 million credit card transactions to identify fraud patterns, customer behavior, and business performance metrics.

**Key Goals:**
* **Fraud Detection:** Analyze fraud rates by category and location.
* **Customer Insights:** CLV, debt analysis, and demographic trends.
* **Performance:** High-performance data warehousing.
* **Automation:** Full Docker-based deployment (ETL + Viz).

---

# Technical Architecture

A modern, containerized BI pipeline:

1. **Extract & Transform (ETL)**
   * **Python (Pandas)**: Cleans and enriches raw CSV/JSON data.
   * **Automation**: Checks for new files and processes in chunks (100k rows/batch).

2. **Data Warehouse**
   * **PostgreSQL**: Stores data in a **Star Schema** for analytical performance.
   * **Database**: `transaction_analytics`.

3. **Visualization**
   * **Metabase**: Interactive dashboard with 30+ KPIs and charts.
   * **Automated Setup**: Dashboard layout created via Python API.

---

# ETL Pipeline Stages

Detailed breakdown of the data processing workflow:

1. **Extract**
   * Sources: `users.csv`, `cards.csv`, `transactions.csv`, `fraud_labels.json`.
   * Ingestion: Automated download via `entrypoint.sh` (450MB+).

2. **Transform**
   * **Cleaning**: Removal of currency symbols (`$`), timestamp parsing.
   * **Enrichment**: Mapping MCC codes to descriptions.
   * **Typing**: Casting columns to correct SQL types (Integer, Decimal).
   * **Logic**: Calculating fraud flags from `fraud_labels.json`.

3. **Load**
   * **Batch Insert**: Using `psycopg2.extras.execute_batch` for speed.
   * **Order**: Dimensions (`dim_client`) → Fact (`fact_transactions`).

---

# Data Quality & Cleaning

Ensuring analytical accuracy through rigorous preprocessing:

* **Currency Cleaning:**
  * Removed `$` symbols and `,` separators to enable numerical calc.
  * *Impact:* Enabled aggregations on `amount`, `yearly_income`.

* **Timestamp Standardization:**
  * Parsed mixed formats into standard PostgreSQL `TIMESTAMP`.
  * *Impact:* Accurate time-series analysis (e.g., Daily Fraud Trends).

* **Handling Missing Values:**
  * Identified and filtered `NaN` values in critical columns.
  * *Impact:* Prevented SQL insertion errors and skewed averages.

---

# Data Model: Star Schema

Centralized design for analytical efficiency.

**Fact Table:** `fact_transactions`
* **Measures**: `amount`, `is_fraud`
* **Keys**: `client_id`, `card_id`, `merchant_id`

**Dimension Tables:**
* `dim_client`: Demographics (Age, Score)
* `dim_card`: Card Details (Limit, Brand)
* `dim_merchant`: Context (Location, MCC)

---

<!-- _class: cover -->

![width:900px](star_schema.png)

---

# Key Insights: Fraud Analysis

**1. High-Risk Categories (MCC)**
* Certain merchant categories show significantly higher fraud rates.
* Verified using `vw_fraud_by_category`.

**2. Geographic Hotspots**
* Fraud distribution across states visualized in Metabase.
* Metric: `Fraud %` vs `Total Volume`.

**3. Customer Risk Profiles**
* Correlation between **Credit Score** and **Fraud Susceptibility**.
* Analysis of "Card on Dark Web" vs "Actual Fraud Events".

---

# KPIs & Custom Metrics

Standard and measured business performance indicators:

* **Standard KPIs:**
  * **Revenue:** Sum of valid transaction amounts.
  * **Volume:** Count of processed payments.
  * **Fraud Rate:** % of fraud transactions.

* **Custom Calculated Metrics:**
  * **Income per Card:** `Yearly Income / Num Cards` (Credit reliance).
  * **Debt Ratio:** `Total Debt / Yearly Income` (Default probability).
  * **CLV Score:** `(Income * Age) / Total Debt` (Long-term value).

---

# Dashboard Highlights

The **Financial Transactions Analytics** dashboard includes 32 cards:

* **Business Health:** Total Volume, Transaction Counts (Year/Month/Week).
* **Risk Metrics:** Top 10 Debt Holders, Refund Rates for Dept Stores.
* **Customer Value:** CLV (Customer Lifetime Value) scoring.
* **Demographics:** Income vs. Credit Limit, Gender-based spending.

---

# Deployment & Automation

**One-Click Start:**

```bash
docker compose up -d
```

**What happens?**

1. **Docker Compose** spins up Postgres, Metabase, and Data Importer.
2. **Data Importer** downloads 450MB+ dataset automatically.
3. **ETL Script** processes 13M rows → PostgreSQL.
4. **Dashboard Script** configures Metabase connection and builds 32 charts.
5. **Ready:** User logs in to `localhost:3000`.

---

<!-- _class: cover -->

# Conclusion & Future Work

**Achievements:**
* Built a scalable, automated BI solution.
* Solved data quality issues (cleaning currencies, timestamps).
* Delivered actionable insights on fraud.

**Future Improvements:**
* Real-time streaming (Kafka/Spark).
* Machine Learning model integration for predictive fraud detection.

---

<!-- _class: cover -->

# Thank You!

**Questions?**
