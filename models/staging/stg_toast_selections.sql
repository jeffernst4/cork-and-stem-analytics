WITH
selections AS (
    SELECT *
    FROM {{ ref('src_toast_selections') }}
    WHERE NOT COALESCE(is_voided, FALSE)
),

valid_orders AS (
    SELECT order_guid
    FROM {{ ref('src_toast_orders') }}
    WHERE
        NOT COALESCE(is_voided, FALSE)
        AND NOT COALESCE(is_deleted, FALSE)
),

valid_checks AS (
    SELECT check_guid
    FROM {{ ref('src_toast_checks') }}
    WHERE
        NOT COALESCE(is_voided, FALSE)
        AND NOT COALESCE(is_deleted, FALSE)
),

sales_categories AS (
    SELECT
        sales_category_guid,
        sales_category_name
    FROM {{ ref('src_toast_sales_categories') }}
),

final AS (
    SELECT
        business_date,
        order_guid,
        check_guid,
        selection_guid,
        item_name,
        quantity,
        COALESCE(sales_category_name, 'No Category') AS sales_category,
        COALESCE(pre_discount_price, 0) AS pre_discount_price,
        discount_guids,
        COALESCE(pre_discount_price, 0) - COALESCE(price, 0) AS discount_amount,
        COALESCE(price, 0) AS price
    FROM selections
    INNER JOIN valid_orders USING (order_guid)
    INNER JOIN valid_checks USING (check_guid)
    LEFT JOIN sales_categories USING (sales_category_guid)
)

SELECT *
FROM final
