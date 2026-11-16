WITH

    raw_data AS (
        SELECT *
        FROM {{ source('toast', 'toast_sales_categories') }}
    ),
    final AS (
        SELECT 
            guid AS sales_category_guid, 
            JSON_VALUE(record_json, '$.name') AS sales_category_name, 
            loaded_at
        FROM raw_data
    )

SELECT * 
FROM final