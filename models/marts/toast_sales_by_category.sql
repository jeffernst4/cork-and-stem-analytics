WITH
selections AS (
    SELECT
        business_date,
        sales_category,
        pre_discount_price,
        discount_amount,
        price
    FROM {{ ref('stg_toast_selections') }}
),

final AS (
    SELECT
        business_date AS sales_date,
        DATE_TRUNC(business_date - 1, WEEK) + 1 AS sales_week,
        DATE_TRUNC(business_date, MONTH) AS sales_month,
        sales_category,
        SUM(pre_discount_price) AS gross_sales,
        SUM(discount_amount) AS total_discounts,
        SUM(price) AS net_sales
    FROM selections
    GROUP BY sales_date, sales_week, sales_month, sales_category
)

SELECT *
FROM final
