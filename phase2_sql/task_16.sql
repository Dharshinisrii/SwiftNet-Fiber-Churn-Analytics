#Question 16: Calculate monthly revenue by city

SELECT
    c.city,
    i.bill_period,
    SUM(i.amount_paid) AS revenue
FROM fact_invoices i
JOIN dim_customer c ON i.customer_id = c.customer_id
GROUP BY c.city, i.bill_period
ORDER BY i.bill_period, revenue DESC;