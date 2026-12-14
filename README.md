# Online Retail Data Platform

An end-to-end data engineering capstone project focused on building a data platform for an online retail business using Python, PostgreSQL, Supabase, and dbt.

## 1. Project Overview

This project involves developing an end-to-end data pipeline that extracts data from an online retail source database, loads it into a data warehouse, and transforms it into structured analytical models using dbt.

The platform is designed to support business intelligence and data-driven decision-making by providing clean, reliable, and organized data for analysing sales performance, customer behaviour, product performance, regional sales, and payment activities.

The project brings together key data engineering concepts, including data extraction, data loading, data transformation, data modelling, data quality testing, and SQL analysis.

## 2. Project Objectives

The main objectives of this project are to:

- Extract data from the source PostgreSQL database.
- Load extracted data into a data warehouse.
- Clean, standardize, and transform raw data using dbt.
- Develop modular staging, intermediate, and mart models.
- Implement data quality tests to ensure data reliability.
- Design an analytical data warehouse structure.
- Perform SQL analysis to answer key business questions.
- Generate useful insights to support business decisions.

## 3. Technology Stack

The project uses the following tools and technologies:

| Technology | Purpose |
|---|---|
| Python | Data extraction and loading |
| pandas | Data handling and processing |
| SQLAlchemy | Database connectivity |
| PostgreSQL | Relational database and warehouse storage |
| Supabase | Hosted PostgreSQL database platform |
| dbt | Data transformation, modelling, and testing |
| SQL | Data querying and business analysis |
| Git | Version control |
| GitHub | Project hosting and collaboration |

## 4. Project Architecture

The platform follows an extract, load, and transform (ELT) approach.

The data moves through the following stages:

1. **Source Database:** Retail data is stored in a PostgreSQL database hosted on Supabase.
2. **Extraction:** Python is used to extract data from the source database.
3. **Loading:** Extracted data is loaded into the warehouse staging layer.
4. **Transformation:** dbt transforms and organizes the raw data into analytical models.
5. **Data Testing:** dbt tests are used to check data quality and consistency.
6. **SQL Analysis:** The resulting analytical models are queried to answer business questions and generate insights.

### Architecture Flow

```mermaid
flowchart TD
    A["Source Database<br/>Supabase PostgreSQL"]
    B["Python Extraction"]
    C["Data Warehouse<br/>Staging Layer"]
    D["dbt Transformations"]
    E["Staging Models"]
    F["Intermediate Models"]
    G["Mart Models"]
    H["SQL Analysis"]
    I["Business Insights"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
```

## 5. Data Transformation with dbt

dbt is used to transform raw warehouse data into structured and reusable analytical models.

The transformation process is organized into three main layers:

### Staging Layer

The staging models prepare raw data for further transformation by cleaning, standardizing, and organizing the source data.

### Intermediate Layer

The intermediate models combine and process data from the staging layer to support more complex transformations and business logic.

### Mart Layer

The mart models provide business-ready datasets designed for reporting and analysis.

The project includes the following analytical mart models:

| Mart Model | Description |
|---|---|
| `mart_customer_performance` | Provides insights into customer performance and purchasing behaviour. |
| `mart_monthly_sales` | Organizes sales performance data by month. |
| `mart_product_performance` | Provides insights into product sales and performance. |
| `mart_regional_sales` | Organizes sales performance across regions. |

## 6. Data Quality and Testing

Data quality is an important part of the project.

dbt tests are used to validate the transformed datasets and help ensure that the analytical models are reliable.

The project has **56 dbt tests**, which completed successfully.

These tests help validate data integrity, consistency, and relationships within the models.

## 7. SQL Analysis

SQL is used to query the analytical models and answer important business questions.

The analysis focuses on:

1. Monthly revenue and comparison with the previous month.
2. The top five products by revenue within each category.
3. Customer lifetime value and customer segmentation.
4. Payment success rate by payment method.
5. New versus returning customers each month.

The queries are intended to provide useful information about sales trends, customer behaviour, product performance, and payment activities.

## 8. Project Structure

The project is organized to separate data processing, transformation, analysis, and documentation.

```text
retail-data-platform/
│
├── README.md
├── .gitignore
├── requirements.txt
│
├── data/
│   ├── raw/
│   └── processed/
│
├── notebooks/
│
├── dbt_project/
│   ├── models/
│   │   ├── staging/
│   │   ├── intermediate/
│   │   └── marts/
│   ├── tests/
│   ├── seeds/
│   └── dbt_project.yml
│
├── sql/
│
└── docs/
```

*Note: This is a high-level illustration. Adjust the folder names to match the actual folders and files in the GitHub repository.*

## 9. Installation and Setup

### Prerequisites

Ensure that the following tools are installed:

- Python
- PostgreSQL
- Git
- dbt with the PostgreSQL adapter

### Clone the Repository

```bash
git clone <your-github-repository-url>
```

Navigate into the project directory:

```bash
cd retail-data-platform
```

### Create a Virtual Environment

```bash
python -m venv .venv
```

Activate the environment on Windows:

```bash
.venv\Scripts\activate
```

### Install Dependencies

```bash
pip install -r requirements.txt
```

### Configure Database Connections

Configure the required database connection details using environment variables.

Do not upload database passwords, private connection strings, or other credentials to GitHub.

### Run dbt

Navigate to the dbt project directory and execute:

```bash
dbt debug
```

To run the transformation models:

```bash
dbt run
```

To execute the data quality tests:

```bash
dbt test
```

## 10. Project Deliverables

The project aims to provide the following deliverables:

- A GitHub repository containing the project files and documentation.
- A working data extraction and loading pipeline.
- A structured data warehouse.
- dbt staging, intermediate, and mart models.
- Data quality tests.
- SQL analysis queries addressing the business questions.
- A warehouse entity relationship diagram (ERD).
- Data quality documentation.
- A project demonstration.

## 11. Conclusion

The Online Retail Data Platform demonstrates the application of data engineering techniques in building an analytical data platform.

By combining Python, PostgreSQL, Supabase, dbt, and SQL, the project establishes a structured process for extracting, loading, transforming, and analysing retail data.

The resulting analytical models provide a foundation for understanding business performance and supporting data-driven decision-making.
