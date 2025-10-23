with fb_ads as (
select ad_date
, 'Facebook Ads' as media_source
, campaign_name
, adset_name
, spend
, impressions
, reach
, clicks
, leads
, value
from public.facebook_ads_basic_daily as fd
	left join public.facebook_campaign as fc
		on fd.campaign_id = fc.campaign_id
	left join public.facebook_adset as fa
		on fa.adset_id = fd.adset_id
		)
	,
	google_ads as (	
select ad_date
, 'Google Ads' as media_source
, campaign_name
, adset_name
, spend
, impressions
, reach
, clicks
, leads
, value
from public.google_ads_basic_daily
), GROUPED_DATA as
(
select * from fb_ads WHERE ad_date IS NOT NULL
union all
select * from google_ads WHERE ad_date IS NOT NULL
)
select date_trunc('week', ad_date)::date AS week_start
, campaign_name
, sum(value)
from GROUPED_DATA
GROUP BY 1, 2
ORDER BY 3 DESC
LIMIT 1
