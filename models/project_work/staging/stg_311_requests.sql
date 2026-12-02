WITH source_data AS (

    SELECT *
    FROM {{ source('raw', 'source_service_requests_dot') }}

)

SELECT
    SAFE_CAST(unique_key AS INT64) AS request_id,
    SAFE_CAST(created_date AS TIMESTAMP) AS created_at,
    SAFE_CAST(closed_date AS TIMESTAMP) AS closed_at,

    UPPER(TRIM(agency)) AS agency,
    TRIM(agency_name) AS agency_name,
    TRIM(complaint_type) AS complaint_type,
    TRIM(descriptor) AS descriptor,
    TRIM(location_type) AS location_type,

    TRIM(incident_zip) AS incident_zip,
    TRIM(city) AS city,
    UPPER(TRIM(borough)) AS borough,

    TRIM(status) AS status,

    SAFE_CAST(latitude AS FLOAT64) AS latitude,
    SAFE_CAST(longitude AS FLOAT64) AS longitude

FROM source_data
WHERE unique_key IS NOT NULL