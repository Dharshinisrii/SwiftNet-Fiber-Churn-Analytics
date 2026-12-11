#Question 12: Calculate monthly overdue invoice amounts

SELECT
    bill_period,
    SUM(total_amount - amount_paid) AS overdue_amount
FROM fact_invoices
WHERE payment_status <> 'Paid'
GROUP BY bill_period
ORDER BY bill_period;