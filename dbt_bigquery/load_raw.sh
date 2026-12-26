#!/usr/bin/env bash
# Loads the original CSV into BigQuery. Safe to rerun: it replaces the table.
set -euo pipefail
cd "$(dirname "$0")"
: "${GCP_PROJECT:?Set GCP_PROJECT to your Google Cloud project id}"

bq --project_id="$GCP_PROJECT" --location=US mk --force --dataset "$GCP_PROJECT:shopping_raw"
bq --project_id="$GCP_PROJECT" --location=US load --replace --source_format=CSV --skip_leading_rows=1 \
  shopping_raw.purchases ../customer_shopping_behavior.csv \
  customer_id:INT64,age:INT64,gender:STRING,item_purchased:STRING,category:STRING,purchase_amount:NUMERIC,location:STRING,size:STRING,color:STRING,season:STRING,review_rating:NUMERIC,subscription_status:STRING,shipping_type:STRING,discount_applied:STRING,promo_code_used:STRING,previous_purchases:INT64,payment_method:STRING,frequency_of_purchases:STRING
