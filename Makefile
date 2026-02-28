# PostgreSQL Data Warehouse ETL Makefile

DB_NAME ?= dwh_project
DB_USER ?= postgres

.PHONY: help up down setup ddl load_bronze load_silver run_all

help:
	@echo "==================================================================="
	@echo " PostgreSQL Data Warehouse Pipeline (Dockerized)"
	@echo "==================================================================="
	@echo "Available commands:"
	@echo "  make up            - Start the PostgreSQL Docker container"
	@echo "  make down          - Stop and remove the Docker container"
	@echo "  make setup         - Initialize database schemas"
	@echo "  make ddl           - Create tables and views for all layers"
	@echo "  make load_bronze   - Load raw CSV data into the bronze layer"
	@echo "  make load_silver   - Transform and load data into the silver layer"
	@echo "  make run_all       - Run the complete ETL pipeline (setup -> ddl -> loads)"
	@echo "==================================================================="

up:
	docker-compose up -d
	@echo "Waiting for postgres to be ready..."
	sleep 5

down:
	docker-compose down -v

setup:
	@echo "[+] Initializing Database Schemas..."
	docker exec -i dwh_postgres psql -U $(DB_USER) -d $(DB_NAME) -f /tmp/scripts/init_database.sql

ddl:
	@echo "[+] Setting up DDLs for Bronze, Silver, and Gold..."
	docker exec -i dwh_postgres psql -U $(DB_USER) -d $(DB_NAME) -f /tmp/scripts/bronze/ddl_bronze.sql
	docker exec -i dwh_postgres psql -U $(DB_USER) -d $(DB_NAME) -f /tmp/scripts/silver/ddl_silver.sql
	docker exec -i dwh_postgres psql -U $(DB_USER) -d $(DB_NAME) -f /tmp/scripts/gold/ddl_gold.sql
	@echo "[+] Setting up Loader Procedures..."
	docker exec -i dwh_postgres psql -U $(DB_USER) -d $(DB_NAME) -f /tmp/scripts/bronze/proc_load_bronze.sql
	docker exec -i dwh_postgres psql -U $(DB_USER) -d $(DB_NAME) -f /tmp/scripts/silver/proc_load_silver.sql

load_bronze:
	@echo "[+] Loading Bronze Layer (COPY from CSV)..."
	docker exec -i dwh_postgres psql -U $(DB_USER) -d $(DB_NAME) -c "CALL bronze.load_bronze();"

load_silver:
	@echo "[+] Loading Silver Layer (Data Cleansing and Transformation)..."
	docker exec -i dwh_postgres psql -U $(DB_USER) -d $(DB_NAME) -c "CALL silver.load_silver();"

run_all: up setup ddl load_bronze load_silver
	@echo "==================================================================="
	@echo "ETL Pipeline Completed Successfully!"
	@echo "You can now query the Gold Layer views."
	@echo "Login with: docker exec -it dwh_postgres psql -U postgres -d dwh_project"
	@echo "==================================================================="
