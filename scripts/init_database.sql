/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script sets up three schemas within the database: 
    'bronze', 'silver', and 'gold'.
	
    Note: In PostgreSQL, you must create the database first 
    (e.g., CREATE DATABASE DataWarehouse;) and connect to it 
    before running this script to create the schemas.
=============================================================
*/

-- Create Schemas
CREATE SCHEMA IF NOT EXISTS bronze;

CREATE SCHEMA IF NOT EXISTS silver;

CREATE SCHEMA IF NOT EXISTS gold;
