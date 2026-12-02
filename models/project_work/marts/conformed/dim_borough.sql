
-- Conformed borough dimension
-- Grain: one row per unique borough across both source datasets.
-- Missing and unspecified borough values are grouped as UNKNOWN.

WITH all_boroughs AS (

    SELECT borough AS borough_name
    FROM {{ ref('stg_311_requests') }}

    UNION DISTINCT

    SELECT borough AS borough_name
    FROM {{ ref('stg_motor_vehicle_collisions') }}

),

cleaned_boroughs AS (

    SELECT DISTINCT
        CASE
            WHEN borough_name IS NULL
              OR TRIM(borough_name) = ''
              OR UPPER(TRIM(borough_name)) = 'UNSPECIFIED'
            THEN 'UNKNOWN'
            ELSE UPPER(TRIM(borough_name))
        END AS borough_name
    FROM all_boroughs

),

dim_borough AS (

    SELECT
        FARM_FINGERPRINT(
            TO_JSON_STRING(STRUCT(borough_name))
        ) AS borough_key,
        borough_name
    FROM cleaned_boroughs

)

SELECT *
FROM dim_borough
