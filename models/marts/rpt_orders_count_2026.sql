-- Exercise 1: number of orders in the analysis year.

{{ config(materialized = 'view') }}

select count(*) as n_orders
from {{ ref('fct_orders') }}
where extract(year from order_date) = {{ var('analysis_year') }}