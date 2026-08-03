#
# Maps to dbt model marts.fct_orders_segmented_2026 (Exercise 6): one row
# per order placed in 2026, with order_segmentation (New / Returning / VIP).
# This is the primary view for the marketing/sales dashboard (Part 3) and
# for any question involving customer segmentation.
#
view: fct_orders_segmented_2026 {
  extends: [orders_common]

  sql_table_name: `@{GCP_PROJECT}.@{BQ_DATASET_MARTS}.fct_orders_segmented_2026` ;;

  dimension: prior_orders_12m {
    type: number
    label: "Prior Orders (Trailing 12 Months)"
    sql: ${TABLE}.prior_orders_12m ;;
    description: "Number of orders this customer placed in the 12 calendar months strictly before this order. This is the raw driver behind order_segmentation: 0 -> New, 1-3 -> Returning, 4+ -> VIP."
  }

  dimension: order_segmentation {
    type: string
    label: "Customer Segment"
    sql: ${TABLE}.order_segmentation ;;
    description: "New: this is the customer's first order in the trailing 12 months. Returning: the customer's 2nd-4th order in the trailing 12 months. VIP: the customer's 5th+ order in the trailing 12 months."
    suggestions: ["New", "Returning", "VIP"]
  }

  # ---------------------------------------------------------------------
  # Per-segment measures. Defined explicitly so "how many VIP orders" and
  # "VIP revenue" resolve to a single, unambiguous measure — these are the
  # most common marketing questions, and this also keeps Conversational
  # Analytics from having to construct its own filter logic for them.
  # ---------------------------------------------------------------------

  measure: count_new {
    type: count
    label: "New Orders"
    description: "Number of orders where order_segmentation = New."
    filters: [order_segmentation: "New"]
    drill_fields: [order_id, order_date, customer_id, net_sales]
  }

  measure: count_returning {
    type: count
    label: "Returning Orders"
    description: "Number of orders where order_segmentation = Returning."
    filters: [order_segmentation: "Returning"]
    drill_fields: [order_id, order_date, customer_id, net_sales]
  }

  measure: count_vip {
    type: count
    label: "VIP Orders"
    description: "Number of orders where order_segmentation = VIP."
    filters: [order_segmentation: "VIP"]
    drill_fields: [order_id, order_date, customer_id, net_sales]
  }

  measure: revenue_new {
    type: sum
    sql: ${net_sales} ;;
    filters: [order_segmentation: "New"]
    value_format_name: usd
    label: "New Customer Revenue"
  }

  measure: revenue_returning {
    type: sum
    sql: ${net_sales} ;;
    filters: [order_segmentation: "Returning"]
    value_format_name: usd
    label: "Returning Customer Revenue"
  }

  measure: revenue_vip {
    type: sum
    sql: ${net_sales} ;;
    filters: [order_segmentation: "VIP"]
    value_format_name: usd
    label: "VIP Customer Revenue"
  }

  measure: pct_orders_vip {
    type: number
    label: "% of Orders that are VIP"
    value_format_name: percent_1
    sql: 1.0 * ${count_vip} / nullif(${count}, 0) ;;
    description: "Share of total orders placed by VIP customers — a core loyalty/retention KPI."
  }
}