#Question 5: Analyze total outage minutes and outage frequency for each network node

SELECT
    n.node_id,
    COUNT(o.outage_id) AS total_outages,
    SUM(o.duration_min) AS total_outage_minutes,
    ROUND(AVG(o.duration_min), 2) AS avg_outage_minutes,
    SUM(o.customers_affected) AS total_customers_affected
FROM dim_node n
LEFT JOIN fact_outages o
    ON n.node_id = o.node_id
GROUP BY n.node_id
ORDER BY total_outage_minutes DESC;