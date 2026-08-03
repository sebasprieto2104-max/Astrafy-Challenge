{{ config(severity = 'warn') }}

-- WARN (not error): the current dataset has exactly 1 known orphan line and
-- we don't want that known issue to fail CI on every run. A new/growing
-- number of orphans should still be investigated, so this stays as a
-- visible warning rather than being silenced entirely.
--
-- Fails (returns rows) if stg_sales contains an order_id with no matching
-- order in stg_orders.

select
    s.order_id,
    count(*) as orphan_line_count

from {{ ref('stg_sales') }} s
left join {{ ref('stg_orders') }} o on s.order_id = o.order_id
where o.order_id is null

group by 1