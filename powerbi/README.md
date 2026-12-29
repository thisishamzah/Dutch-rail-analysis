# Dashboard

The report reads the Parquet files in `data/marts`. It is saved as a Power BI project, so the model and pages are text files that work with Git.

## Open it

1. Run `dbt build` first, see the [main README](../README.md).
2. Open `rail.pbix` in Power BI Desktop.
3. Go to Transform data > Edit parameters and set `DataFolder` to the full path of your `data\marts` folder, without a slash at the end.
4. Click Refresh.

## Pages

| Page | Question |
| --- | --- |
| Overview | How late are the trains, and when? |
| Disruptions | What do disruptions do to the trains around them? |
| Weather | What do rain, wind, snow, heat and frost do? |
| Stations | Where are the delays? |

A train counts once at every station where it stops. Only the chart by company counts whole trains, at their last stop.

`fct_stops` is not in the report. It has a row for every stop of every train, and `fct_station_hours` holds the same counts per hour.

## Check the numbers

With 2025 loaded and no filters, the cards should show:

| Page | Card | Value |
| --- | --- | --- |
| Overview | Train stops | 21,473,001 |
| Overview | Share late | 4.5% |
| Overview | Share cancelled | 5.7% |
| Overview | Average delay | 0.9 |
| Overview | Disruptions | 6,676 |
| Disruptions | Disruptions | 6,676 |
| Disruptions | Median duration | 51 |
| Disruptions | Late, disruption | 10.0% |
| Disruptions | Late, no disruption | 4.2% |
| Disruptions | Late stops with a disruption | 12% |

Set the filters to September 2025 and the Disruptions card should show 565. DB shows 0% late in the chart by company, because the source has no delays for its regional trains.

Without filters, these should match the SQL in `analyses`:

| Chart | Analysis |
| --- | --- |
| Share late and cancelled by weather | `weather` |
| Before, during and after a disruption | `disruption_impact` |
| Stations | `stations` |
