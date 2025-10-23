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
),
montly_reach_camp AS (
select date_part('year', ad_date) || '-' || date_part('month', ad_date) AS ad_month
, campaign_name
, COALESCE(sum(reach), 0) AS monthly_reach
FROM GROUPED_DATA
GROUP BY 1, 2
)
SELECT *
, monthly_reach - COALESCE(lag(monthly_reach) OVER (PARTITION BY campaign_name ORDER BY ad_month), 0) AS monthly_growth
FROM montly_reach_camp
ORDER BY monthly_growth DESC
LIMIT 1


