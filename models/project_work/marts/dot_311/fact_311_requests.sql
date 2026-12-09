
{{ config(materialized='table') }}

WITH request_data AS (

    SELECT *
    FROM {{ ref('stg_311_requests') }}

),

request_keys AS (

    SELECT
        request_id,
        created_at,
        closed_at,
        agency,
        agency_name,
        complaint_type,
        descriptor,
        location_type,
        incident_zip,
        city,
        borough,
        status,
        latitude,
        longitude,

        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(
                    agency,
                    agency_name,
                    complaint_type,
                    descriptor,
                    location_type
                )
            )
        ) AS problem_key,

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
        ) AS borough_key

    FROM request_data

)

SELECT
    r.request_id,
    COALESCE(d.date_key, -1) AS date_key,
    r.problem_key,
    COALESCE(b.borough_key, -1) AS borough_key,

    r.created_at,
    r.closed_at,
    r.agency,
    r.agency_name,
    r.complaint_type,
    r.descriptor,
    r.location_type,
    r.incident_zip,
    r.city,
    r.borough,
    r.status,
    r.latitude,
    r.longitude

FROM request_keys r

LEFT JOIN {{ ref('dim_date') }} d
    ON DATE(r.created_at) = d.full_date

LEFT JOIN {{ ref('dim_311_problem') }} p
    ON r.problem_key = p.problem_key

LEFT JOIN {{ ref('dim_borough') }} b
    ON r.borough_key = b.borough_key
