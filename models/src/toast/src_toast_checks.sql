WITH

    raw_data AS (
        SELECT *
        FROM {{ source('toast', 'toast_orders') }}
    ),
    final AS (
        SELECT 
            order_guid, 
            business_date, 
            JSON_VALUE(chk, '$.guid') AS check_guid,
            CAST(JSON_VALUE(chk, '$.amount') AS FLOAT64) AS amount,
            CAST(JSON_VALUE(chk, '$.taxAmount') AS FLOAT64) AS tax_amount,

            (
                SELECT SUM(CAST(JSON_VALUE(pay, '$.tipAmount') AS FLOAT64))
                FROM UNNEST(JSON_QUERY_ARRAY(chk, '$.payments')) AS pay
            ) AS tip_amount,
            
            CAST(JSON_VALUE(chk, '$.totalAmount') AS FLOAT64) AS total_amount,
            JSON_VALUE(chk, '$.paymentStatus') AS payment_status,
            JSON_VALUE(chk, '$.appliedLoyaltyInfo.guid') IS NOT NULL AS has_loyalty_info,
            CAST(JSON_VALUE(chk, '$.voided') AS BOOL) AS is_voided,
            CAST(JSON_VALUE(chk, '$.deleted') AS BOOL) AS is_deleted,
            loaded_at
        FROM raw_data, UNNEST(JSON_QUERY_ARRAY(order_json, '$.checks')) AS chk
    )

SELECT * 
FROM final