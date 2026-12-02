WITH
checks AS (
    SELECT
        business_date,
        order_guid,
        check_guid,
        amount,
        has_loyalty_info
    FROM {{ ref('src_toast_checks') }}
    WHERE NOT COALESCE(is_voided, FALSE)
        AND NOT COALESCE(is_deleted, FALSE)
),

valid_orders AS (
    SELECT
        order_guid,
        DATETIME(opened_at_utc, 'America/Los_Angeles') AS opened_at_pt
    FROM {{ ref('src_toast_orders') }}
    WHERE NOT COALESCE(is_voided, FALSE)
        AND NOT COALESCE(is_deleted, FALSE)
),

-- checks with at least one member discount on a line item
member_discount_checks AS (
    SELECT DISTINCT selections.check_guid
    FROM {{ ref('stg_toast_selections') }} AS selections
    CROSS JOIN UNNEST(selections.discount_guids) AS applied_discount_guid
    INNER JOIN {{ ref('src_toast_discounts') }} AS discounts
        ON applied_discount_guid = discounts.discount_guid
    WHERE discounts.discount_name IN ('Member Discount 20%', 'Loyalty Integration Item Discount')
),

final AS (
    SELECT
        checks.business_date,
        checks.order_guid,
        checks.check_guid,
        valid_orders.opened_at_pt,
        FORMAT_DATE('%A', checks.business_date) AS day_of_week,
        CAST(FORMAT_DATE('%u', checks.business_date) AS INT64) AS day_of_week_num,
        EXTRACT(HOUR FROM valid_orders.opened_at_pt) AS hour_of_day,
        COALESCE(checks.amount, 0) AS net_sales,
        checks.has_loyalty_info OR member_discount_checks.check_guid IS NOT NULL AS is_member
    FROM checks
    INNER JOIN valid_orders USING (order_guid)
    LEFT JOIN member_discount_checks USING (check_guid)
)

SELECT *
FROM final
