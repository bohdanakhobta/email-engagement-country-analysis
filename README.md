# Email Engagement Country Analysis

## Project Overview

This SQL project analyses account activity and email engagement metrics by country.  
The analysis combines account-level data with email performance data to identify the top countries by account count and sent email volume.

## Business Problem

Marketing and product teams need to understand which countries generate the highest user activity and email engagement.  
This analysis helps identify key markets based on account volume and email communication performance.

## Data Sources

- `account` — account information, including verification and subscription status
- `account_session` — connection between accounts and sessions
- `session` — session dates
- `session_params` — country-level session attributes
- `email_sent` — sent email messages
- `email_open` — opened email messages
- `email_visit` — email visit events

## Metrics

- Account count
- Sent messages
- Opened messages
- Visited messages
- Total account count by country
- Total sent messages by country
- Country rank by account count
- Country rank by sent message count

## What this analysis shows

- Which countries have the highest number of accounts
- Which countries generate the highest email sending activity
- How email engagement differs by country and account attributes
- Top countries based on account volume and email activity

## SQL File

`email_engagement_country_analysis.sql`

## Skills Demonstrated

- SQL CTEs
- Aggregations
- UNION ALL
- LEFT JOINs
- Window functions
- DENSE_RANK
- Country-level segmentation
- Email engagement analysis
