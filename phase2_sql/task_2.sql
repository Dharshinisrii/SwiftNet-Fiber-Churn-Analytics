# Question 2 : Analyze monthly customer retention by customer acquisition cohort

WITH customer_cohort AS (
    SELECT
        customer_id,
        DATE_FORMAT(MIN(activation_date), '%Y-%m') AS cohort_month
    FROM dim_subscription
    WHERE activation_date IS NOT NULL
    GROUP BY customer_id
),

cohort_size AS (
    SELECT
        cohort_month,
        COUNT(*) AS total_customers
    FROM customer_cohort
    GROUP BY cohort_month
),

monthly_retention AS (
    SELECT
        c.cohort_month,
        d.bill_period,
        COUNT(DISTINCT c.customer_id) AS retained_customers
    FROM customer_cohort c
    JOIN dim_date d
        ON d.bill_period >= c.cohort_month
    JOIN dim_subscription s
        ON s.customer_id = c.customer_id
       AND s.activation_date <= LAST_DAY(
            STR_TO_DATE(
                CONCAT(d.bill_period, '-01'),
                '%Y-%m-%d'
            )
       )
       AND (
            s.end_date IS NULL
            OR s.end_date > LAST_DAY(
                STR_TO_DATE(
                    CONCAT(d.bill_period, '-01'),
                    '%Y-%m-%d'
                )
            )
       )
    GROUP BY
        c.cohort_month,
        d.bill_period
)

SELECT
    r.cohort_month,
    r.bill_period,
    s.total_customers,
    r.retained_customers,
    ROUND(
        100.0 * r.retained_customers
        / NULLIF(s.total_customers, 0),
        2
    ) AS retention_pct
FROM monthly_retention r
JOIN cohort_size s
    ON r.cohort_month = s.cohort_month
ORDER BY
    r.cohort_month,
    r.bill_period;
