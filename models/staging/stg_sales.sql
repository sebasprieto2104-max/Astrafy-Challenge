-- Staging layer: 1:1 with the raw source, only renaming / casting.
-- No business logic lives here — that's the job of intermediate and marts.

with source as (

    select * from {{ source('raw_astrafy', 'sales') }}

),

renamed as (

    select
        order_id,
        customer_id,
        cast(products_id as integer)   as product_id,
        cast(date_date as date)        as order_date,
        cast(net_sales as numeric)     as net_sales,
        cast(qty as integer)           as quantity

    from source

)

select * from renamed