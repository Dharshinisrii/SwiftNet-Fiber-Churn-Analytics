#Question 7: 
#Identify invoices with incorrect late fees by checking whether the previous month's payment was received after the 15th, as per SwiftNet's billing policy

WITH expected_late_fee AS (
    SELECT
        subscription_id,
        DATE_ADD(billing_month, INTERVAL 1 MONTH) AS next_billing_month,
        CASE
            WHEN payment_date IS NOT NULL
             AND DAY(payment_date) > 15
            THEN 100
            ELSE 0
        END AS expected_late_fee
    FROM fact_invoices
)
SELECT
    i.invoice_id,
    i.subscription_id,
    i.billing_month,
    i.late_fee AS actual_late_fee,
    e.expected_late_fee
FROM fact_invoices i
JOIN expected_late_fee e
    ON i.subscription_id = e.subscription_id
   AND i.billing_month = e.next_billing_month
WHERE COALESCE(i.late_fee, 0) <> e.expected_late_fee
ORDER BY i.billing_month;