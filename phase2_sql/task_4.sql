#Question 4: Analyze customer support SLA compliance by city and ticket priority

SELECT
    c.city,
    t.priority,
    COUNT(*) AS resolved_tickets,
    SUM(
        TIMESTAMPDIFF(
            HOUR, t.created_at, t.resolved_at
        ) <= CASE
            WHEN t.priority = 'P1' THEN 4
            WHEN t.priority = 'P2' THEN 24
            WHEN t.priority = 'P3' THEN 48
            WHEN t.priority = 'P4' THEN 72
        END
    ) AS tickets_within_sla,
    ROUND(
        100.0 * SUM(
            TIMESTAMPDIFF(
                HOUR, t.created_at, t.resolved_at
            ) <= CASE
                WHEN t.priority = 'P1' THEN 4
                WHEN t.priority = 'P2' THEN 24
                WHEN t.priority = 'P3' THEN 48
                WHEN t.priority = 'P4' THEN 72
            END
        ) / COUNT(*),
        2
    ) AS sla_compliance_pct
FROM fact_tickets t
JOIN dim_customer c
    ON t.customer_id = c.customer_id
WHERE t.resolved_at IS NOT NULL
GROUP BY c.city, t.priority
ORDER BY c.city, t.priority;