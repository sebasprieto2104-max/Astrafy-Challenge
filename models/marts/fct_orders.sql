-- Exercise 4: one row per order, for the years in var('extended_years')
-- (2025 and 2026), mirroring stg_orders plus qty_product (total units
-- ordered). This is the central fact table — fct_orders_segmented_2026 and
-- the reporting marts all build on top of it via ref(), so the "number of
-- products" business rule lives in exactly one place (int_sales_order_agg).
--
-- BigQuery performance: partitioned by order_date (most queries filter by
-- year/month) and clustered by customer_id (the join/filter key used by
-- segmentation and customer-level reporting).

{{
    config(
        materialized = 'table',
        partition_by = {'field': 'order_date', 'data_type': 'date', 'granularity': 'month'},
        cluster_by = ['customer_id']
    )
}}

with orders as (

    select * from {{ ref('stg_orders') }}

),

order_products as (

    select * from {{ ref('int_sales_order_agg') }}

),

final as (

    select
        o.order_id,
        o.customer_id,
        o.order_date,
        o.net_sales,
        coalesce(op.qty_product, 0) as qty_product

    from orders o
    left join order_products op on o.order_id = op.order_id
    where extract(year from o.order_date) in ({{ var('extended_years') | join(', ') }})

)

select * from final