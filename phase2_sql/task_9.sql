#Question 9: Analyze monthly customer churn rate by subscription plan

WITH monthly_plan_churn AS (
    SELECT
        d.bill_period,
        s.plan_id,

        COUNT(
            CASE
                WHEN DATE_FORMAT(s.end_date, '%Y-%m') = d.bill_period
                THEN s.subscription_id
            END
        ) AS churned_subscriptions,

        COUNT(
            CASE
                WHEN s.activation_date < STR_TO_DATE(
                    CONCAT(d.bill_period, '-01'), '%Y-%m-%d'
                )
                AND (
                    s.end_date IS NULL
                    OR s.end_date >= STR_TO_DATE(
                        CONCAT(d.bill_period, '-01'), '%Y-%m-%d'
                    )
                )
                THEN s.subscription_id
            END
        ) AS active_subscriptions

    FROM dim_date d
    CROSS JOIN dim_subscription s
    GROUP BY d.bill_period, s.plan_id
)
SELECT
    bill_period,
    plan_id,
    churned_subscriptions,
    active_subscriptions,
    ROUND(
        100.0 * churned_subscriptions /
        NULLIF(active_subscriptions, 0),
        2
    ) AS monthly_churn_rate_pct
FROM monthly_plan_churn
ORDER BY bill_period, monthly_churn_rate_pct DESC;
