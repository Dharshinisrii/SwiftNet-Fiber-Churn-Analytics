#Question 10: Calculate monthly revenue by subscription plan

SELECT
    billing_month,
    plan_id,
    SUM(plan_charge) AS revenue
FROM fact_invoices i
JOIN dim_subscription s
    ON i.subscription_id = s.subscription_id
GROUP BY billing_month, plan_id
ORDER BY billing_month, revenue DESC;