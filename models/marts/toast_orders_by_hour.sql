WITH
checks AS (
    SELECT
        business_date,
        day_of_week,
        day_of_week_num,
        hour_of_day,
        order_guid,
        net_sales
    FROM {{ ref('stg_toast_checks') }}
),

final AS (
    SELECT
        business_date AS sales_date,
        DATE_TRUNC(business_date - 1, WEEK) + 1 AS sales_week,
        DATE_TRUNC(business_date, MONTH) AS sales_month,
        day_of_week,
        day_of_week_num,
        hour_of_day,
        COUNT(DISTINCT order_guid) AS order_count,
        SUM(net_sales) AS net_sales
    FROM checks
    GROUP BY sales_date, sales_week, sales_month, day_of_week, day_of_week_num, hour_of_day
)

SELECT *
FROM final
