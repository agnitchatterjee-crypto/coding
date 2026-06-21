{{ config(materialized='table') }}

with date_spine as (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2020-01-01' as date)",
        end_date="cast('2030-12-31' as date)"
    ) }}
)

select
    {{ generate_date_key('cast(date_day as date)') }}                           as date_key,
    cast(date_day as date)                                                      as full_date,
    year(cast(date_day as date))                                                as calendar_year,
    month(cast(date_day as date))                                               as calendar_month,
    monthname(cast(date_day as date))                                           as month_name,
    day(cast(date_day as date))                                                 as calendar_day,
    quarter(cast(date_day as date))                                             as quarter_number,
    case when dayofweek(cast(date_day as date)) in (1, 7) then true
         else false end                                                         as is_weekend
from date_spine
