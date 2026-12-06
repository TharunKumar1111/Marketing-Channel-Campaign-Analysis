CREATE DATABASE  marketing_channel_performance;

USE marketing_channel_performance;

CREATE TABLE merged_marketing (
    date DATE,
    channel VARCHAR(100),
    campaign VARCHAR(100),
    impressions INT,
    clicks INT,
    spend DECIMAL(12,2),
    user_id BIGINT,
    subscription_start_date DATE,
    plan VARCHAR(100),
    revenue_first_90_days DECIMAL(12,2)
);

SET GLOBAL local_infile = 1;

SHOW GLOBAL VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE 'C:/Users/tharu/Downloads/merged_cleaned_data.csv'
INTO TABLE merged_marketing
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    date,
    channel,
    campaign,
    impressions,
    clicks,
    spend,
    user_id,
    subscription_start_date,
    plan,
    revenue_first_90_days
);

select * from merged_marketing;
select count(*) from merged_marketing;


#total advertising spend for each campaign
SELECT
    channel,
    campaign,
    SUM(spend) AS total_spend
FROM merged_marketing
GROUP BY channel, campaign;

#impressions  each campaign generated
SELECT
    channel,
    campaign,
    SUM(impressions) AS total_impressions
FROM merged_marketing
GROUP BY channel, campaign;

#Total Clicks by Campaign
SELECT
    channel,
    campaign,
    SUM(clicks) AS total_clicks
FROM merged_marketing
GROUP BY channel, campaign;

#Click-Through Rate (CTR) by Campaign
SELECT
    channel,
    campaign,
    ROUND(SUM(clicks) * 100.0 / SUM(impressions), 2) AS CTR
FROM merged_marketing
GROUP BY channel, campaign;

#Cost Per Click (CPC) by Campaign
SELECT
    channel,
    campaign,
    ROUND(SUM(spend) / NULLIF(SUM(clicks), 0), 2) AS CPC
FROM (
    SELECT DISTINCT
        date, channel, campaign, spend, clicks
    FROM merged_marketing
) AS daily
GROUP BY channel, campaign;

#Total Signups by Campaign
SELECT
    channel,
    campaign,
    COUNT(DISTINCT user_id) AS total_signups
FROM merged_marketing
GROUP BY channel, campaign
ORDER BY total_signups DESC;

#Total Paying Subscribers by Campaign
SELECT
    channel,
    campaign,
    COUNT(DISTINCT CASE
        WHEN subscription_start_date IS NOT NULL
        THEN user_id
    END) AS paying_subscribers
FROM merged_marketing
GROUP BY channel, campaign
ORDER BY paying_subscribers DESC;

#Cost Per Signup (CPS) by Campaign
SELECT
    channel,
    campaign,
    ROUND(SUM(spend) / COUNT(DISTINCT user_id), 2) AS cost_per_signup
FROM merged_marketing
GROUP BY channel, campaign;

#Cost Per Paying Subscriber by Campaign
SELECT
    channel,
    campaign,
    ROUND(
        SUM(spend) / COUNT(DISTINCT CASE
            WHEN subscription_start_date IS NOT NULL
            THEN user_id
        END), 2
    ) AS cost_per_paying_subscriber
FROM merged_marketing
GROUP BY channel, campaign;

#Return on Ad Spend (ROAS) by Campaign
SELECT
    channel,
    campaign,
    ROUND(
        SUM(revenue_first_90_days) / NULLIF(SUM(spend), 0), 2
    ) AS ROAS
FROM (
    SELECT DISTINCT
        date, channel, campaign, spend,
        user_id, revenue_first_90_days
    FROM merged_marketing
) AS daily
GROUP BY channel, campaign;

#Monthly Campaign Performance
SELECT
    MONTH(date) AS month,
    channel,
    campaign,
    ROUND(SUM(spend), 2) AS total_spend,
    SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks
FROM (
    SELECT DISTINCT
        date, channel, campaign,
        spend, impressions, clicks
    FROM merged_marketing
) AS daily
GROUP BY month, channel, campaign
ORDER BY month, channel, campaign;

#Identify Campaigns That Stopped Running
SELECT
    channel,
    campaign,
    MAX(date) AS last_active_date
FROM merged_marketing
GROUP BY channel, campaign
ORDER BY last_active_date;

