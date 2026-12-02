
-- Conformed borough dimension
-- Grain: one row per borough shared across the two source datasets.

WITH all_boroughs AS (
    SELECT borough AS borough_name
    FROM {{ ref('stg_311_requests') }}

    UNION DISTINCT

    SELECT borough AS borough_name
    FROM {{ ref('stg_motor_vehicle_collisions') }}
),

cleaned_boroughs AS (
    SELECT DISTINCT
        UPPER(TRIM(borough_name)) AS borough_name
    FROM all_boroughs
    WHERE borough_name IS NOT NULL
      AND TRIM(borough_name) != ''
),

dim_borough AS (
    SELECT
        FARM_FINGERPRINT(
            TO_JSON_STRING(STRUCT(borough_name))
        ) AS borough_key,
        borough_name
    FROM cleaned_boroughs

    UNION ALL

    SELECT
        -1 AS borough_key,
        'UNKNOWN' AS borough_name
)

SELECT *
FROM dim_borough
