WITH collision_data AS (

    SELECT *
    FROM {{ ref('stg_motor_vehicle_collisions') }}

),

details_dimension AS (

    SELECT DISTINCT

        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(
                    contributing_factor_1,
                    contributing_factor_2,
                    vehicle_type_1,
                    vehicle_type_2,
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

        TRIM(contributing_factor_1) AS contributing_factor_1,
        TRIM(contributing_factor_2) AS contributing_factor_2,

        TRIM(vehicle_type_1) AS vehicle_type_1,
        TRIM(vehicle_type_2) AS vehicle_type_2,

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

SELECT *
FROM details_dimension