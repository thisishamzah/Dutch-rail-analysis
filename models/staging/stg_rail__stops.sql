{{ config(materialized='table') }} -- reads the large files only once

select
    cast("Stop:RDT-ID" as bigint) as stop_id,
    cast("Service:RDT-ID" as bigint) as service_id,
    cast("Service:Date" as date) as service_date,
    "Service:Type" as service_type,
    "Service:Company" as company,
    "Service:Train number" as train_number,
    upper("Stop:Station code") as station_code,
    "Stop:Station name" as station_name,
    cast("Stop:Arrival time" as timestamptz) as arrival_at,
    cast("Stop:Arrival delay" as integer) as arrival_delay,
    cast("Stop:Arrival cancelled" as boolean) as is_arrival_cancelled,
    cast("Stop:Departure time" as timestamptz) as departure_at,
    cast("Stop:Departure delay" as integer) as departure_delay,
    cast("Stop:Departure cancelled" as boolean) as is_departure_cancelled

from {{ source('rail', 'services') }}

-- replacement buses and metros have no measured delay, the source always says 0
where "Service:Type" not like '%ipv trein' and "Service:Type" <> 'Bus'
