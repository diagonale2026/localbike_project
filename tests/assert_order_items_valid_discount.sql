-- tests/assert_order_items_valid_discount.sql

select *
from {{ ref('stg_localbike_dataset__order_items') }}
where discount < 0
   or discount > 1