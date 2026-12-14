with order_details as (
    select
        source_system,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from {{ ref('stg_order_details') }}
    union all
    select
        source_system,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from {{ ref('stg_legacy_order_details') }}
),

orders as (
    select
        source_system,
        order_id,
        employee_id,
        customer_id,
        order_date,
        shipped_date,
        shipper_id,
        paid_date
    from {{ ref('stg_orders') }}
    union all
    select
        source_system,
        order_id,
        employee_id,
        customer_id,
        order_date,
        shipped_date,
        shipper_id,
        paid_date
    from {{ ref('stg_legacy_orders') }}
)

select
    dt.date_key as order_date_key,
    c.customer_key,
    e.employee_key,
    p.product_key,
    coalesce(s.shipper_key, 0) as shipper_key,
    d.source_system,
    d.order_id,
    d.quantity,
    d.unit_price,
    d.discount,
    d.quantity * d.unit_price * (1 - d.discount) as net_amount,
    d.status_id,
    d.date_allocated,
    d.purchase_order_id,
    d.inventory_id,
    o.shipped_date,
    o.paid_date,
    current_timestamp as insertion_timestamp
from order_details d
join orders o
    on o.source_system = d.source_system
    and o.order_id = d.order_id
join {{ ref('dim_customer') }} c
    on c.customer_id = o.customer_id
join {{ ref('dim_employee') }} e
    on e.employee_id = o.employee_id
join {{ ref('dim_product') }} p
    on p.product_id = d.product_id
join {{ ref('dim_date') }} dt
    on dt.full_date = o.order_date
left join {{ ref('dim_shipper') }} s
    on s.shipper_id = o.shipper_id