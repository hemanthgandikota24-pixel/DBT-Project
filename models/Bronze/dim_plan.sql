select
    plan_id,
    plan_name,
    monthly_cost,
    speed_mbps,
    data_cap_gb,
    region_id
from {{ source('source', 'dim_plan') }}