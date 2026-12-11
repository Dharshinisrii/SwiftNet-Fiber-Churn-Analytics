# Question 6: Analyze customer ticket volume before churn by comparing support tickets raised by churned and retained customers

WITH customer_status AS (
    SELECT
        customer_id,
        MAX(
            CASE
                WHEN status = 'Disconnected' THEN 1
                ELSE 0
            END
        ) AS churned
    FROM dim_subscription
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN cs.churned = 1 THEN 'Churned'
        ELSE 'Retained'
    END AS customer_type,
    COUNT(t.ticket_id) AS total_tickets,
    COUNT(DISTINCT t.customer_id) AS customers_with_tickets,
    ROUND(
        COUNT(t.ticket_id) /
        NULLIF(COUNT(DISTINCT t.customer_id), 0),
        2
    ) AS avg_tickets_per_customer
FROM fact_tickets t
JOIN customer_status cs
    ON t.customer_id = cs.customer_id
GROUP BY customer_type
ORDER BY total_tickets DESC;