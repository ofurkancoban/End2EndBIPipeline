<h1 align="center">End-to-End Business Intelligence Solution</h1>

<div align="center">
  <img src="https://www.postgresql.org/media/img/about/press/elephant.png" alt="PostgreSQL" height="50"/>
  &nbsp;&nbsp;&nbsp;
  <img src="https://dka575ofm4ao0.cloudfront.net/pages-transactional_logos/retina/233858/logo.png" alt="Metabase" height="50" style="background: #f0f0f0; border-radius: 5px; padding: 2px;"/>
  &nbsp;&nbsp;&nbsp;
  <img src="https://upload.wikimedia.org/wikipedia/commons/c/c3/Python-logo-notext.svg" alt="Python" height="50"/>
  &nbsp;&nbsp;&nbsp;
  <img src="https://www.docker.com/wp-content/uploads/2022/03/vertical-logo-monochromatic.png" alt="Docker" height="50"/>
</div>

<div align="center">
  <b>PostgreSQL</b> | <b>Metabase</b> | <b>Python (ETL)</b> | <b>Docker</b>
</div>

<p align="center">

<img src="img/dashboard.gif" alt="Dashboard Preview" width="100%"/>

</p>

A comprehensive BI solution for analyzing credit card transactions, detecting fraud, and visualizing key performance indicators (KPIs) using **PostgreSQL**, **Metabase**, and **Python**.

## 🚀 Features

-   **Automated ETL Pipeline**: Extracts data from CSV/Kaggle, transforms it into a Star Schema, and loads it into PostgreSQL.
-   **Dockerized Stack**: Fully containerized environment for easy deployment.
-   **Fraud Detection**: Integrated logic to flag fraudulent transactions based on historical patterns.
-   **Metabase Dashboard**: auto-generated dashboard with 30+ KPIs covering Transaction Volume, Fraud Analysis, and Customer Risk.

## 🏗 Architecture

The project uses a containerized architecture with three main services:

1.  **PostgreSQL (`bi_postgres`)**: Stores the Star Schema data warehouse (Fact + Dimensions).
2.  **Metabase (`bi_metabase`)**: Provides the visualization layer and dashboard.
3.  **Data Importer (`bi_data_importer`)**: Python container for running ETL scripts.

## 🛠 Configuration

The project is configured via the `.env` file. Ensure this file exists in the root directory:

``` env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_DB=transaction_analytics
METABASE_URL=http://bi_metabase:3000
MB_ADMIN_EMAIL=admin@admin.com
MB_ADMIN_PASSWORD=Password123!
```

## 📦 Deployment

### Prerequisites

-   Docker Desktop installed and running.
-   **Data Source**: The project uses the `transactions-fraud-datasets` from Kaggle.
    -   **Option A (Automatic)**: The system will attempt to download the data if you provide Kaggle credentials (optional/advanced).
    -   **Option B (Manual - Recommended)**: Download `transactions-fraud-datasets.zip` from Kaggle and place it in the `data/` folder. The system will automatically detect and extract it.

### Method 1: Docker Compose (Recommended)

1.  **Start the services**:

    ``` bash
    docker compose up -d
    ```

2.  **Monitor Progress**: Follow the logs to see the ETL process:

    ``` bash
    docker logs -f bi_data_importer
    ```

3.  **Access Dashboard**: Once the logs show "ETL PIPELINE COMPLETE", visit:

    -   **URL**: <http://localhost:3000>
    -   **Email**: `admin@admin.com`
    -   **Password**: `Password123!`

### Method 2: Interactive Script

For a step-by-step interactive deployment:

``` bash
chmod +x deploy.sh
./deploy.sh
```

## 📊 Data Schema

The project follows a standard **Star Schema** design:

-   **Fact Table**: `fact_transactions` (Transactions, Fraud Stats)
-   **Dimension Tables**:
    -   `dim_client` (Demographics, Credit Score)
    -   `dim_card` (Card Details, Limits)
    -   `dim_merchant` (Merchant Location, MCC)

## 📂 Project Structure

-   `compose.yml`: Docker services definition.
-   `scripts/`: Python ETL (`etl_main.py`) and Dashboard Setup (`setup_dashboard.py`) scripts.
-   `postgres_init/`: SQL scripts for database initialization.
-   `data/`: Directory for input datasets (ignored by git).