SELECT COUNT(*) AS total_customers
FROM dim_customer;

SELECT * FROM dim_customer;

SELECT COUNT(*) AS total_plans
FROM dim_plan;

SELECT * FROM dim_plan;

SET SQL_SAFE_UPDATES = 0;

SELECT COUNT(*) AS total_nodes
FROM dim_node;

SELECT * FROM dim_node;

SELECT COUNT(*) AS total_subscriptions
FROM dim_subscription;

SELECT * FROM fact_invoices;

SELECT COUNT(*) AS total_records
FROM fact_usage;

SELECT
    COUNT(*) AS total_records,
    SUM(subscription_id IS NULL) AS missing_subscription_id,
    SUM(month IS NULL) AS missing_month,
    SUM(download_gb IS NULL) AS missing_download_gb,
    SUM(upload_gb IS NULL) AS missing_upload_gb,
    SUM(avg_speed_mbps IS NULL) AS missing_avg_speed
FROM fact_usage;

SELECT
    SUM(peak_hour_share IS NULL) AS missing_peak_hour_share,
    SUM(connected_devices IS NULL) AS missing_connected_devices,
    SUM(evening_avg_speed_mbps IS NULL) AS missing_evening_speed,
    SUM(downtime_min IS NULL) AS missing_downtime,
    SUM(uptime_pct IS NULL) AS missing_uptime
FROM fact_usage;

SELECT
    subscription_id,
    month,
    COUNT(*) AS duplicate_count
FROM fact_usage
GROUP BY subscription_id, month
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS unmatched_subscriptions
FROM fact_usage f
LEFT JOIN dim_subscription s
    ON f.subscription_id = s.subscription_id
WHERE s.subscription_id IS NULL;

SELECT
    MIN(month) AS first_month,
    MAX(month) AS last_month,
    COUNT(DISTINCT month) AS total_months
FROM fact_usage;

SELECT COUNT(*) AS total_records
FROM retention_desk_case;

SELECT
    COUNT(*) AS total_records,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(case_id IS NULL) AS missing_case_id,
    SUM(subscription_id IS NULL) AS missing_subscription_id,
    SUM(contact_date IS NULL) AS missing_contact_date,
    SUM(stated_reason IS NULL) AS missing_stated_reason,
    SUM(offer IS NULL) AS missing_offer,
    SUM(outcome IS NULL) AS missing_outcome
FROM retention_desk_case;

SELECT case_id, COUNT(*) AS duplicate_count
FROM retention_desk_case
GROUP BY case_id
HAVING COUNT(*) > 1;

SELECT
    case_subscription_key,
    COUNT(*) AS duplicate_count
FROM retention_desk_case
GROUP BY case_subscription_key
HAVING COUNT(*) > 1;

SELECT *
FROM retention_desk_case
WHERE case_subscription_key = 'RET-2410-00008_SUB000916';

SELECT
    customer_id,
    case_id,
    subscription_id,
    contact_date,
    stated_reason,
    offer,
    accepted,
    outcome,
    handled_by,
    offer_policy_flag,
    handler_policy_flag,
    COUNT(*) AS duplicate_count
FROM retention_desk_case
GROUP BY
    customer_id,
    case_id,
    subscription_id,
    contact_date,
    stated_reason,
    offer,
    accepted,
    outcome,
    handled_by,
    offer_policy_flag,
    handler_policy_flag
HAVING COUNT(*) > 1;

SELECT *
FROM retention_desk_case
LIMIT 10;

SELECT COUNT(*) AS total_outages
FROM fact_outages;

SELECT
    SUM(outage_id IS NULL) AS missing_outage_id,
    SUM(node_id IS NULL) AS missing_node_id,
    SUM(start_time IS NULL) AS missing_start_time,
    SUM(end_time IS NULL) AS missing_end_time,
    SUM(planned IS NULL) AS missing_planned
FROM fact_outages;

SELECT outage_id, COUNT(*) AS duplicate_count
FROM fact_outages
GROUP BY outage_id
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS total_tickets
FROM fact_tickets;

SELECT
    SUM(ticket_id IS NULL) AS missing_ticket_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(subscription_id IS NULL) AS missing_subscription_id,
    SUM(csat_score IS NULL) AS missing_csat_score,
    SUM(created_at IS NULL) AS missing_created_at,
    SUM(resolved_at IS NULL OR TRIM(resolved_at) = '') AS missing_resolved_at
FROM fact_tickets;

SELECT ticket_id, COUNT(*) AS duplicate_count
FROM fact_tickets
GROUP BY ticket_id
HAVING COUNT(*) > 1;

SELECT resolved_at
FROM fact_tickets
WHERE resolved_at IS NOT NULL
  AND TRIM(resolved_at) <> ''
LIMIT 10;

SELECT * FROM fact_invoices;
SELECT * FROM fact_outages;
SELECT * FROM fact_tickets;
SELECT * FROM fact_usage;

SELECT COUNT(*) AS subscription_count
FROM dim_subscription
WHERE plan_id = 'SF-HOME-150';

UPDATE dim_subscription
SET plan_id = NULL
WHERE plan_id = 'SF-HOME-150';

DELETE FROM dim_plan
WHERE plan_id = 'SF-HOME-150';



