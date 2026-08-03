-- Fails if an order's net_sales (from stg_orders) doesn't reconcile with the
-- sum of its line items' net_sales (from stg_sales, via int_sales_order_agg).
-- A tolerance of 0.01 absorbs floating point rounding, not real discrepancies.

select
    o.order_id,
    o.net_sales          as order_net_sales,
    a.net_sales_from_lines,
    abs(o.net_sales - a.net_sales_from_lines) as diff

from {{ ref('stg_orders') }} o
inner join {{ ref('int_sales_order_agg') }} a on o.order_id = a.order_id
where abs(o.net_sales - a.net_sales_from_lines) > 0.01