with plans as (

    select
        plan_id,
        plan_name,
        monthly_cost,
        speed_mbps,
        data_cap_gb,
        region_id
    from {{ ref('dim_plan') }}

),

region as (

    select 
        region_id,
        region_name,
        state,
        circle
    from {{ ref('dim_region') }}

),

joined as (

    select
        p.plan_id,
        p.plan_name,
        p.monthly_cost,
        p.speed_mbps,
        p.data_cap_gb,
        r.region_name,
        r.state,
        r.circle
    from plans p
    left join region r 
        on p.region_id = r.region_id
)

select * 
from joined