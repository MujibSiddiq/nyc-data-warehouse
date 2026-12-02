
{{ config(materialized='table') }}

WITH source_dates AS (

    SELECT
        DATE(created_at) AS full_date
    FROM {{ ref('stg_311_requests') }}
    WHERE created_at IS NOT NULL

    UNION ALL

    SELECT
        crash_date AS full_date
    FROM {{ ref('stg_motor_vehicle_collisions') }}
    WHERE crash_date IS NOT NULL

),

date_bounds AS (

    SELECT
        MIN(full_date) AS min_date,
        MAX(full_date) AS max_date
    FROM source_dates

),

all_dates AS (

    SELECT
        generated_date AS full_date
    FROM date_bounds,
    UNNEST(
        GENERATE_DATE_ARRAY(min_date, max_date)
    ) AS generated_date

),

date_dimension AS (

    SELECT
        CAST(FORMAT_DATE('%Y%m%d', full_date) AS INT64) AS date_key,
        full_date,
        EXTRACT(YEAR FROM full_date) AS year,
        EXTRACT(QUARTER FROM full_date) AS quarter,
        EXTRACT(MONTH FROM full_date) AS month,
        FORMAT_DATE('%B', full_date) AS month_name,
        EXTRACT(DAY FROM full_date) AS day_of_month,
        EXTRACT(DAYOFWEEK FROM full_date) AS day_of_week,
        FORMAT_DATE('%A', full_date) AS weekday_name,

        CASE
            WHEN EXTRACT(DAYOFWEEK FROM full_date) IN (1, 7)
                THEN TRUE
            ELSE FALSE
        END AS is_weekend,

        CASE
            WHEN EXTRACT(MONTH FROM full_date) >= 7
                THEN EXTRACT(YEAR FROM full_date) + 1
            ELSE EXTRACT(YEAR FROM full_date)
        END AS fiscal_year

    FROM all_dates

),

null_placeholder AS (

    SELECT
        -1 AS date_key,
        CAST(NULL AS DATE) AS full_date,
        CAST(NULL AS INT64) AS year,
        CAST(NULL AS INT64) AS quarter,
        CAST(NULL AS INT64) AS month,
        CAST(NULL AS STRING) AS month_name,
        CAST(NULL AS INT64) AS day_of_month,
        CAST(NULL AS INT64) AS day_of_week,
        CAST(NULL AS STRING) AS weekday_name,
        CAST(NULL AS BOOL) AS is_weekend,
        CAST(NULL AS INT64) AS fiscal_year

)

SELECT *
FROM date_dimension

UNION ALL

SELECT *
FROM null_placeholder
