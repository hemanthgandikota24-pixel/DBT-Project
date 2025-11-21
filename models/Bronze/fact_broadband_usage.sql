select
    usage_id,
    customer_id,
    operator_id,
    plan_id,
    downloaded_gb,
    uploaded_gb,
    avg_speed_mbps,
    date
from {{ source('source', 'fact_broadband_usage') }}