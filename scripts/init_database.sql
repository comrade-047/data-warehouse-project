/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'dataware_house'.
    If it already exists, it is dropped and recreated.
    Then it creates three schemas: bronze, silver, and gold.

WARNING:
    Running this script will drop the entire 'dataware_house' database.
    All data will be permanently deleted.
*/

USE mysql;
-- Drop and recreate the 'DataWarehouse' database
DROP DATABASE IF EXISTS dataware_house;

CREATE DATABASE dataware_house;

-- Select the database
USE dataware_house;

-- Create schemas: bronze, silver, gold
CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;


