# Dutch rail delays

What makes trains late in the Netherlands? This project puts every train stop next to the disruptions NS announced and the weather at that moment.

dbt on DuckDB for the tables, Power BI for the dashboard. Everything runs on a laptop.

## Findings for 2025

At 4.5% of the stops that were made, the train was five minutes late or more. 5.7% of all planned stops were cancelled. That includes stops abroad. At Dutch stations it was 4.3% and 5.6%.

**During a disruption trains are cancelled more often than late.** "Normal" is the same station, month, hour and part of the week without a disruption.

| | Late | Normal | Cancelled | Normal |
| --- | --- | --- | --- | --- |
| Two hours before | 6.5% | 4.9% | 7.4% | 5.2% |
| During | 11.0% | 5.1% | 26.6% | 5.8% |
| Two hours after | 7.6% | 5.2% | 9.3% | 5.3% |

- Accidents cancel the most among the everyday causes: 41% of the stops while they last. Staff problems reach 45%, but that group includes the NS strikes.
- Trains are already later than normal before NS announces the disruption.
- Only 12% of the late stops were at a station with an announced disruption in that hour. The real part is probably higher, because the source does not list every affected station.

**More trains are late in rain, hardly more in snow.** "Dry" is dry weather at the same station, in the same month, hour and part of the week.

| | Days | Late | Dry | How sure |
| --- | --- | --- | --- | --- |
| Rain | 186 | 6.0% | 4.3% | Clear difference |
| Heavy rain | 46 | 4.6% | 3.3% | Small, but likely |
| Strong gusts | 21 | 7.1% | 4.5% | Likely, the size depends on a few days |
| Heat | 13 | 8.3% | 3.5% | Mostly one day, 1 July. Without it and the strike days: 4.6% against 3.6% |
| Severe frost | 18 | 6.1% | 3.5% | Too few days to tell |
| Snow | 30 | 5.1% | 4.3% | No clear difference |

For cancelled trains only heat stands out: 15.2% against 7.2%. That is mostly 1 July and the strike of 13 June.

**The evening is worse than the morning.** On weekdays 5.1% is late at 8:00 and 6.2% at 19:00. Weekend days are calmer. The share is highest between 2:00 and 4:00, when few trains run.

**Stations in the south and east have the most delays.** Eygelshoven Markt (13.8%) and Landgraaf (11.9%) lead. Of the largest stations, Eindhoven (8.6%) and Rotterdam (8.2%) are later than Amsterdam (6.4%) and Utrecht (4.7%).

**Intercities are late twice as often as Sprinters.** At the last stop, 4.6% of the NS Sprinters is late, 9.2% of the Intercities and 15.1% of the Intercity direct. International trains go from 15% to 39%.

### What the data cannot show

- **Causes.** The comparisons take out station, month, hour and weekend. They do not take out everything else, such as how busy the trains were or work on the track.
- **The full effect of a disruption.** A cancelled train has no delay, so the share of late trains only covers the trains that still ran.
- **All affected stations.** The source mostly lists the stations between the ends of a line. Of the 1,465 disruptions on a line with Utrecht Centraal, 390 list Utrecht itself.
- **Delays of German regional trains.** DB Stoptrein trains nearly always have a delay of 0 in the source. That makes Glanerbrug and Enschede De Eschmarke look perfect, and Enschede better than it is.
- **A normal June.** The days of the NS strikes, 6, 10, 13 and 17 June, have 9% of all cancelled stops of the year. Without those days 5.2% was cancelled.
- **Rare weather.** One year has few days with heat, frost, snow or storm. More years would help.
- **Passengers.** The numbers count trains. A full train in rush hour weighs as much as an empty one at night, and a missed connection is not counted.
- **Weather on the track.** It comes from the nearest of 11 KNMI stations, typically about 20 km away and at most 56 km.

About 0.3% of the stops are in the source twice, under two train IDs. They are left in, the shares stay the same.

## Run it

You need [uv](https://docs.astral.sh/uv/getting-started/installation/) and about 2 GB of disk space per year of data.

```
uv sync
uv run dbt deps
uv run python scripts/download.py
uv run dbt build
```

The download gets 2025. For more years, add them: `scripts/download.py 2024 2025`. The trains go back to 2019.

The build writes one Parquet file per table to `data/marts`.

For the docs with lineage, run `uv run dbt docs generate` and then `uv run dbt docs serve`.

## Questions

The SQL in `analyses` runs on the built tables:

```
uv run dbt show --select disruption_impact --limit 30
```

| File | Question |
| --- | --- |
| `disruption_impact` | What happens to trains before, during and after a disruption, compared with normal? |
| `weather` | How many trains are late or cancelled in rain, wind, snow, heat and frost, compared with dry hours? |
| `hour_of_day` | When are trains late, on weekdays and in the weekend? |
| `stations` | Which stations have the most delays? |
| `companies` | How do the companies and train types compare? |

## Where things are

| Folder | What |
| --- | --- |
| `scripts` | The download |
| `models/staging` | One model per source: names, types, units |
| `models/marts` | The tables to work with |
| `analyses` | SQL for the questions above |
| `powerbi` | The [dashboard] |
| `docs` | [Data model](docs/data_model.md) with diagram, definitions and choices |

The data itself is not in this repository.

## Data and credits

| Source | Data | Licence |
| --- | --- | --- |
| [Rijden de Treinen](https://www.rijdendetreinen.nl/en/open-data/train-archive) | Train services | CC BY 4.0 |
| [Rijden de Treinen](https://www.rijdendetreinen.nl/en/open-data/disruptions) | Disruptions | CC BY 4.0 |
| [Rijden de Treinen](https://www.rijdendetreinen.nl/en/open-data/stations) | Stations | CC0 |
| [KNMI](https://www.knmi.nl/nederland-nu/klimatologie/uurgegevens) | Hourly weather | CC0, source: KNMI |

Rijden de Treinen and KNMI are not involved in this project.
