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
            JSON_VALUE(sel, '$.guid') AS selection_guid,
            JSON_VALUE(sel, '$.displayName') AS item_name,
            CAST(JSON_VALUE(sel, '$.quantity') AS FLOAT64) AS quantity,
            CAST(JSON_VALUE(sel, '$.preDiscountPrice') AS FLOAT64) AS pre_discount_price,
            CAST(JSON_VALUE(sel, '$.price') AS FLOAT64) AS price,
            JSON_VALUE(sel, '$.salesCategory.guid') AS sales_category_guid,
            JSON_VALUE(sel, '$.item.guid') AS item_guid,

            ARRAY(
                SELECT JSON_VALUE(disc, '$.discount.guid')
                FROM UNNEST(JSON_QUERY_ARRAY(sel, '$.appliedDiscounts')) AS disc
                WHERE JSON_VALUE(disc, '$.discount.guid') IS NOT NULL
            ) AS discount_guids,

            CAST(JSON_VALUE(sel, '$.voided') AS BOOL) AS is_voided,
            loaded_at
        FROM raw_data, 
            UNNEST(JSON_QUERY_ARRAY(order_json, '$.checks')) AS chk,
            UNNEST(JSON_QUERY_ARRAY(chk, '$.selections')) AS sel
    )

SELECT * 
FROM final