# NYC Data Warehouse – CIS 9440

## Project Overview

This project uses two NYC Open Data sources to explore patterns in transportation-related service requests and motor vehicle collisions across New York City.

**Data Sources:**
- NYC 311 Service Requests (DOT)
- NYC Motor Vehicle Collisions – Crashes

## Technologies Used
- Google BigQuery
- dbt
- Python
- GitHub
- NYC Open Data

## Project Structure

The project follows an ELT workflow consisting of three layers:

- **Raw:** Original source data loaded into BigQuery.
- **Staging:** Data preparation and standardization using dbt.
- **Warehouse:** Dimensional models organized for analysis.

The dbt models are organized under `models/project_work/`, with separate folders for staging, conformed dimensions, and source-specific models.

## Repository Information

**Milestone 4 Branch:** `MujibSiddiq-patch-1`

[View GitHub Repository](https://github.com/MujibSiddiq/nyc-data-warehouse/tree/MujibSiddiq-patch-1)

## Project Purpose
The warehouse provides a foundation for comparing DOT service requests and motor vehicle collisions across NYC boroughs and over time.
