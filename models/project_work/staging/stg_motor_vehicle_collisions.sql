WITH source_data AS (

    SELECT *
    FROM {{ source('raw', 'source_motor_vehicle_collisions') }}

)

SELECT
    CAST(collision_id AS STRING) AS collision_id,

    SAFE_CAST(
        SUBSTR(CAST(crash_date AS STRING), 1, 10) AS DATE
    ) AS crash_date,

    SAFE.PARSE_TIME(
        '%H:%M',
        CAST(crash_time AS STRING)
    ) AS crash_time,

    UPPER(TRIM(borough)) AS borough,
    TRIM(zip_code) AS zip_code,

    TRIM(on_street_name) AS on_street_name,
    TRIM(cross_street_name) AS cross_street_name,
    TRIM(off_street_name) AS off_street_name,

    SAFE_CAST(latitude AS FLOAT64) AS latitude,
    SAFE_CAST(longitude AS FLOAT64) AS longitude,

    SAFE_CAST(number_of_persons_injured AS INT64) AS persons_injured,
    SAFE_CAST(number_of_persons_killed AS INT64) AS persons_killed,
    SAFE_CAST(number_of_pedestrians_injured AS INT64) AS pedestrians_injured,
    SAFE_CAST(number_of_pedestrians_killed AS INT64) AS pedestrians_killed,
    SAFE_CAST(number_of_cyclist_injured AS INT64) AS cyclist_injured,
    SAFE_CAST(number_of_cyclist_killed AS INT64) AS cyclist_killed,
    SAFE_CAST(number_of_motorist_injured AS INT64) AS motorist_injured,
    SAFE_CAST(number_of_motorist_killed AS INT64) AS motorist_killed,

    TRIM(contributing_factor_vehicle_1) AS contributing_factor_1,
    TRIM(contributing_factor_vehicle_2) AS contributing_factor_2,
    TRIM(vehicle_type_code1) AS vehicle_type_1,
    TRIM(vehicle_type_code2) AS vehicle_type_2

FROM source_data
WHERE collision_id IS NOT NULL