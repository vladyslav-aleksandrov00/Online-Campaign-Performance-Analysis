WITH event_info AS (
  SELECT
    TIMESTAMP_MICROS(event_timestamp) AS event_timestamp,
    event_name,
    user_pseudo_id,
    CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING) AS user_session_id,
    traffic_source.source AS source,
    traffic_source.medium AS medium,
    traffic_source.name AS campaign
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` 
  WHERE event_name IN ('session_start', 'add_to_cart', 'begin_checkout', 'purchase')
),
event_counts AS (
  SELECT
    DATE(event_timestamp) AS event_date,
    source,
    medium,
    campaign,
    COUNT(DISTINCT user_session_id) AS user_sessions_count,
    COUNT(DISTINCT CASE WHEN event_name = 'session_start' THEN user_session_id END) AS count_session_start,
    COUNT(DISTINCT CASE WHEN event_name = 'add_to_cart' THEN user_session_id END) AS count_add_to_cart,
    COUNT(DISTINCT CASE WHEN event_name = 'begin_checkout' THEN user_session_id END) AS count_begin_checkout,
    COUNT(DISTINCT CASE WHEN event_name = 'purchase' THEN user_session_id END) AS count_purchase
  FROM event_info
  GROUP BY event_date, source, medium, campaign
),
event_conversion AS (
  SELECT
    event_date,
    source,
    medium,
    campaign,
    user_sessions_count,
    COALESCE(
      (count_add_to_cart * 100.0 / NULLIF(count_session_start, 0)),
      0
    ) AS visit_to_cart,
    COALESCE(
      (count_begin_checkout * 100.0 / NULLIF(count_session_start, 0)),
      0
    ) AS visit_to_checkout,
    COALESCE(
      (count_purchase * 100.0 / NULLIF(count_session_start, 0)),
      0
    ) AS visit_to_purchase
  FROM event_counts
)
SELECT
  event_date,
  source,
  medium,
  campaign,
  user_sessions_count,
  visit_to_cart,
  visit_to_checkout,
  visit_to_purchase
FROM event_conversion;