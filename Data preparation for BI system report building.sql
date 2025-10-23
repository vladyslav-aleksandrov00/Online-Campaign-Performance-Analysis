SELECT timestamp_micros(event_timestamp) as event_timestamp
, user_pseudo_id
, (SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS session_id
, event_name
, geo.country as country
, device.category as device
, (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'source') AS source
, (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'medium') AS medium
, (SELECT value.string_value FROM UNNEST(event_params) WHERE key = 'campaign') AS campaign
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` 
WHERE _TABLE_SUFFIX BETWEEN '20210101' AND '20211231'
  AND event_name IN ('session_start', 'view_item', 'ad_to_cart', 'begin_checkout', 'add_shipping_info', 'add_payment_info', 'purchase')


