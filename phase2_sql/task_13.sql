#Question 13: Calculate average customer satisfaction score by city

SELECT
    c.city,
    ROUND(AVG(t.csat_score), 2) AS avg_csat
FROM fact_tickets t
JOIN dim_customer c ON t.customer_id = c.customer_id
GROUP BY c.city
ORDER BY avg_csat DESC;