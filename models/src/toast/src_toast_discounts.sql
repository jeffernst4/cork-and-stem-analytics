WITH

    raw_data AS (
        SELECT *
        FROM {{ source('toast', 'toast_discounts') }}
    ),
    final AS (
        SELECT 
            guid AS discount_guid, 
            JSON_VALUE(record_json, '$.name') AS discount_name,
            JSON_VALUE(record_json, '$.type') AS discount_type,
            CAST(JSON_VALUE(record_json, '$.amount') AS FLOAT64) AS discount_amount,
            CAST(JSON_VALUE(record_json, '$.percentage') AS FLOAT64) AS discount_percentage,
            JSON_VALUE(record_json, '$.selectionType') AS selection_type,
            CAST(JSON_VALUE(record_json, '$.active') AS BOOL) AS is_active,
            loaded_at
        FROM raw_data
    )

SELECT * 
FROM final