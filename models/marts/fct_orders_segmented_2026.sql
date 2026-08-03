-- Exercise 6: one row per order, for the analysis_year var (2026) only,
-- with the order_segmentation column (Exercise 5's logic, computed once in
-- int_customer_order_rolling_12m and reused here — DRY).
--
-- This is also the model the LookML semantic layer (Part 2) points at for
-- the "New / Returning / VIP" business dashboard.

{{
    config(
        materialized = 'table',
        partition_by = {'field': 'order_date', 'data_type': 'date', 'granularity': 'month'},
        cluster_by = ['order_segmentation', 'customer_id']
    )
}}

with orders as (

    select * from {{ ref('fct_orders') }}
    where extract(year from order_date) = {{ var('analysis_year') }}

),

segmentation as (

    select order_id, prior_orders_12m, order_segmentation
    from {{ ref('int_customer_order_rolling_12m') }}

),

final as (

    select
        o.order_id,
        o.customer_id,
        o.order_date,
        o.net_sales,
        o.qty_product,
        s.prior_orders_12m,
        s.order_segmentation

    from orders o
    inner join segmentation s on o.order_id = s.order_id

)

select * from final