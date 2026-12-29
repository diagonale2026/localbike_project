-- tests/assert_order_items_positive_values.sql

select *
from {{ ref('stg_localbike_dataset__order_items') }}
where quantity <= 0
   or list_price < 0