#Question 11: Calculate monthly invoice collection rate

SELECT
    bill_period,
    ROUND(100 * SUM(amount_paid) / SUM(total_amount), 2) AS collection_rate_pct
FROM fact_invoices
GROUP BY bill_period
ORDER BY bill_period;

DESCRIBE fact_invoices;