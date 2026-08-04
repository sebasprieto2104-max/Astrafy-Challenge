-- One row per order, aggregating its product lines from stg_sales.
-- Two distinct metrics are exposed on purpose (documented assumption):
--   * qty_product         -> total UNITS ordered (sum of quantity). Used by
--                            Exercise 4's qty_product column.
--   * n_distinct_products -> number of distinct SKUs in the order (basket
--                            size). Used by Exercise 3's "products per order".

with sales as (

    select * from {{ ref('stg_sales') }}

),

order_agg as (

    select
        order_id,
        sum(quantity)                      as qty_product,
        count(distinct product_id)         as n_distinct_products,
        count(*)                           as n_order_lines,
        sum(net_sales)                     as net_sales_from_lines

    from sales
    group by order_id

)

select * from order_agg