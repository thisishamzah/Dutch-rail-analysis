"""Downloads the source files to data/raw.

Run: uv run python scripts/download.py          (2025)
     uv run python scripts/download.py 2024 2025
"""

import csv
import io
import re
import shutil
import sys
import zipfile
from pathlib import Path
from urllib.request import Request, urlopen

RAIL = "https://opendata.rijdendetreinen.nl/public"
KNMI = "https://cdn.knmi.nl/knmi/map/page/klimatologie/gegevens/uurgegevens"
RAW = Path("data/raw")

# KNMI stations spread over the country: number, name, latitude, longitude
WEATHER_STATIONS = [
    (235, "De Kooy", 52.93, 4.78),
    (240, "Schiphol", 52.32, 4.79),
    (260, "De Bilt", 52.10, 5.18),
    (270, "Leeuwarden", 53.22, 5.75),
    (275, "Deelen", 52.06, 5.87),
    (280, "Eelde", 53.12, 6.58),
    (290, "Twenthe", 52.27, 6.89),
    (310, "Vlissingen", 51.44, 3.60),
    (344, "Rotterdam", 51.96, 4.45),
    (370, "Eindhoven", 51.45, 5.38),
    (380, "Maastricht", 50.91, 5.76),
]


def open_url(url):
    return urlopen(Request(url, headers={"User-Agent": "dutch-rail"}))


def download(url):
    target = RAW / url.rsplit("/", 1)[1]
    if target.exists():
        print(f"{target.name} is already there")
        return
    print(f"Downloading {target.name}")
    partial = target.with_name(target.name + ".part")
    with open_url(url) as response, partial.open("wb") as file:
        shutil.copyfileobj(response, file)
    partial.rename(target)


def download_weather(station, period):
    """The KNMI files start with a page of explanation. Keep the header and the data."""
    print(f"Downloading weather for station {station}, {period}")
    with open_url(f"{KNMI}/uurgeg_{station}_{period}.zip") as response:
        archive = zipfile.ZipFile(io.BytesIO(response.read()))
    lines = archive.read(archive.namelist()[0]).decode("latin-1").splitlines()

    header = next(line for line in lines if re.match(r"#?\s*STN,\s*YYYYMMDD", line))
    data = [line for line in lines if re.match(r"\s*\d+,\s*\d{8},", line)]

    with (RAW / f"weather-{station}-{period}.csv").open("w", newline="") as file:
        writer = csv.writer(file)
        for line in [header.lstrip("# "), *data]:
            writer.writerow(value.strip() for value in line.split(","))


years = sorted({int(year) for year in sys.argv[1:]} or {2025})
RAW.mkdir(parents=True, exist_ok=True)

download(f"{RAIL}/stations/stations-2023-09.csv")
for year in years:
    download(f"{RAIL}/disruptions/disruptions-{year}.csv")
    download(f"{RAIL}/services/services-{year}.csv.gz")

for period in sorted({"2011-2020" if year <= 2020 else "2021-2030" for year in years}):
    for station, *_ in WEATHER_STATIONS:
        download_weather(station, period)

with (RAW / "weather_stations.csv").open("w", newline="") as file:
    writer = csv.writer(file)
    writer.writerow(["weather_station_id", "name", "latitude", "longitude"])
    writer.writerows(WEATHER_STATIONS)

print("Done")
