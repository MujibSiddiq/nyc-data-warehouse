{{ config(materialized='table') }}

WITH complaint_data AS (
    SELECT
        TRIM(complaint_type) AS complaint_type,
        TRIM(descriptor) AS descriptor
    FROM {{ ref('stg_311_requests') }}
    WHERE complaint_type IS NOT NULL
),

distinct_complaints AS (
    SELECT DISTINCT
        complaint_type,
        descriptor
    FROM complaint_data
),

categorized_complaints AS (
    SELECT
        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(complaint_type, descriptor)
            )
        ) AS complaint_type_key,

        complaint_type,
        descriptor,

        CASE
            WHEN LOWER(CONCAT(
                COALESCE(complaint_type, ''),
                ' ',
                COALESCE(descriptor, '')
            )) LIKE '%sidewalk%' THEN 'sidewalk'

            WHEN LOWER(CONCAT(
                COALESCE(complaint_type, ''),
                ' ',
                COALESCE(descriptor, '')
            )) LIKE '%bike%' THEN 'bike'

            WHEN LOWER(CONCAT(
                COALESCE(complaint_type, ''),
                ' ',
                COALESCE(descriptor, '')
            )) LIKE '%highway%' THEN 'highway'

            WHEN LOWER(CONCAT(
                COALESCE(complaint_type, ''),
                ' ',
                COALESCE(descriptor, '')
            )) LIKE '%street%' THEN 'street'

            ELSE 'other'
        END AS complaint_category

    FROM distinct_complaints
)

SELECT *
FROM categorized_complaints