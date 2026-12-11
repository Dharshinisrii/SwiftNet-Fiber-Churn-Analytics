CREATE DATABASE swiftnet_fiber;

USE swiftnet_fiber;

CREATE TABLE dim_customer (
    customer_id VARCHAR(12) PRIMARY KEY,
    customer_name VARCHAR(100),
    gender VARCHAR(10),
    date_of_birth DATE,
    phone VARCHAR(20),
    email VARCHAR(100),
    city VARCHAR(50),
    area VARCHAR(100),
    pincode VARCHAR(10),
    premises_type VARCHAR(50),
    customer_segment VARCHAR(50),
    acquisition_channel VARCHAR(100),
    signup_date DATE,
    referred_by VARCHAR(20),
    kyc_status VARCHAR(30),
    preferred_language VARCHAR(30)
);

DESCRIBE dim_customer;

CREATE TABLE dim_plan (
    plan_id VARCHAR(20) NOT NULL,
    plan_name VARCHAR(100),
    segment VARCHAR(20),
    download_mbps INT,
    upload_mbps INT,
    post_fup_speed_mbps VARCHAR(20),
    bundles VARCHAR(255),
    monthly_rental DECIMAL(10,2),
    effective_from DATE,
    historical_monthly_rental DECIMAL(10,2),
    billing_cycles_offered VARCHAR(150),
    lock_in_options_months VARCHAR(50),
    status VARCHAR(30),
    launched_on DATE,
    is_unlimited VARCHAR(5),
    fup_gb VARCHAR(20),
    plan_key INT AUTO_INCREMENT PRIMARY KEY,
    UNIQUE KEY unique_plan_version (plan_id, effective_from)
);

DESCRIBE dim_plan;

CREATE TABLE dim_node (
    node_id VARCHAR(20) PRIMARY KEY,
    city VARCHAR(50),
    area VARCHAR(100),
    olt_vendor VARCHAR(50),
    commissioned_on DATE,
    port_capacity INT,
    backhaul_gbps INT
);

DESCRIBE dim_node;

CREATE TABLE dim_subscription (
    subscription_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20),
    plan_id VARCHAR(20),
    order_date DATE,
    installation_date DATE,
    activation_date DATE,
    end_date DATE,
    status VARCHAR(30),
    lock_in_months INT,
    end_reason VARCHAR(100),
    end_type VARCHAR(30),
    node_id VARCHAR(20),
    router_model VARCHAR(100),
    discount_approved_by VARCHAR(100),
    discount_pct DECIMAL(5,2)
);

CREATE TABLE fact_invoices (
    invoice_id VARCHAR(30) PRIMARY KEY,
    subscription_id VARCHAR(20),
    customer_id VARCHAR(20),
    billing_month DATE,
    invoice_date DATE,
    due_date DATE,
    plan_charge DECIMAL(10,2),
    discount_amt DECIMAL(10,2),
    outage_credit DECIMAL(10,2),
    late_fee DECIMAL(10,2),
    gst_amt DECIMAL(10,2),
    total_amount DECIMAL(10,2),
    amount_paid DECIMAL(10,2) NULL,
    payment_date DATE NULL,
    payment_status VARCHAR(30),
    payment_mode VARCHAR(50)
);

CREATE TABLE fact_usage (
    subscription_id VARCHAR(20),
    month DATE,
    download_gb DECIMAL(15,7),
    upload_gb DECIMAL(15,7),
    peak_hour_share DECIMAL(6,4),
    connected_devices INT,
    avg_speed_mbps DECIMAL(10,2),
    evening_avg_speed_mbps DECIMAL(10,2),
    downtime_min INT,
    uptime_pct DECIMAL(5,2)
);

CREATE TABLE retention_desk_case (
    customer_id VARCHAR(20),
    case_id VARCHAR(30),
    subscription_id VARCHAR(20),
    contact_date DATE,
    stated_reason VARCHAR(100),
    offer VARCHAR(100),
    accepted VARCHAR(5),
    outcome VARCHAR(30),
    handled_by VARCHAR(50),
    offer_policy_flag VARCHAR(30),
    handler_policy_flag VARCHAR(30),
    case_subscription_key VARCHAR(60)
);

CREATE TABLE fact_outages (
    outage_id VARCHAR(30) PRIMARY KEY,
    node_id VARCHAR(20),
    city VARCHAR(50),
    area VARCHAR(100),
    start_time DATETIME,
    end_time DATETIME,
    duration_min INT,
    root_cause VARCHAR(100),
    planned VARCHAR(10),
    customers_affected INT,
    reported_by VARCHAR(50)
);

CREATE TABLE fact_tickets (
    ticket_id VARCHAR(30) PRIMARY KEY,
    customer_id VARCHAR(20),
    subscription_id VARCHAR(20),
    channel VARCHAR(50),
    category VARCHAR(100),
    priority VARCHAR(10),
    assigned_agent VARCHAR(20),
    status VARCHAR(30),
    first_contact_resolution VARCHAR(10),
    csat_score INT NULL,
    description TEXT,
    created_at DATETIME,
    resolved_at VARCHAR(30) NULL
);

ALTER TABLE fact_tickets
MODIFY COLUMN resolved_at DATETIME NULL;

DESCRIBE fact_tickets;

CREATE TABLE dim_date (
    bill_period VARCHAR(7) PRIMARY KEY
);

LOAD DATA LOCAL INFILE 'C:/Users/DHARSHINISRII/Downloads/PROJECTS/finalproject1/SwiftNet_Fiber_Project_data/02_Cleaned_Data/dim_date.csv'
INTO TABLE swiftnet_fiber.dim_date
CHARACTER SET utf8mb4
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@bill_period)
SET bill_period = NULLIF(NULLIF(TRIM(@bill_period), ''), 'Null');

SHOW GLOBAL VARIABLES LIKE 'local_infile';

SHOW WARNINGS LIMIT 10;

SELECT bill_period FROM swiftnet_fiber.dim_date ORDER BY bill_period;

SHOW TABLES FROM swiftnet_fiber;
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_name LIKE '%review%' OR table_name LIKE '%nps%';



INSERT INTO dim_plan (plan_id, plan_name)
VALUES ('SF-HOME-150', 'Plan details unavailable in source catalog');

SHOW CREATE TABLE dim_plan;

UPDATE dim_subscription
SET plan_id = NULL
WHERE TRIM(plan_id) = '';

ALTER TABLE dim_subscription
ADD CONSTRAINT fk_subscription_plan
FOREIGN KEY (plan_id)
REFERENCES dim_plan(plan_id);

 
ALTER TABLE dim_subscription
ADD CONSTRAINT fk_subscription_node
FOREIGN KEY (node_id)
REFERENCES dim_node(node_id);

ALTER TABLE fact_invoices
ADD CONSTRAINT fk_invoice_subscription
FOREIGN KEY (subscription_id)
REFERENCES dim_subscription(subscription_id);

ALTER TABLE fact_usage
ADD CONSTRAINT fk_usage_subscription
FOREIGN KEY (subscription_id)
REFERENCES dim_subscription(subscription_id);

ALTER TABLE fact_tickets
ADD CONSTRAINT fk_ticket_subscription
FOREIGN KEY (subscription_id)
REFERENCES dim_subscription(subscription_id);

ALTER TABLE fact_tickets
ADD CONSTRAINT fk_ticket_customer
FOREIGN KEY (customer_id)
REFERENCES dim_customer(customer_id);

ALTER TABLE fact_outages
ADD CONSTRAINT fk_outage_node
FOREIGN KEY (node_id)
REFERENCES dim_node(node_id);

ALTER TABLE fact_invoices
ADD CONSTRAINT fk_invoice_customer
FOREIGN KEY (customer_id)
REFERENCES dim_customer(customer_id);

ALTER TABLE fact_usage
ADD COLUMN bill_period VARCHAR(7);

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'swiftnet_fiber'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME;

DESCRIBE fact_usage;

UPDATE fact_usage
SET bill_period = DATE_FORMAT(month, '%Y-%m');
  
ALTER TABLE fact_usage
ADD CONSTRAINT fk_usage_date
FOREIGN KEY (bill_period)
REFERENCES dim_date(bill_period);

ALTER TABLE fact_invoices
ADD COLUMN bill_period VARCHAR(7);

UPDATE fact_invoices
SET bill_period = DATE_FORMAT(billing_month, '%Y-%m');

ALTER TABLE fact_invoices
ADD CONSTRAINT fk_invoice_date
FOREIGN KEY (bill_period)
REFERENCES dim_date(bill_period);

ALTER TABLE fact_tickets
ADD COLUMN bill_period VARCHAR(7);

UPDATE fact_tickets
SET bill_period = DATE_FORMAT(created_at, '%Y-%m');

ALTER TABLE fact_tickets
ADD CONSTRAINT fk_ticket_date
FOREIGN KEY (bill_period)
REFERENCES dim_date(bill_period);

ALTER TABLE fact_outages
ADD COLUMN bill_period VARCHAR(7);

UPDATE fact_outages
SET bill_period = DATE_FORMAT(start_time, '%Y-%m');

ALTER TABLE fact_outages
ADD CONSTRAINT fk_outage_date
FOREIGN KEY (bill_period)
REFERENCES dim_date(bill_period);

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'swiftnet_fiber'
  AND REFERENCED_TABLE_NAME = 'dim_date'
ORDER BY TABLE_NAME;