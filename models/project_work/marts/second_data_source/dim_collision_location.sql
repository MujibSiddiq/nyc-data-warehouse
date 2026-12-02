WITH collision_data AS (

    SELECT *
    FROM {{ ref('stg_motor_vehicle_collisions') }}

),

location_dimension AS (

    SELECT DISTINCT

        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(
                    borough,
                    zip_code,
                    latitude,
                    longitude,
                    on_street_name,
                    cross_street_name,
                    off_street_name
                )
            )
        ) AS location_key,

        UPPER(TRIM(borough)) AS borough,
        TRIM(zip_code) AS zip_code,

        SAFE_CAST(latitude AS FLOAT64) AS latitude,
        SAFE_CAST(longitude AS FLOAT64) AS longitude,

        TRIM(on_street_name) AS on_street_name,
        TRIM(cross_street_name) AS cross_street_name,
        TRIM(off_street_name) AS off_street_name

    FROM collision_data

)

SELECT *
FROM location_dimension