with order_lines as (
    select
        o.source_system,
        o.order_id,
        o.employee_id,
        o.customer_id,
        o.shipper_id,
        o.order_date,
        o.shipped_date,
        o.paid_date,
        o.order_status_id as status_id,
        d.order_detail_id,
        d.product_id,
        d.quantity,
        d.unit_price,
        d.discount,
        d.date_allocated,
        d.purchase_order_id,
        d.inventory_id
    from {{ ref('stg_orders') }} o
    join {{ ref('stg_order_details') }} d
      on d.source_system = o.source_system
     and d.order_id = o.order_id

    union all

    select
        o.source_system,
        o.order_id,
        o.employee_id,
        o.customer_id,
        o.shipper_id,
        o.order_date,
        o.shipped_date,
        o.paid_date,
        o.order_status_id as status_id,
        d.order_detail_id,
        d.product_id,
        d.quantity,
        d.unit_price,
        d.discount,
        d.date_allocated,
        d.purchase_order_id,
        d.inventory_id
    from {{ ref('stg_legacy_orders') }} o
    join {{ ref('stg_legacy_order_details') }} d
      on d.source_system = o.source_system
     and d.order_id = o.order_id
),
joined as (
    select
        cast(strftime(o.order_date, '%Y%m%d') as integer) as order_date_key,
        c.customer_key,
        e.employee_key,
        p.product_key,
        coalesce(s.shipper_key, 0) as shipper_key,
        o.source_system,
        o.order_id,
        o.quantity,
        o.unit_price,
        o.discount,
        o.quantity * o.unit_price * (1 - o.discount) as net_amount,
        o.status_id,
        o.date_allocated,
        o.purchase_order_id,
        o.inventory_id,
        o.shipped_date,
        o.paid_date,
        current_timestamp as insertion_timestamp
    from order_lines o
    join {{ ref('dim_customer') }} c on c.customer_id = o.customer_id
    join {{ ref('dim_employee') }} e on e.employee_id = o.employee_id
    join {{ ref('dim_product') }} p on p.product_id = o.product_id
    left join {{ ref('dim_shipper') }} s on s.shipper_id = o.shipper_id
)

select * from joined
