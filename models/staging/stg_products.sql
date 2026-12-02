select
    id as product_id,
    product_code,
    product_name,
    description,
    standard_cost,
    list_price,
    reorder_level,
    target_level,
    quantity_per_unit,
    cast(discontinued as boolean) as discontinued,
    minimum_reorder_quantity,
    case
        when category like 'Dairy%' then 'Dairy products'
        else category
    end as category,
    cast(split_part(cast(supplier_ids as varchar), ';', 1) as integer) as supplier_id,
    attachments
from {{ source('raw', 'products') }}