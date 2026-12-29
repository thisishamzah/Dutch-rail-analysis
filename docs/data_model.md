# Data model

```mermaid
erDiagram
    dim_stations ||--o{ fct_stops : ""
    dim_stations ||--o{ fct_station_hours : ""
    dim_stations ||--o{ bridge_disruption_stations : ""
    dim_dates ||--o{ fct_stops : ""
    dim_dates ||--o{ fct_station_hours : ""
    dim_dates ||--o{ fct_services : ""
    dim_dates ||--o{ fct_disruptions : ""
    fct_services ||--|{ fct_stops : ""
    fct_disruptions ||--o{ bridge_disruption_stations : ""
    fct_disruptions ||--o{ fct_disruption_impact : ""
    fct_weather_hourly |o--o{ fct_station_hours : ""

    dim_dates {
        date date_day PK
    }
    dim_stations {
        text station_code PK
        int weather_station_id FK
    }
    fct_stops {
        int stop_id PK
        int service_id FK
        text station_code FK
        date service_date FK
    }
    fct_services {
        int service_id PK
        date service_date FK
    }
    fct_disruptions {
        int disruption_id PK
        date date_day FK
    }
    bridge_disruption_stations {
        int disruption_id FK
        text station_code FK
    }
    fct_disruption_impact {
        int disruption_id PK
        text period PK
    }
    fct_weather_hourly {
        int weather_station_id PK
        timestamp hour_utc PK
    }
    fct_station_hours {
        text station_code PK
        timestamp hour_utc PK
        date date_day FK
    }
```

## Tables

| Table | One row is |
| --- | --- |
| `dim_dates` | a day |
| `dim_stations` | a station, with its nearest weather station |
| `fct_stops` | a train at a station |
| `fct_services` | a train from start to end |
| `fct_disruptions` | a disruption announced by NS |
| `bridge_disruption_stations` | a disruption and a station it affects |
| `fct_disruption_impact` | a disruption and a period: before, during or after |
| `fct_weather_hourly` | a weather station and an hour |
| `fct_station_hours` | a station and an hour, with trains, disruptions and weather together |

Start with `fct_station_hours` for a dashboard or a model. It is much smaller than `fct_stops`, and its columns can be added up: divide `delayed_trains` by `planned_trains - cancelled_trains` for the share of late trains.

## Definitions

- **Delay**: minutes late on arrival. At the first station there is no arrival, so the departure counts.
- **Late**: five minutes or more.
- **Cancelled stop**: the arrival was cancelled, or the departure at the first station. Cancelled stops have no delay.
- **Cancelled train**: every stop was cancelled.
- **Disrupted hour**: NS had announced a disruption at that station at some point during the hour.
- **Before and after a disruption**: the two hours around it, at the affected stations. Disruptions longer than 24 hours are left out, they are mostly planned work.

- **Normal**: the share late or cancelled at the same station, in the same month, hour and part of the week (weekdays or weekend), without a disruption. `fct_disruption_impact` has it next to the real numbers. The `weather` analysis does the same with dry hours.

An hour has one weather type, the first that fits:

| Weather | When |
| --- | --- |
| Snow | KNMI recorded snow |
| Strong gusts | 75 km/h or more |
| Heat | 30 degrees or more |
| Severe frost | -5 degrees or less |
| Heavy rain | 5 mm or more |
| Rain | 0.5 mm or more |
| Dry | everything else |
| Unknown | no measurement |

## Choices

- **Time**: KNMI measures in UTC and trains run on Dutch time. Weather is matched on `hour_utc`, so it stays right when the clock changes. `planned_at` and `hour_at` are in Dutch time.
- **Two dates**: a train that leaves after midnight can belong to the day before. `fct_stops` keeps that timetable day, `fct_station_hours` uses the calendar day.
- **Cause**: NS sometimes replaces a cause with a general one such as "repair works". `cause` keeps the specific one.
- **New stations**: the station list is from September 2023. Later stations get their name from the train data, without a location or weather.
- **Replacement buses and metros**: left out. The source lists about 227,000 of them in 2025, nearly always with a delay of 0.
- **Foreign stations**: they stay in, without weather.
- **Platforms**: not used.
- **Disruptions across years**: a disruption belongs to the year it started in. One that started in December 2024 is missing when only 2025 is loaded.

## Checks

30 checks run with every build: unique keys, known stations and dates, one row per disruption and period, and weather within a possible range. Three of them only warn, because the source does not promise them: trains with fewer than two stops, disruptions with a negative duration, and disruptions at a station nobody knows. With 2025 only the last one warns: 18 rows with four unknown foreign station codes.

After the first load, compare with the source. Rijden de Treinen counts [565 disruptions in September 2025](https://www.rijdendetreinen.nl/en/statistics/2025/09):

```
uv run dbt show --inline "select count(*) as disruptions from {{ ref('fct_disruptions') }} where date_day between '2025-09-01' and '2025-09-30'"
```
