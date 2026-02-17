# Cross-Channel Marketing Analytics Dashboard

Unified ad performance reporting with BigQuery SQL and Looker Studio.

## Overview

This project builds a single analytics model from three ad platforms:

- Facebook Ads
- Google Ads
- TikTok Ads

The workflow standardizes each platform schema, merges data into one view, and creates a metrics layer for cross-channel reporting.

## Objective

Create a reusable pipeline and dashboard for:

- cross-platform performance comparison
- efficiency tracking (`CTR`, `CPC`, `CPM`, `CPA`, `ROAS`)
- campaign and ad-group level drill-down
- spend vs outcome optimization analysis

## Tech Stack

- `Google BigQuery` for storage and transformation
- `SQL` for schema normalization and KPI logic
- `Looker Studio` for dashboarding

## Repository Structure

- `README.md` project documentation
- `Data-Merging.sql` BigQuery views for unified data and calculated metrics
- `data/` raw CSV inputs
- `dashboard/` dashboard export assets

## Data Inputs

Files used in this repository:

- `data/01_facebook_ads.csv`
- `data/02_google_ads.csv`
- `data/03_tiktok_ads.csv`

## Data Model

The SQL in `Data-Merging.sql` creates two views:

1. `MarketingAnalytics.ads_unified`
2. `MarketingAnalytics.ads_unified_m`

### 1) Unified Base View: `ads_unified`

This view:

- maps platform-specific fields to a common structure
- adds a `platform` label (`facebook`, `google`, `tiktok`)
- fills unavailable platform fields with `NULL`
- merges all platforms using `UNION ALL`

Target reporting grain:

`date x platform x campaign x ad_group`

### 2) Metrics View: `ads_unified_m`

This view builds derived KPIs using `SAFE_DIVIDE`:

- `ctr = clicks / impressions`
- `cpc = cost / clicks`
- `cpm = (cost * 1000) / impressions`
- `cpa = cost / conversions`
- `roas = conversion_value / cost`

## Dashboard

Dashboard assets are in `dashboard/`:

- `dashboard/Dashboard.png`
- `dashboard/Ad_Marketing_Report.pdf`
- Live dashboard: `https://lookerstudio.google.com/reporting/c7a1d29a-1013-4a81-9e2e-1a8b7a4a5ab5`

![Dashboard Preview](dashboard/Dashboard.png)

Use these to preview or share the final one-page executive report.

## How To Run (BigQuery)

1. Create a BigQuery dataset named `MarketingAnalytics` (or update dataset names in SQL).
2. Load CSV files as tables:
   - `MarketingAnalytics.facebook_ads`
   - `MarketingAnalytics.google_ads`
   - `MarketingAnalytics.tiktok_ads`
3. Run `Data-Merging.sql` in BigQuery.
4. Connect `MarketingAnalytics.ads_unified_m` to Looker Studio.


