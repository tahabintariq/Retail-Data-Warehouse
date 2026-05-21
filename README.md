# Real-Time Retail Data Warehouse

A near-real-time retail data warehouse prototype built in Python. Features a custom `HYBRIDJOIN` algorithm for stream processing, an ETL pipeline for data enrichment, and a star schema for complex sales analytics.

## Project Overview

This project implements a near-real-time Data Warehouse (DW) for a retail scenario, designed to process and analyze transactional data with high efficiency. The system ingests a continuous stream of transactional data, enriches it with master data (customers and products), and loads it into a structured data warehouse built on a star schema.

The core of the project is a custom Python implementation of the **HYBRIDJOIN** algorithm, which efficiently joins the incoming data stream with large, disk-based master data relations. This enables timely business insights and supports dynamic, data-driven decision-making.

## Key Features

- **Star Schema Data Model**: A well-defined relational schema optimized for analytical queries, separating business process data into fact and dimension tables.
- **Near-Real-Time ETL**: A sophisticated ETL process powered by a custom-built `HYBRIDJOIN` algorithm to handle stream-relation joins efficiently.
- **Data Enrichment**: Transactional data is enriched with customer and product details from master data sources, providing a complete view for analysis.
- **Comprehensive Analytics**: A suite of 20 SQL queries to perform complex analysis, including slicing, dicing, drill-downs, and trend analysis on the warehouse data.
- **Multi-threaded Processing**: The data streaming and join operations are handled in separate threads to simulate a continuous, near-real-time environment.

## Repository Structure

```
.
├── Create-DW.sql             # SQL script to create the data warehouse schema
├── Queries-DW.sql            # Analytical SQL queries for the DW
├── Hybrid-Join.ipynb         # Jupyter Notebook with the HYBRIDJOIN algorithm implementation
├── Dimensions-Loading.ipynb  # Jupyter Notebook for loading dimension tables
├── Examine_CSVs.ipynb        # Notebook for initial data exploration
├── customer_master_data.csv  # Master data for customers
├── product_master_data.csv   # Master data for products
├── transactional_data.csv    # Streaming transactional data source
└── README.md                 # Project documentation
```

## How to Run the Project

### Prerequisites

- A running SQL database instance (e.g., PostgreSQL, MySQL).
- Python 3.x with Jupyter Notebook installed.
- Required Python libraries: `pandas`, `psycopg2` (or other database driver).

### Step-by-Step Instructions

1.  **Setup the Database**:
    - Execute the `Create-DW.sql` script in your SQL database to create the necessary tables (facts and dimensions) for the star schema.

2.  **Load Initial Data**:
    - Open and run the `Dimensions-Loading.ipynb` notebook. This will load the initial master data from `customer_master_data.csv` and `product_master_data.csv` into your dimension tables.

3.  **Run the ETL Process**:
    - Open the `Hybrid-Join.ipynb` notebook.
    - At the start of the notebook, you will be prompted to enter your database credentials (host, user, password, database name).
    - Run all cells in the notebook. This will start the multi-threaded process:
        - One thread will continuously stream data from `transactional_data.csv`.
        - The main thread will execute the `HYBRIDJOIN` algorithm to process, enrich, and load the data into the fact table in the data warehouse.

4.  **Analyze the Data**:
    - Once the ETL process has run for some time, you can use the queries in `Queries-DW.sql` to analyze the data in your warehouse and generate business insights.

## Schema Overview

The data warehouse uses a classic **Star Schema** with a central fact table (`fact_sales`) connected to multiple dimension tables.

-   **`fact_sales`**: Contains quantitative data (facts) about sales events, such as `Purchase_Amount` and `Quantity`. It links to dimension tables via foreign keys.
-   **Dimension Tables**:
    -   `dim_customer`: Stores descriptive attributes about customers (e.g., `Age`, `Gender`, `City_Category`).
    -   `dim_product`: Stores attributes about products (e.g., `Product_Category_1`, `Product_Category_2`).
    -   `dim_date`: Stores time-based attributes for trend analysis.
    -   And other dimensions as defined in `Create-DW.sql`.
