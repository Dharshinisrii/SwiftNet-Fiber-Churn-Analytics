#Question 1: Monthly Churn Rate

WITH monthly_churn AS (
    SELECT
        DATE_FORMAT(end_date, '%Y-%m') AS bill_period,
        COUNT(*) AS churned_subscriptions
    FROM dim_subscription
    WHERE status = 'Disconnected'
      AND end_date IS NOT NULL
    GROUP BY DATE_FORMAT(end_date, '%Y-%m')
),

active_at_start AS (
    SELECT
        d.bill_period,
        COUNT(DISTINCT s.subscription_id) AS active_subscriptions
    FROM dim_date d
    LEFT JOIN dim_subscription s
        ON s.activation_date <= STR_TO_DATE(
            CONCAT(d.bill_period, '-01'), '%Y-%m-%d'
        )
       AND (
            s.end_date IS NULL
            OR s.end_date >= STR_TO_DATE(
                CONCAT(d.bill_period, '-01'), '%Y-%m-%d'
            )
       )
    GROUP BY d.bill_period
)

SELECT
    d.bill_period,
    COALESCE(c.churned_subscriptions, 0) AS churned_subscriptions,
    a.active_subscriptions,
    ROUND(
        100.0 * COALESCE(c.churned_subscriptions, 0)
        / NULLIF(a.active_subscriptions, 0),
        2
    ) AS monthly_churn_rate_pct
FROM dim_date d
LEFT JOIN monthly_churn c
    ON d.bill_period = c.bill_period
LEFT JOIN active_at_start a
    ON d.bill_period = a.bill_period
ORDER BY d.bill_period;