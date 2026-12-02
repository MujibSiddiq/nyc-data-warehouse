
-- Collision location dimension
-- Grain: one row per distinct collision location.

WITH collision_data AS (

    SELECT *
    FROM {{ ref('stg_motor_vehicle_collisions') }}

),

location_attributes AS (

    SELECT DISTINCT
        NULLIF(TRIM(zip_code), '') AS zip_code,
        NULLIF(TRIM(on_street_name), '') AS on_street_name,
        NULLIF(TRIM(off_street_name), '') AS nearest_cross_street,
        NULLIF(TRIM(cross_street_name), '') AS off_street_address,
        SAFE_CAST(latitude AS FLOAT64) AS latitude,
        SAFE_CAST(longitude AS FLOAT64) AS longitude
    FROM collision_data

),

dim_collision_location AS (

    SELECT
        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(
                    zip_code,
                    on_street_name,
                    nearest_cross_street,
                    off_street_address,
                    latitude,
                    longitude
                )
            )
        ) AS location_key,

        zip_code,
        on_street_name,
        nearest_cross_street,
        off_street_address,
        latitude,
        longitude

    FROM location_attributes

)

SELECT *
FROM dim_collision_location
