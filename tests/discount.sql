--ส่วนลดอยู่ระหว่าง 0 ถึง 1

select source_system, order_id, discount
from {{ ref('fact_sales') }}
where discount < 0
    or discount > 1