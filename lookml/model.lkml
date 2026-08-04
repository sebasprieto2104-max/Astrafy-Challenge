connection: "astrafy_bigquery"  # name of the BigQuery connection configured in Looker's admin panel

include: "/views/*.view.lkml"

# Portable across dev/staging/prod without editing every view's
# sql_table_name — only these two constants change per environment.
constant: GCP_PROJECT {
  value: "your-gcp-project-id"
}
constant: BQ_DATASET_MARTS {
  value: "dbt_prod_marts"
}

datagroup: astrafy_default_datagroup {
  # dbt models run once/day in this scenario; PDTs and cache should follow.
  sql_trigger: SELECT MAX(order_date) FROM `@{GCP_PROJECT}.@{BQ_DATASET_MARTS}.fct_orders` ;;
  max_cache_age: "24 hours"
}
persist_with: astrafy_default_datagroup

# ---------------------------------------------------------------------------
# Explore: general-purpose order analysis, 2025-2026, no segmentation.
# ---------------------------------------------------------------------------
explore: fct_orders {
  label: "Orders (2025-2026)"
  description: "Order-level data for 2025 and 2026. Use this explore for revenue, order count, and units-ordered questions that do NOT involve customer segmentation (New/Returning/VIP) — for those, use the Orders — 2026 Customer Segmentation explore instead, since segmentation is only computed for 2026."

  group_label: "Sales & Revenue"
}

# ---------------------------------------------------------------------------
# Explore: 2026 orders with customer segmentation — the primary explore for
# the marketing dashboard (Part 3) and for any New/Returning/VIP question.
# ---------------------------------------------------------------------------
explore: fct_orders_segmented_2026 {
  label: "Orders — 2026 Customer Segmentation"
  description: "2026 orders only, each tagged with its customer segment (New, Returning, VIP). This is the explore to use for any question about customer loyalty tiers, repeat purchase behavior, or segment-level revenue. Data is scoped to calendar year 2026 only."

  group_label: "Sales & Revenue"

  always_filter: {
    filters: [fct_orders_segmented_2026.order_date_year: "2026"]
  }
}