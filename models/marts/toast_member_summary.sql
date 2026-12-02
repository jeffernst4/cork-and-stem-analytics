WITH
checks AS (
    SELECT
        business_date,
        check_guid,
        net_sales,
        is_member
    FROM {{ ref('stg_toast_checks') }}
),

final AS (
    SELECT
        business_date AS sales_date,
        DATE_TRUNC(business_date - 1, WEEK) + 1 AS sales_week,
        DATE_TRUNC(business_date, MONTH) AS sales_month,
        IF(is_member, 'Member', 'Non-member') AS customer_type,
        COUNT(check_guid) AS check_count,
        SUM(net_sales) AS net_sales
    FROM checks
    GROUP BY sales_date, sales_week, sales_month, customer_type
)

SELECT *
FROM final
