
{{ config(materialized='table') }}

WITH collision_data AS (

    SELECT *
    FROM {{ ref('stg_motor_vehicle_collisions') }}

),

collision_keys AS (

    SELECT
        collision_id,
        crash_date,
        crash_time,

        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(
                    NULLIF(TRIM(zip_code), '') AS zip_code,
                    NULLIF(TRIM(on_street_name), '') AS on_street_name,
                    NULLIF(TRIM(off_street_name), '') AS nearest_cross_street,
                    NULLIF(TRIM(cross_street_name), '') AS off_street_address,
                    SAFE_CAST(latitude AS FLOAT64) AS latitude,
                    SAFE_CAST(longitude AS FLOAT64) AS longitude
                )
            )
        ) AS location_key,

        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(
                    NULLIF(TRIM(contributing_factor_1), '') AS contributing_factor_1,
                    NULLIF(TRIM(contributing_factor_2), '') AS contributing_factor_2,
                    NULLIF(TRIM(vehicle_type_1), '') AS vehicle_type_1,
                    NULLIF(TRIM(vehicle_type_2), '') AS vehicle_type_2,
                    persons_injured,
                    persons_killed,
                    pedestrians_injured,
                    pedestrians_killed,
                    cyclist_injured,
                    cyclist_killed,
                    motorist_injured,
                    motorist_killed
                )
            )
        ) AS collision_details_key,

        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(
                    CASE
                        WHEN borough IS NULL
                            OR TRIM(borough) = ''
                            OR UPPER(TRIM(borough)) = 'UNSPECIFIED'
                        THEN 'UNKNOWN'
                        ELSE UPPER(TRIM(borough))
                    END AS borough_name
                )
            )
        ) AS borough_key,

        persons_injured,
        persons_killed,
        pedestrians_injured,
        pedestrians_killed,
        cyclist_injured,
        cyclist_killed,
        motorist_injured,
        motorist_killed

    FROM collision_data

)

SELECT
    c.collision_id,
    COALESCE(d.date_key, -1) AS date_key,
    c.location_key,
    c.collision_details_key,
    COALESCE(b.borough_key, -1) AS borough_key,

    c.crash_date,
    c.crash_time,

    c.persons_injured,
    c.persons_killed,
    c.pedestrians_injured,
    c.pedestrians_killed,
    c.cyclist_injured,
    c.cyclist_killed,
    c.motorist_injured,
    c.motorist_killed

FROM collision_keys c

LEFT JOIN {{ ref('dim_date') }} d
    ON c.crash_date = d.full_date

LEFT JOIN {{ ref('dim_collision_location') }} l
    ON c.location_key = l.location_key

LEFT JOIN {{ ref('dim_collision_details') }} cd
    ON c.collision_details_key = cd.collision_details_key

LEFT JOIN {{ ref('dim_borough') }} b
    ON c.borough_key = b.borough_key
