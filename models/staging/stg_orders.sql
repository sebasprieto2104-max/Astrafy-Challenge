-- Staging layer: 1:1 with the raw source, only renaming / casting.
-- No business logic lives here — that's the job of intermediate and marts.

with source as (

    select * from {{ source('raw_astrafy', 'orders') }}

),

renamed as (

    select
        orders_id                      as order_id,
        customers_id                   as customer_id,
        cast(date_date as date)        as order_date,
        cast(net_sales as numeric)     as net_sales

    from source

)

select * from renamed