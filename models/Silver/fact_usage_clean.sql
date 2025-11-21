with usage as (

    -- Use raw usage data (no type casting)
    select
        usage_id,
        customer_id,
        operator_id,
        plan_id,
        downloaded_gb,
        uploaded_gb,
        avg_speed_mbps,
        date as usage_date,

        -- Data Quality Flags
        case when operator_id = 9999 then true else false end as is_unknown_operator,
        case when downloaded_gb < 0 then 'Y' else 'N' end as invalid_download,
        case when uploaded_gb < 0 then 'Y' else 'N' end as invalid_upload

    from {{ ref('fact_broadband_usage') }}
),


plans as (

    -- GOLD dimension for plans
    select
        plan_id,
        plan_name,
        monthly_cost,
        speed_mbps,
        data_cap_gb,
        region_name,
        state,
        circle
    from {{ ref('dim_plan_final') }}
),


operator_dim as (

    -- GOLD dimension for operator
    select
        customer_id,
        operator_id,
        operator_name,
        operator_region
    from {{ ref('dim_operator_final') }}
),


joined as (

    select
        u.usage_id,
        u.customer_id,

        -- Correct Unknown/wrong operator using snapshot
        coalesce(op.operator_id, u.operator_id)     as operator_id,
        coalesce(op.operator_name, 'Unknown')       as operator_name,

        -- Gold plan dimension fields
        p.plan_name,
        p.monthly_cost,
        p.speed_mbps,
        p.data_cap_gb,

        u.downloaded_gb,
        u.uploaded_gb,
        u.avg_speed_mbps,

        -- Region mapping sourced from plan dimension
        p.region_name,
        p.state,
        p.circle,

        u.usage_date,

        -- Data quality flags
        u.is_unknown_operator,
        u.invalid_download,
        u.invalid_upload

    from usage u
    left join operator_dim op
        on u.customer_id = op.customer_id
    left join plans p
        on u.plan_id = p.plan_id
)

select *
from joined
