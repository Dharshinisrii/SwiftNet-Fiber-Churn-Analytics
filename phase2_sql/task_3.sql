# Question 3: Calculate the monthly Average Revenue Per User (ARPU) and analyze its trend over time

WITH monthly_revenue AS (
    SELECT
        bill_period,
        SUM(COALESCE(plan_charge, 0) - COALESCE(discount_amt, 0))
            AS monthly_revenue
    FROM fact_invoices
    GROUP BY bill_period
),
active_customers AS (
    SELECT
        d.bill_period,
        COUNT(DISTINCT s.customer_id) AS active_customers
    FROM dim_date d
    JOIN dim_subscription s
        ON s.activation_date <= LAST_DAY(
            STR_TO_DATE(CONCAT(d.bill_period, '-01'), '%Y-%m-%d')
        )
       AND (
            s.end_date IS NULL
            OR s.end_date > LAST_DAY(
                STR_TO_DATE(CONCAT(d.bill_period, '-01'), '%Y-%m-%d')
            )
        )
    GROUP BY d.bill_period
)
SELECT
    r.bill_period,
    ROUND(r.monthly_revenue, 2) AS monthly_revenue,
    a.active_customers,
    ROUND(
        r.monthly_revenue / NULLIF(a.active_customers, 0),
        2
    ) AS ARPU
FROM monthly_revenue r
JOIN active_customers a
    ON r.bill_period = a.bill_period
ORDER BY r.bill_period;