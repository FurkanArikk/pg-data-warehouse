# ETL Pipeline & Data Warehouse Project (PostgreSQL + Docker)

Welcome to the **PostgreSQL Data Warehouse Project**! 🚀  

This repository contains a fully containerized **End-to-End ETL Pipeline** and a traditional Data Warehouse designed around the **Medallion Architecture**. It utilizes **PostgreSQL**, **PL/pgSQL** for Stored Procedures, and the native **COPY** command for highly efficient bulk data imports. The entire pipeline, from raw files to analytics endpoints, is orchestrated elegantly using a **Makefile**.

---

## 🏗️ Data Architecture (Medallion Approach)

The pipeline is modeled to gradually refine data quality through three isolated layers:

*   **🥉 Bronze Layer (Raw Data):** Ingests raw data directly from CSV sources (CRM and ERP datasets) into staging tables. The data retains its native formatting and structure. Uses the `COPY` command for fast injection.
*   **🥈 Silver Layer (Cleansed Data):** Consolidates and structures raw data. This step addresses missing values, applies necessary date/string formatting, and standardizes structure using robust `PL/pgSQL` transformations.
*   **🥇 Gold Layer (Analytics Ready):** Models the Silver data into a **Star Schema** using database Views. It includes `Dimensions` (Products, Customers) and `Facts` (Sales) fully enriched with surrogate keys (`ROW_NUMBER()`) ready for BI tools and Analytics queries.

---

## 📂 Repository Structure

```text
├── datasets/
│   ├── source_crm/                     # Customer Relationship Management CSV datasets
│   └── source_erp/                     # Enterprise Resource Planning CSV datasets
├── scripts/
│   ├── init_database.sql               # Creates root schemas: bronze, silver, gold
│   ├── bronze/                         # Bronze Layer DDL and COPY ingestion procedures
│   ├── silver/                         # Silver Layer DDL and Transformation procedures
│   └── gold/                           # Gold Layer Dimensions and Fact Views (Star Schema)
├── docker-compose.yml                  # Spins up a local isolated PostgreSQL instance
└── Makefile                            # Orchestrates the ETL pipeline commands
```

---

## 🚀 Prerequisites

To run this project locally, all you need is:
1. **Docker** and **Docker Compose** installed on your system.
2. **Make** installed (Usually pre-installed on Linux/Mac).

You **do not** need a local PostgreSQL database installed on your machine.

---

## ⚙️ How to Run the Project

Running the data pipeline is handled by `make` commands. You can trigger the operations individually or execute everything at once.

### Option 1: Run Everything Instantly (Recommended)

To spin up the database, create schemas, import data, and populate all analytical views in a single step, simply run:

```bash
make run_all
```

*What this does:*
1. Starts the `postgres:15-alpine` container.
2. Runs the `setup` command to initialize PostgreSQL schemas.
3. Runs the `ddl` command to build Bronze/Silver tables and Gold views.
4. Executes the data imports (`load_bronze`) using the `COPY` command.
5. Initiates the transformation process (`load_silver`) into the refined data models.

### Option 2: Run Step-by-Step (For Learning/Debugging)

If you prefer to see the pipeline progress step-by-step:

1. **Spin up the Database container:**
   ```bash
   make up
   ```
2. **Initialize Schemas (bronze, silver, gold):**
   ```bash
   make setup
   ```
3. **Build Table & View definitions:**
   ```bash
   make ddl
   ```
4. **Ingest Raw CSV Files into Bronze Layer:**
   ```bash
   make load_bronze
   ```
5. **Cleanse and Transform Data into Silver Layer:**
   ```bash
   make load_silver
   ```

*(When you are completely finished testing, you can shut down and clean up the container by running `make down`)*

---

## 📊 Verifying the Analytics Data (Gold Layer)

Once the pipeline completes, you can dive straight into your Star Schema!

1. Log into the PostgreSQL container interactive terminal:
```bash
docker exec -it dwh_postgres psql -U postgres -d dwh_project
```

2. Query your Facts and Dimensions:
```sql
-- See the top 10 recent Sales
SELECT * FROM gold.fact_sales LIMIT 10;

-- Analyze Customers
SELECT * FROM gold.dim_customers LIMIT 5;
```

---
**Enjoy diving into your brand new PostgreSQL Data Warehouse!**
