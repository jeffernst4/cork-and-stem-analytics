WITH

    raw_data AS (
        SELECT *
        FROM {{ source('toast', 'toast_orders') }}
    ),
    final AS (
        SELECT 
            order_guid, 
            business_date, 
            PARSE_TIMESTAMP('%Y-%m-%dT%H:%M:%E*S%z', JSON_VALUE(order_json, '$.openedDate')) AS opened_at_utc,
            PARSE_TIMESTAMP('%Y-%m-%dT%H:%M:%E*S%z', JSON_VALUE(order_json, '$.closedDate')) AS closed_at_utc,
            CAST(JSON_VALUE(order_json, '$.duration') AS INT64) AS duration_seconds,
            CAST(JSON_VALUE(order_json, '$.numberOfGuests') AS INT64) AS number_of_guests,
            JSON_VALUE(order_json, '$.source') AS order_source,
            JSON_VALUE(order_json, '$.revenueCenter.guid') AS revenue_center_guid,
            JSON_VALUE(order_json, '$.diningOption.guid') AS dining_option_guid,
            JSON_VALUE(order_json, '$.server.guid') AS server_guid,
            CAST(JSON_VALUE(order_json, '$.voided') AS BOOL) AS is_voided,
            CAST(JSON_VALUE(order_json, '$.deleted') AS BOOL) AS is_deleted,
            loaded_at
        FROM raw_data
    )

SELECT * 
FROM final