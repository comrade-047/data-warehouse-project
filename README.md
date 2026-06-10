# Data Warehouse & Analytics Project

## Overview

This project was built as part of my learning journey in Data Engineering and Analytics. The goal was to gain hands-on experience designing and implementing a modern data warehouse using SQL Server while following industry-standard data warehousing practices.

Throughout this project, I worked on data ingestion, transformation, modeling, and analytical reporting using a layered architecture approach. The project simulates a real-world scenario where data from multiple source systems is consolidated into a centralized warehouse for business analysis.

---

## What I Learned

During this project, I gained practical experience with:

* Data Warehouse Architecture
* ETL Pipeline Development
* Data Cleansing and Transformation
* Dimensional Data Modeling
* Star Schema Design
* SQL-Based Analytics
* Data Documentation and Cataloging
* Data Quality Validation

---

## Project Architecture

The project follows the **Medallion Architecture** approach:

### Bronze Layer

* Stores raw ERP and CRM data imported from source CSV files.
* Preserves source data with minimal modifications.

### Silver Layer

* Cleanses, standardizes, and transforms raw data.
* Handles data quality issues and prepares datasets for analysis.

### Gold Layer

* Creates business-ready analytical models.
* Implements fact and dimension tables using a star schema design.

---

## Project Structure

```text
data-warehouse-project/
│
├── datasets/
│
├── docs/
│   ├── ETL.png
│   ├── data_architecture.png
│   ├── data_flow.png
│   ├── data_integration.png
│   ├── data_models.png
│
├── scripts/
│   ├── bronze/
│   ├── silver/
│   ├── gold
│   ├── init_database.sql
│
├── README.md
```

---

## Key Tasks Performed

### Data Ingestion

* Imported ERP and CRM datasets into SQL Server.
* Organized source data within the Bronze layer.

### Data Transformation

* Cleaned inconsistent records.
* Standardized formats and resolved data quality issues.
* Prepared datasets for analytical processing.

### Data Modeling

* Designed dimension and fact tables.
* Implemented a star schema for efficient reporting.

### Analytics

* Generated SQL-based reports and business insights.
* Analyzed customer behavior, product performance, and sales trends.

### Documentation

* Created architecture diagrams, data flow diagrams, and data catalogs.
* Documented naming conventions and modeling decisions.

---

## Technologies Used

* SQL
* Draw.io
* Git & GitHub

---

## Learning Outcomes

By completing this project, I developed a stronger understanding of:

* Modern Data Warehouse Design
* ETL Development Workflows
* Data Modeling Techniques
* Analytical Data Structures
* SQL-Based Reporting
* End-to-End Data Engineering Processes

---

## Project Purpose

This project was built primarily for learning and practice. It helped me understand how raw operational data can be transformed into business-ready datasets through a structured data warehouse architecture.

As I continue learning Data Engineering and Analytics, I plan to expand this project with additional automation, testing, and reporting capabilities.
