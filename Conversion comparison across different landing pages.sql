with user_session as(
  SELECT (select value.string_value from unnest (event_params) where key = 'page_location') as page_location
  , user_pseudo_id
  , CAST((SELECT value.int_value FROM UNNEST(event_params) WHERE key = 'ga_session_id') AS STRING) AS user_session_id
  , REGEXP_EXTRACT((SELECT value.string_value FROM UNNEST (event_params) WHERE key = 'page_location'), r'(?:\w+\:\/\/)?[^\/]+\/([^\?#]*)') AS page_path
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` 
where _TABLE_SUFFIX between '20200101' and '20201231'
and event_name in ('session_start')
),
user_purchase AS (
select user_pseudo_id
, CAST ((SELECT value.int_value FROM UNNEST (event_params) WHERE key = 'ga_session_id') AS string) AS user_session_id
from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
where _TABLE_SUFFIX between '20200101' and '20201231'
and event_name in ('purchase')
)
select page_path
, count(distinct s.user_session_id) as session_count
, count(distinct p.user_session_id) as purchase_count
, count(distinct p.user_session_id)/count(distinct s.user_session_id) as cr_to_purchase
from user_session s
left join user_purchase p using (user_session_id)
group by page_path
