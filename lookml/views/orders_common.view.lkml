#
# Base set of dimensions/measures shared by every order-level view in this
# project. Never queried directly (extension: required) — fct_orders.view
# and fct_orders_segmented_2026.view.lkml both `extend` it, so the
# order_id/date/net_sales/qty_product definitions exist exactly once (DRY)
# instead of being copy-pasted per view.
#
view: orders_common {
  extension: required

  dimension: order_id {
    primary_key: yes
    hidden: yes  # technical identifier, not useful for a business user to group/filter by
    type: number
    sql: ${TABLE}.order_id ;;
  }

  dimension: customer_id {
    hidden: yes
    type: number
    sql: ${TABLE}.customer_id ;;
    description: "Internal customer identifier. Hidden from the field picker; used for joins and drill-through only."
  }

  dimension_group: order {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.order_date ;;
    description: "The date the order was placed."
    convert_tz: no
  }

  dimension: net_sales {
    type: number
    value_format_name: usd
    sql: ${TABLE}.net_sales ;;
    description: "Net sales amount for this order."
  }

  dimension: qty_product {
    type: number
    label: "Units Ordered"
    sql: ${TABLE}.qty_product ;;
    description: "Total number of product units (sum of quantity across all lines) in this order."
  }

  measure: count {
    type: count
    label: "Number of Orders"
    description: "Count of orders. Use this for 'how many orders' questions."
    drill_fields: [order_id, order_date, customer_id, net_sales, qty_product]
  }

  measure: total_net_sales {
    type: sum
    sql: ${net_sales} ;;
    value_format_name: usd
    label: "Total Revenue"
    description: "Sum of net_sales across orders. This is the primary revenue metric."
  }

  measure: average_order_value {
    type: number
    sql: ${total_net_sales} / nullif(${count}, 0) ;;
    value_format_name: usd
    label: "Average Order Value (AOV)"
    description: "Total revenue divided by number of orders."
  }

  measure: total_units_ordered {
    type: sum
    sql: ${qty_product} ;;
    label: "Total Units Ordered"
    description: "Sum of qty_product (total product units) across orders."
  }

  measure: average_units_per_order {
    type: number
    sql: ${total_units_ordered} / nullif(${count}, 0) ;;
    value_format: "0.00"
    label: "Average Units per Order"
    description: "Average number of product units per order (basket size, by quantity)."
  }
}