#Question 15: Calculate monthly ticket volume by category

SELECT
    bill_period,
    category,
    COUNT(*) AS ticket_count
FROM fact_tickets
GROUP BY bill_period, category
ORDER BY bill_period, ticket_count DESC;