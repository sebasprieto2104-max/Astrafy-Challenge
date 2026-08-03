-- Exercise 2: number of orders per month in the analysis year.

{{ config(materialized = 'view') }}

select
    date_trunc(order_date, month) as order_month,
    count(*)                      as n_orders

from {{ ref('fct_orders') }}
where extract(year from order_date) = {{ var('analysis_year') }}
group by 1
order by 1