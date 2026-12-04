# 📊 Data Warehouse and Analytics Project
Welcome to the **Data warehouse and Analytics project** repository!🚀
This Project demonstrates a comprehensive data warehousing and analytics solutions, from building a data warehouse to generating actionable insights. Designed as a portfolio project highlights industry best practices in data engineering and analytics.

## 🚀 Project Requirements

### Building the Data Warehouse (Data Engineering)

### Objective
Develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.

### Specifications
- **Data Sources**: Import data from two source systems (ERP and CRM) provided as CSV files.
- **Data Quality**: Cleanse and resolve data quality issues prior to analysis.
-  **Integration**: Combine both sources into a single, user-friendly data model designed for analytical queries.
- **Scope**: Focus on the latest dataset only; historization of data is not required.
- **Documentation**: Provide clear documentation of the data model to support both business stakeholders and analytics teams.
- **BI**: Analytics & Reporting (Data Analysis)

---

### Objective
Develop SQL-based analytics to deliver detailed insights into:
- **Customer Behavior**
- **Product Performance**
- **Sales Trends**

These insights empower stakeholders with key business metrics, enabling strategic decision-making.

---

## 🏗️ Data Architecture

The data architecture for this project follows Medallion Architecture **Bronze**, **Silver**, and **Gold** layers:

1. **Bronze Layer**: Stores raw data as-is from the source systems. Data is ingested from CSV Files into SQL Server Database.
2. **Silver Layer**: This layer includes data cleansing, standardization, and normalization processes to prepare data for analysis.
3. **Gold Layer**: Houses business-ready data modeled into a star schema required for reporting and analytics.

---

## 📖 Project Overview

In this project, you:

1. **Design the architecture:** a modern data warehouse with three layers, bronze, silver and gold.
2. **Build the ETL pipelines:** load the source files and move the data through the layers.
3. **Model the data:** facts and dimensions, ready for reports.
4. **Analyze it:** answer business questions with SQL.

---

## 🤝 Acknowledgements 

This project is inspired by and followed by the SQL course by [data with baraa](https://www.youtube.com/@datawithbaraa).

Special thanks to baraa for providing excellent educational content and guidance on Medallion Architecture (bronze, silver, and gold layers).

This repository is maintained for educational purposes, with my own learning, implementation, and understanding of the concepts.

## 👋 About Me

Hi, I'm Mann! I'm a Computer Science graduate passionate about Data Analytics and SQL.

I'm currently building my skills in SQL, Excel, and Power BI, with a strong interest in data cleaning, data transformation, and data visualization.

I enjoy learning new technologies, solving problems, and working on practical projects to improve my analytical skills.

I'm continuously learning and working towards becoming a skilled Data Analyst.
