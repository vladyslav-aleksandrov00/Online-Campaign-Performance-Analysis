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
select * from fb_ads
union all
select * from google_ads
)
select ad_date
, media_source
, 1.0 * COALESCE(SUM(value), 0) / SUM(spend) AS romi
from GROUPED_DATA
GROUP BY 1, 2
HAVING sum(spend) > 0
ORDER BY romi DESC
LIMIT 5


