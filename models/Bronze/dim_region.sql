select
    region_id,
    region_name,
    state,
    circle
from {{ source('source', 'dim_region') }}