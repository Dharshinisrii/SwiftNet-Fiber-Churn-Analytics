#Question 14: Calculate average ticket resolution time by priority

SELECT
    priority,
    ROUND(AVG(TIMESTAMPDIFF(
        HOUR, created_at, resolved_at
    )), 2) AS avg_hours
FROM fact_tickets
WHERE resolved_at IS NOT NULL
GROUP BY priority
ORDER BY avg_hours;

DESCRIBE fact_tickets;