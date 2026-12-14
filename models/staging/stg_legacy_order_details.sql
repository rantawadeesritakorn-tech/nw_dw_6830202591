select
    'legacy' as source_system,
    id as order_detail_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    cast(discount as double) as discount,
    cast(date_allocated as date) as date_allocated,
    status_id,
    purchase_order_id,
    inventory_id
from {{ source('raw', 'legacy_order_details') }}