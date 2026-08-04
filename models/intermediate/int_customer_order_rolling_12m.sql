-- For every order, counts how many orders the SAME customer placed in the
-- {{ var('segmentation_lookback_months') }} months strictly BEFORE this
-- order (calendar months, not a fixed day count), then classifies the order
-- as New / Returning / VIP.
--
-- A self-join on customer_id is used instead of a window RANGE frame,
-- because BigQuery's window RANGE frame only accepts numeric offsets
-- (e.g. a fixed 365-day window), which drifts across leap years / months
-- of different lengths. DATE_SUB(order_date, INTERVAL 12 MONTH) gives
-- exact calendar-month semantics, matching the spec's "12 months prior".

with orders as (

    select * from {{ ref('stg_orders') }}

),

prior_orders as (

    select
        a.order_id,
        a.customer_id,
        a.order_date,
        count(b.order_id) as prior_orders_12m

    from orders a
    left join orders b
        on  a.customer_id = b.customer_id
        and b.order_date >= date_sub(a.order_date, interval {{ var('segmentation_lookback_months') }} month)
        and b.order_date <  a.order_date

    group by 1, 2, 3

)

select
    order_id,
    customer_id,
    order_date,
    prior_orders_12m,
    {{ get_order_segment('prior_orders_12m') }} as order_segmentation

from prior_orders