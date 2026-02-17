


-- First view: bring Facebook, Google, and TikTok into one common structure.
-- This makes cross-channel analysis easier without losing platform-specific fields.
CREATE OR REPLACE VIEW `MarketingAnalytics.ads_unified` AS

-- Facebook data:
-- ad_set fields are mapped to ad_group for consistency,
-- spend is renamed to cost, and non-Facebook metrics are set to NULL.
SELECT
  date,
  'facebook' AS platform,
  campaign_id,
  campaign_name,
  ad_set_id AS ad_group_id,
  ad_set_name AS ad_group_name,
  impressions,
  clicks,
  spend AS cost,
  conversions,
  engagement_rate,
  reach,
  frequency,
  video_views,
  CAST(NULL AS FLOAT64) AS conversion_value,
  CAST(NULL AS INT64) AS video_watch_25,
  CAST(NULL AS INT64) AS video_watch_50,
  CAST(NULL AS INT64) AS video_watch_75,
  CAST(NULL AS INT64) AS video_watch_100,
  CAST(NULL AS INT64) AS likes,
  CAST(NULL AS INT64) AS shares,
  CAST(NULL AS INT64) AS comments,
  CAST(NULL AS INT64) AS quality_score,
  CAST(NULL AS FLOAT64) AS search_impression_share,
  CAST(NULL AS FLOAT64) AS ctr_src,
  CAST(NULL AS FLOAT64) AS avg_cpc_src
FROM `MarketingAnalytics.facebook_ads`

UNION ALL

-- Google data:
-- keep native Google-only fields (conversion value, quality score, impression share),
-- store Google's own CTR/CPC in *_src columns, and fill non-Google fields with NULL.
SELECT
  date,
  'google' AS platform,
  campaign_id,
  campaign_name,
  ad_group_id,
  ad_group_name,
  impressions,
  clicks,
  cost,
  conversions,
  conversion_value,
  quality_score,
  search_impression_share,
  ctr AS ctr_src,
  avg_cpc AS avg_cpc_src,
  CAST(NULL AS INT64) AS video_views,
  CAST(NULL AS INT64) AS video_watch_25,
  CAST(NULL AS INT64) AS video_watch_50,
  CAST(NULL AS INT64) AS video_watch_75,
  CAST(NULL AS INT64) AS video_watch_100,
  CAST(NULL AS INT64) AS likes,
  CAST(NULL AS INT64) AS shares,
  CAST(NULL AS INT64) AS comments,
  CAST(NULL AS FLOAT64) AS engagement_rate,
  CAST(NULL AS INT64) AS reach,
  CAST(NULL AS FLOAT64) AS frequency,

FROM `MarketingAnalytics.google_ads`

UNION ALL

-- TikTok data:
-- adgroup fields are mapped to ad_group,
-- TikTok engagement/video metrics are kept, and non-TikTok fields are set to NULL.
SELECT
  date,
  'tiktok' AS platform,
  campaign_id,
  campaign_name,
  adgroup_id AS ad_group_id,
  adgroup_name AS ad_group_name,
  impressions,
  clicks,
  cost,
  conversions,
  video_views,
  video_watch_25,
  video_watch_50,
  video_watch_75,
  video_watch_100,
  likes,
  shares,
  comments,
  CAST(NULL AS FLOAT64) AS conversion_value,
  CAST(NULL AS FLOAT64) AS engagement_rate,
  CAST(NULL AS INT64) AS reach,
  CAST(NULL AS FLOAT64) AS frequency,
  CAST(NULL AS INT64) AS quality_score,
  CAST(NULL AS FLOAT64) AS search_impression_share,
  CAST(NULL AS FLOAT64) AS ctr_src,
  CAST(NULL AS FLOAT64) AS avg_cpc_src
FROM `MarketingAnalytics.tiktok_ads`;



-- Second view: add common KPIs on top of the unified table.
-- SAFE_DIVIDE avoids divide-by-zero issues (returns NULL instead of error).
CREATE OR REPLACE VIEW `MarketingAnalytics.ads_unified_m` AS
SELECT
  *,

  -- Cross-channel KPIs
  -- CTR = clicks / impressions
  SAFE_DIVIDE(clicks, impressions)       AS ctr,
  -- CPC = cost / clicks
  SAFE_DIVIDE(cost, clicks)              AS cpc,
  -- CPM = cost per 1,000 impressions
  SAFE_DIVIDE(cost * 1000, impressions)  AS cpm,
  -- CPA = cost / conversions
  SAFE_DIVIDE(cost, conversions)         AS cpa,
  -- ROAS = conversion_value / cost (only where conversion_value exists)
  SAFE_DIVIDE(conversion_value, cost)    AS roas,

FROM `MarketingAnalytics.ads_unified`;
