-- Exercise 3: average number of products per order, per month, in the
-- analysis year.
--
-- Documented assumption: "number of products" is read as the number of
-- DISTINCT SKUs (products_id) in the order, i.e. basket breadth — not the
-- total unit quantity (that's qty_product, used in Exercise 4).

{{ config(materialized = 'view') }}

with orders as (

    select order_id, order_date
    from {{ ref('fct_orders') }}
    where extract(year from order_date) = {{ var('analysis_year') }}

),

order_products as (

    select order_id, n_distinct_products
    from {{ ref('int_sales_order_agg') }}

)

select
    date_trunc(o.order_date, month)      as order_month,
    round(avg(op.n_distinct_products), 2) as avg_products_per_order

from orders o
inner join order_products op on o.order_id = op.order_id
group by 1
order by 1