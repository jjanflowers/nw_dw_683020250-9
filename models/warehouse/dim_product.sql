with products as(
    select * from {{ref('stg_products') }}
)


suppliers as (
    select * from {{ref('stg_suppliers') }}
)


select


from products p