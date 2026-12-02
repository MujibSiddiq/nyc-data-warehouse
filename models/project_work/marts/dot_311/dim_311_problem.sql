
-- 311 problem dimension
-- Grain: one row per distinct complaint type and descriptor combination.

WITH stg_311 AS (
    SELECT *
    FROM {{ ref('stg_311_requests') }}
),

distinct_complaint_types AS (
    SELECT DISTINCT
        complaint_type,
        descriptor
    FROM stg_311
    WHERE complaint_type IS NOT NULL
),

enriched AS (
    SELECT
        complaint_type,
        descriptor,

        CASE
            WHEN LOWER(descriptor) LIKE '%sidewalk%' THEN 'sidewalk'
            WHEN LOWER(descriptor) LIKE '%street%' THEN 'street'
            WHEN LOWER(descriptor) LIKE '%bike%' THEN 'bike'
            WHEN LOWER(descriptor) LIKE '%highway%' THEN 'highway'
            ELSE 'other'
        END AS complaint_category

    FROM distinct_complaint_types
),

dim_311_problem AS (
    SELECT
        FARM_FINGERPRINT(
            TO_JSON_STRING(
                STRUCT(complaint_type, descriptor)
            )
        ) AS problem_key,

        complaint_type AS problem_name,
        descriptor AS problem_detail,
        complaint_category

    FROM enriched
)

SELECT *
FROM dim_311_problem
