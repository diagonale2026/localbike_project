-- tests/assert_stocks_non_negative.sql

select *
from {{ ref('stg_localbike_dataset__stocks') }}
where quantity < 0