# End-to-End Customer Churn and Revenue Analysis

A comprehensive business intelligence solution for analyzing customer churn patterns and monthly recurring revenue (MRR) impact in a telecommunications company. This project demonstrates a complete data pipeline from raw CSV ingestion through SQL-based data warehousing to interactive Power BI dashboards.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Business Problem](#business-problem)
3. [Dataset Description](#dataset-description)
4. [Data Modeling](#data-modeling)
5. [KPI Calculations](#kpi-calculations)
6. [Key Metrics and KPIs](#key-metrics-and-kpis)
7. [Power BI Dashboard](#power-bi-dashboard)
8. [Insights and Findings](#insights-and-findings)
9. [Recommendations](#recommendations)
10. [Tools and Technologies](#tools-and-technologies)
11. [Project Structure](#project-structure)
12. [How to Run and Reproduce](#how-to-run-and-reproduce)
13. [Future Improvements](#future-improvements)
14. [Contact and Portfolio](#contact-and-portfolio)

---

## Project Overview

This project presents a full-cycle business intelligence solution designed to help telecommunications executives understand customer churn dynamics and their financial implications. The solution spans the entire data lifecycle:

- **Data Ingestion**: Raw CSV data is loaded into Microsoft SQL Server.
- **Data Transformation**: A staging layer cleanses, transforms, and engineers features for analysis.
- **Data Warehousing**: A star schema is implemented with dimension and fact tables for optimized analytical queries.
- **ETL Process**: Dimension tables are populated with unique attribute combinations, and the fact table is loaded with transactional metrics.
- **Visualization**: Power BI connects to the data warehouse, providing interactive dashboards for executive decision-making.

The primary goal is to enable stakeholders to identify high-risk customer segments, quantify revenue at risk, and derive actionable strategies to reduce churn.

---

## Business Problem

### Context

Customer churn is one of the most critical challenges facing telecommunications companies. Acquiring new customers is significantly more expensive than retaining existing ones. Understanding why customers leave and which segments are most at risk allows businesses to:

- Prioritize retention efforts on high-value customers.
- Design targeted interventions for at-risk segments.
- Optimize marketing and customer success budgets.
- Forecast revenue more accurately by understanding churn-driven revenue leakage.

### Problem Statement

The telecommunications company needs to answer the following key questions:

1. **What is the overall churn rate, and how much monthly recurring revenue (MRR) is being lost?**
2. **Which customer segments (by tenure, contract type, internet service, payment method) exhibit the highest churn rates?**
3. **Are there patterns in customer demographics or service subscriptions that correlate with churn?**
4. **What actionable strategies can be implemented to reduce churn in high-risk segments?**

This project provides a data-driven approach to answering these questions through structured data analysis and interactive visualizations.

---

## Dataset Description

### Source

The dataset used is the **IBM Telco Customer Churn** dataset, a widely recognized dataset for churn analysis.

**File**: `data/WA_Fn-UseC_-Telco-Customer-Churn.csv`

### Dataset Overview

| Attribute         | Description                                                                 |
|-------------------|-----------------------------------------------------------------------------|
| **Rows**          | 7,043 customer records                                                      |
| **Columns**       | 21 attributes covering demographics, services, billing, and churn status    |

### Column Descriptions

| Column Name       | Data Type   | Description                                                                                     |
|-------------------|-------------|-------------------------------------------------------------------------------------------------|
| customerID        | String      | Unique identifier for each customer                                                             |
| gender            | String      | Customer gender (Male/Female)                                                                   |
| SeniorCitizen     | Integer     | Indicates if customer is a senior citizen (1 = Yes, 0 = No)                                     |
| Partner           | String      | Whether the customer has a partner (Yes/No)                                                     |
| Dependents        | String      | Whether the customer has dependents (Yes/No)                                                    |
| tenure            | Integer     | Number of months the customer has stayed with the company                                       |
| PhoneService      | String      | Whether the customer has phone service (Yes/No)                                                 |
| MultipleLines     | String      | Whether the customer has multiple lines (Yes/No/No phone service)                               |
| InternetService   | String      | Type of internet service (DSL/Fiber optic/No)                                                   |
| OnlineSecurity    | String      | Whether online security is enabled (Yes/No/No internet service)                                 |
| OnlineBackup      | String      | Whether online backup is enabled (Yes/No/No internet service)                                   |
| DeviceProtection  | String      | Whether device protection is enabled (Yes/No/No internet service)                               |
| TechSupport       | String      | Whether tech support is enabled (Yes/No/No internet service)                                    |
| StreamingTV       | String      | Whether streaming TV is enabled (Yes/No/No internet service)                                    |
| StreamingMovies   | String      | Whether streaming movies is enabled (Yes/No/No internet service)                                |
| Contract          | String      | Contract term (Month-to-month/One year/Two year)                                                |
| PaperlessBilling  | String      | Whether paperless billing is enabled (Yes/No)                                                   |
| PaymentMethod     | String      | Payment method (Electronic check/Mailed check/Bank transfer/Credit card)                        |
| MonthlyCharges    | Decimal     | Monthly charges billed to the customer                                                          |
| TotalCharges      | Decimal     | Total charges accumulated over the customer's tenure                                            |
| Churn             | String      | Whether the customer churned (Yes/No)                                                           |

---

## Data Modeling

### Data Warehouse Architecture

The project implements a **star schema** optimized for analytical queries. The schema separates descriptive attributes (dimensions) from measurable facts.

### Entity-Relationship Diagram

```text
                    +------------------+
                    |   dim_customer   |
                    +------------------+
                    | customer_key (PK)|
                    | customerID       |
                    | gender           |
                    | SeniorCitizen    |
                    | Partner          |
                    | Dependents       |
                    +--------+---------+
                             |
                             |
+------------------+         |         +------------------+
|    dim_plan      |         |         |   dim_payment    |
+------------------+         |         +------------------+
| plan_key (PK)    |         |         | payment_key (PK) |
| Contract         |         |         | PaymentMethod    |
| InternetService  |         |         | PaperlessBilling |
| OnlineSecurity   |         |         +--------+---------+
| OnlineBackup     |         |                  |
| DeviceProtection |         |                  |
| TechSupport      |         |                  |
| StreamingTV      |         |                  |
| StreamingMovies  |         |                  |
+--------+---------+         |                  |
         |                   |                  |
         |    +--------------+------------------+
         |    |
         v    v
    +----+----+----+----+----+----+----+----+
    |        fact_customer_churn            |
    +---------------------------------------+
    | customer_key (FK)                     |
    | plan_key (FK)                         |
    | payment_key (FK)                      |
    | tenure                                |
    | tenure_segment                        |
    | MonthlyCharges                        |
    | TotalCharges                          |
    | is_churned                            |
    +---------------------------------------+
```

### Dimension Tables

| Table Name   | Purpose                                       | Key Attributes                                                                                                                |
|--------------|-----------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------|
| dim_customer | Stores customer demographic information       | customerID, gender, SeniorCitizen, Partner, Dependents                                                                        |
| dim_plan     | Stores subscription and service plan details  | Contract, InternetService, OnlineSecurity, OnlineBackup, DeviceProtection, TechSupport, StreamingTV, StreamingMovies          |
| dim_payment  | Stores payment and billing method information | PaymentMethod, PaperlessBilling                                                                                               |

### Fact Table

| Table Name          | Purpose                                        | Measures                                                         |
|---------------------|------------------------------------------------|------------------------------------------------------------------|
| fact_customer_churn | Central table containing transactional metrics | tenure, tenure_segment, MonthlyCharges, TotalCharges, is_churned |

### Feature Engineering

A key transformation applied during the staging phase is **tenure segmentation**. This feature categorizes customers into meaningful cohorts for trend analysis:

| Tenure Range    | Segment Label  |
|-----------------|----------------|
| 0-6 months      | 0-6 Months     |
| 7-12 months     | 6-12 Months    |
| 13-24 months    | 1-2 Years      |
| 25-48 months    | 2-4 Years      |
| 49+ months      | Over 4 Years   |

---

## KPI Calculations

The following DAX measures are implemented in Power BI to calculate key performance indicators. These are defined in `measures.dax`:

### Total Customers

Counts the distinct number of customers in the dataset.

```dax
Total Customers = DISTINCTCOUNT(fact_customer_churn[customer_key])
```

### Churned Customers

Counts customers who have churned (is_churned = 1).

```dax
Churned Customers = CALCULATE([Total Customers], fact_customer_churn[is_churned] = 1)
```

### Churn Rate

Calculates the percentage of customers who churned.

```dax
Churn Rate = DIVIDE([Churned Customers], [Total Customers], 0)
```

### Total MRR (Monthly Recurring Revenue)

Sums all monthly charges across the customer base.

```dax
Total MRR = SUM(fact_customer_churn[MonthlyCharges])
```

### Churned MRR

Calculates the monthly revenue lost due to churned customers.

```dax
Churned MRR = CALCULATE([Total MRR], fact_customer_churn[is_churned] = 1)
```

### MRR at Risk Percentage

Calculates the proportion of total MRR that has been lost to churn.

```dax
MRR at Risk % = DIVIDE([Churned MRR], [Total MRR], 0)
```

---

## Key Metrics and KPIs

Based on the analysis, the following key metrics were derived:

| Metric               | Value         | Description                                                      |
|----------------------|---------------|------------------------------------------------------------------|
| Total Customers      | 7,043         | Total number of unique customers in the dataset                  |
| Churn Rate           | 26.54%        | Percentage of customers who have churned                         |
| Total MRR            | $456.12K      | Total monthly recurring revenue across all customers             |
| Churned MRR          | $139.13K      | Monthly revenue lost due to customer churn                       |
| MRR at Risk          | 30.5%         | Proportion of revenue attributable to churned customers          |

### Churn Rate by Tenure Segment

| Tenure Segment   | Churn Rate |
|------------------|------------|
| 0-6 Months       | 52.94%     |
| 6-12 Months      | 35.89%     |
| 1-2 Years        | 28.71%     |
| 2-4 Years        | 20.39%     |
| Over 4 Years     | 9.51%      |

### Churn Rate by Internet Service Type

| Internet Service | Churn Rate |
|------------------|------------|
| Fiber Optic      | 41.89%     |
| DSL              | 18.96%     |
| No Internet      | 7.40%      |

### Churn Rate by Payment Method

| Payment Method             | Churn Rate |
|----------------------------|------------|
| Electronic Check           | 45.29%     |
| Mailed Check               | 19.11%     |
| Bank Transfer (Automatic)  | 16.71%     |
| Credit Card (Automatic)    | 15.24%     |

---

## Power BI Dashboard

The Power BI report (`End-to-End_Customer_Churn_Solution.pbix`) provides an interactive executive dashboard for exploring churn metrics.

### Dashboard Features

1. **KPI Cards**: Display key metrics including Churn Rate, Total Customers, Total MRR, and Churned MRR.
2. **Slicers**: Interactive filters for Contract Type and Internet Service Type.
3. **Churn Rate Trend by Tenure**: Line chart showing how churn rate decreases as customer tenure increases.
4. **Churn Rate by Internet Service**: Bar chart comparing churn rates across service types.
5. **Payment Method Decomposition**: Decomposition tree for analyzing churn breakdown by payment method and internet service.
6. **Monthly Charges vs. Tenure Scatter Plot**: Visualizes the relationship between monthly charges, tenure, and churn status.
7. **Customer Detail Table**: Lists individual customer records with key attributes.

### Dashboard Screenshots

#### Executive Churn Overview - Main Screen

![Executive Churn Overview](figures/overview_screen.jpg)

#### Customer Deep Dive Screen

![Customer Deep Dive](figures/customer-deep-dive-screen.jpg)

---

## Insights and Findings

### Key Insight 1: New Customers Are at Highest Risk

Customers in the **0-6 Months** tenure segment exhibit a churn rate of **52.94%**, more than five times higher than customers with over 4 years of tenure (9.51%). This indicates that the onboarding experience and early customer engagement are critical retention factors.

### Key Insight 2: Fiber Optic Customers Churn at Higher Rates

Despite being the premium internet service, **Fiber Optic** customers have a **41.89%** churn rate, compared to **18.96%** for DSL and **7.40%** for customers without internet service. This could indicate service quality issues, pricing dissatisfaction, or competitive pressure in the fiber market.

### Key Insight 3: Electronic Check Users Are the Riskiest Segment

Customers paying via **Electronic Check** have a **45.29%** churn rate, significantly higher than those using automatic payment methods (15-17%). This suggests that customers who do not commit to automatic payments may be less engaged or more likely to reconsider their subscription monthly.

### Key Insight 4: Month-to-Month Contracts Drive Churn

Customers on **Month-to-Month** contracts represent the majority of churned customers. The lack of contractual commitment makes it easier for customers to leave when dissatisfied or when competitors offer better deals.

### Key Insight 5: Revenue Impact Is Significant

With **$139.13K** in monthly revenue lost to churn (30.5% of total MRR), the financial impact is substantial. Reducing churn by even a few percentage points could result in significant revenue recovery.

---

## Recommendations

Based on the analysis, the following strategic recommendations are proposed:

### 1. Enhance Onboarding Experience

- Implement a structured 90-day onboarding program for new customers.
- Provide proactive customer success outreach during the first 6 months.
- Offer incentives for customers to stay beyond the critical first 6 months.

### 2. Investigate Fiber Optic Service Issues

- Conduct customer satisfaction surveys specifically for Fiber Optic subscribers.
- Analyze service quality metrics (uptime, speed consistency, support tickets).
- Consider competitive pricing analysis for fiber services.

### 3. Promote Automatic Payment Methods

- Offer discounts or incentives for customers who switch to automatic payments.
- Highlight the convenience and reliability of automatic billing during signup.
- Consider a small price increase for Electronic Check payments to incentivize switching.

### 4. Encourage Longer Contract Terms

- Offer meaningful discounts for 1-year and 2-year contracts.
- Create loyalty programs that reward long-term commitment.
- Bundle additional services at discounted rates for contract customers.

### 5. Implement Predictive Churn Models

- Use machine learning to identify at-risk customers before they churn.
- Trigger automated retention campaigns based on risk scores.
- Personalize retention offers based on customer value and preferences.

---

## Tools and Technologies

| Category            | Tool/Technology                                                      |
|---------------------|----------------------------------------------------------------------|
| Database            | Microsoft SQL Server                                                 |
| Database Client     | DBeaver                                                              |
| Query Language      | T-SQL (Transact-SQL)                                                 |
| Visualization       | Microsoft Power BI Desktop                                           |
| DAX                 | Data Analysis Expressions for Power BI measures                      |
| Data Source         | IBM Telco Customer Churn Dataset (CSV)                               |

---

## Project Structure

```text
Business - Churn & Revenue Analysis/
|
|-- data/
|   |-- WA_Fn-UseC_-Telco-Customer-Churn.csv    # Raw dataset (7,043 records)
|
|-- SQL_queries/
|   |-- 01_raw_table_creation.sql               # Creates raw_telco_churn table for CSV import
|   |-- 02_Staging_and_Transformation.sql       # Creates staging table with data cleansing and feature engineering
|   |-- 03_Star_Schema_DDL.sql                  # Defines dimension and fact tables (star schema)
|   |-- 04_Data_Loading_ETL.sql                 # Populates dimension and fact tables from staging
|
|-- figures/
|   |-- overview_screen.jpg                     # Main dashboard screenshot
|   |-- customer-deep-dive-screen.jpg           # Detailed customer analysis screenshot
|
|-- End-to-End_Customer_Churn_Solution.pbix     # Power BI report file
|-- measures.dax                                 # DAX measures used in Power BI
|-- README.md                                    # Project documentation (this file)
```

### SQL Query Descriptions

| File Name                           | Purpose                                                                                                                          |
|-------------------------------------|----------------------------------------------------------------------------------------------------------------------------------|
| `01_raw_table_creation.sql`         | Creates the `raw_telco_churn` table with all columns as NVARCHAR for flexible CSV import.                                        |
| `02_Staging_and_Transformation.sql` | Creates `stg_telco_churn` with data type conversions, null handling, binary churn flag, and tenure segmentation.                 |
| `03_Star_Schema_DDL.sql`            | Defines the star schema: `dim_customer`, `dim_plan`, `dim_payment`, and `fact_customer_churn`.                                   |
| `04_Data_Loading_ETL.sql`           | Truncates existing data for idempotency, populates dimensions with distinct values, and loads the fact table with joined keys.   |

---

## How to Run and Reproduce

### Prerequisites

- Microsoft SQL Server (2017 or later recommended)
- DBeaver or SQL Server Management Studio (SSMS)
- Microsoft Power BI Desktop

### Step-by-Step Instructions

#### Step 1: Set Up the Database

1. Open your SQL client (DBeaver or SSMS).
2. Create a new database named `TelcoChurn`:

   ```sql
   CREATE DATABASE TelcoChurn;
   ```

#### Step 2: Execute SQL Scripts in Order

Run the following scripts in sequence:

1. **Create Raw Table**:
   Execute `SQL_queries/01_raw_table_creation.sql` to create the raw data table.

2. **Import CSV Data**:
   Use the SQL Server Import Wizard or a BULK INSERT command to load `data/WA_Fn-UseC_-Telco-Customer-Churn.csv` into `raw_telco_churn`.

   Example BULK INSERT (adjust file path as needed):

   ```sql
   BULK INSERT raw_telco_churn
   FROM 'C:\path\to\WA_Fn-UseC_-Telco-Customer-Churn.csv'
   WITH (
       FIRSTROW = 2,
       FIELDTERMINATOR = ',',
       ROWTERMINATOR = '\n',
       TABLOCK
   );
   ```

3. **Create Staging Table**:
   Execute `SQL_queries/02_Staging_and_Transformation.sql` to create the staging table with transformations.

4. **Create Star Schema**:
   Execute `SQL_queries/03_Star_Schema_DDL.sql` to create dimension and fact tables.

5. **Load Data into Star Schema**:
   Execute `SQL_queries/04_Data_Loading_ETL.sql` to populate all tables.

#### Step 3: Open Power BI Report

1. Open `End-to-End_Customer_Churn_Solution.pbix` in Power BI Desktop.
2. Update the data source connection to point to your SQL Server instance.
3. Refresh the data to load the latest records.

#### Step 4: Explore the Dashboard

- Use the slicers to filter by Contract Type and Internet Service Type.
- Hover over charts for detailed tooltips.
- Drill down into the decomposition tree for payment and service breakdowns.

---

## Future Improvements

1. **Predictive Modeling**: Integrate Python or R scripts to build machine learning models for churn prediction.

2. **Customer Lifetime Value (CLV)**: Add CLV calculations to prioritize high-value customers for retention efforts.

3. **Real-Time Data Pipeline**: Implement a streaming data pipeline using Azure Data Factory or Databricks for near-real-time dashboards.

4. **Cohort Analysis**: Add cohort-based retention analysis to track customer behavior over time.

5. **A/B Testing Framework**: Implement a framework to measure the effectiveness of retention interventions.

6. **Automated Alerts**: Set up Power BI alerts to notify stakeholders when churn rate exceeds thresholds.

7. **Customer Segmentation**: Use clustering algorithms (K-Means, RFM) to create more granular customer segments.

---

## Contact and Portfolio

### Ali Kagan Mart

| Platform  | Link                                                                  |
|-----------|-----------------------------------------------------------------------|
| LinkedIn  | [linkedin.com/in/kaganmart9](https://www.linkedin.com/in/kaganmart9/) |
| Portfolio | [kaganmart9.github.io](https://kaganmart9.github.io/)                 |
| GitHub    | [github.com/kaganmart9](https://github.com/kaganmart9)                |

---

This project demonstrates end-to-end data engineering and business intelligence skills, from raw data ingestion and SQL-based data warehousing to interactive Power BI dashboards for executive decision-making.
