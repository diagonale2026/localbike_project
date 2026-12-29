-- tests/assert_products_non_negative_price.sql

select *
from {{ ref('stg_localbike_dataset__products') }}
where list_price < 0