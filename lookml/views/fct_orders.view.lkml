#
# Maps directly to dbt model marts.fct_orders (Exercise 4): one row per
# order, 2025 and 2026. General-purpose order-level explore — use
# fct_orders_segmented_2026 instead when the question involves New/
# Returning/VIP segmentation.
#
view: fct_orders {
  extends: [orders_common]

  sql_table_name: `@{GCP_PROJECT}.@{BQ_DATASET_MARTS}.fct_orders` ;;

  # AI / Conversational Analytics guidance: this view covers 2025-2026 and
  # has NO segmentation column. If a business question mentions "New",
  # "Returning", "VIP", or "customer segment", use fct_orders_segmented_2026
  # instead, not this one.
}