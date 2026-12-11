#Question 8: Identify invoices with missing or incorrect outage credits for affected customers.

WITH node_monthly_outage AS (
    SELECT
        node_id,
        DATE_FORMAT(start_time, '%Y-%m') AS outage_month,
        SUM(duration_min) AS total_downtime_min
    FROM fact_outages
    GROUP BY node_id, DATE_FORMAT(start_time, '%Y-%m')
    HAVING SUM(duration_min) > 1440
),
expected_credit AS (
    SELECT
        i.invoice_id,
        i.subscription_id,
        i.billing_month,
        i.outage_credit AS actual_credit,
        ROUND(
            (i.plan_charge / DAY(LAST_DAY(i.billing_month)))
            * CEIL(n.total_downtime_min / 1440),
            2
        ) AS expected_credit
    FROM fact_invoices i
    JOIN dim_subscription s
        ON i.subscription_id = s.subscription_id
    JOIN node_monthly_outage n
        ON s.node_id = n.node_id
       AND DATE_FORMAT(i.billing_month, '%Y-%m')
           = n.outage_month
)
SELECT *
FROM expected_credit
WHERE COALESCE(actual_credit, 0) <> expected_credit
ORDER BY billing_month;