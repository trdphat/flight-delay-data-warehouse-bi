# Flight Delay Data Warehouse & BI Analytics

## Overview
This project builds a Data Warehouse and BI analytics solution for airline flight-delay analysis using flight, airline, and airport datasets.

## Objectives
- Design a normalized data storage layer (NDS) and dimensional data store (DDS).
- Build ETL workflows to extract, clean, transform, validate, and load data.
- Analyze flight volume, on-time performance, cancellation reasons, and delay patterns.
- Create interactive Power BI dashboards for management reporting.
- Explore flight-delay prediction / data mining use cases.
- Document the data model, ETL process, analytical queries, dashboard logic, and insights.

## Dataset
Source: Kaggle - US DOT Flight Delays Dataset  
Main files:
- `airlines.csv`
- `airports.csv`
- `flights.csv`

## Tech Stack
- SQL Server
- SSIS
- SSAS / OLAP
- SQL / MDX
- Power BI
- Excel / CSV


## Analytics Queries
Main analysis requirements:
- Total flights by month, quarter, and year.
- Top 5 airlines by number of flights.
- On-time performance (OTP) by airline.
- Cancellation rate by reason.
- Average delay by departure / arrival airport.


## Project Structure
- `etl/FlightDW_Stage_to_NDS`: SSIS package for extracting raw flight data and loading it into the normalized data store.
- `etl/FlightDW_NDS_to_DDS`: ETL workflow for transforming normalized data into dimensional data store tables.
- `etl/DDS_to_OLAP`: Workflow for preparing data for OLAP analysis.
- `database/script-sql`: SQL scripts for database creation, transformation, and analytical queries.
- `database/mdx`: MDX scripts for OLAP analysis.
- `docs`: Project report and supporting documentation.

## Status
Course project 

