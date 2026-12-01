import re
from collections import defaultdict
from urllib.parse import urljoin, urlparse

from .common import dataset, put, require, soup

BASE = "https://tenki.jp"


def links(html, depth):
    """Read map links in DOM order; obtain names from each destination page."""
    root = require(soup(html).select_one("#forecast-map"), "Missing #forecast-map")
    found = {}

    for a in root.select("a.forecast-map-entry[href]"):
        path = urlparse(a["href"]).path

        if match := re.fullmatch(r"/forecast/" + r"(\d+)/" * depth, path):
            found.setdefault(match.groups(), urljoin(BASE, path))

    return require(list(found.items()), f"No forecast links at depth {depth}")


def area_names(html):
    tables = require(
        soup(html).select("table.warn-list-entries"),
        "Missing warn-list-entries",
    )

    regions = {}
    prefectures = {}

    for table in tables:
        for row in table.select("tr"):
            heading = row.find("th", recursive=False)

            if heading is None:
                continue

            region_name = heading.get_text(strip=True)

            for a in row.select("td a[href]"):
                path = urlparse(a["href"]).path

                match = re.fullmatch(
                    r"/bousai/warn/(\d+)/(\d+)/",
                    path,
                )

                if not match:
                    continue

                region, prefecture = match.groups()
                regions[region] = region_name
                prefectures[prefecture] = a.get_text(strip=True)

    require(regions, "No region names found")
    require(prefectures, "No prefecture names found")
    return regions, prefectures


def weather_groups(html, region, prefecture):
    section = require(soup(html).select_one("#forecast-others-point-entries"), "Missing forecast-others-point-entries")
    groups = []
    for heading in section.select("h4.forecast-point-city-name"):
        # Only the list belonging to this heading, never a later area's list.
        ul = None
        for sibling in heading.next_siblings:
            if getattr(sibling, "name", None) == "h4":
                break
            if getattr(sibling, "name", None) == "ul":
                ul = sibling
                break
        require(ul is not None, f"Missing city list for {heading.get_text()}")
        raw = heading.get_text(" ", strip=True)
        match = re.fullmatch(r"\s*(.*?)\s*[（(](.*)[）)]\s*", raw)
        metadata = {"name": match[1].strip(), "comment": match[2].strip()} if match else {"name": raw}
        cities, forecast_ids = {}, set()
        for a in ul.select("a[href]"):
            m = re.fullmatch(r"/forecast/(\d+)/(\d+)/(\d+)/(\d+)/", urlparse(a["href"]).path)
            if m and m.groups()[:2] == (region, prefecture):
                forecast_ids.add(m[3])
                cities.setdefault(m[4], a.get_text(strip=True))
        require(cities, f"No municipalities for {raw}")
        require(len(forecast_ids) == 1, f"Mixed forecast IDs for {raw}: {forecast_ids}")
        metadata["forecast_id"] = next(iter(forecast_ids))
        groups.append((metadata, cities))
    return require(groups, "No weather groups found")


def warning_areas(html, region, prefecture):
    tables = require(soup(html).select("table.warn-list-table"), "Missing warn-list-table")
    result = {}
    for table in tables:
        for a in table.select("a[href]"):
            m = re.fullmatch(r"/bousai/warn/(\d+)/(\d+)/(\d+)/", urlparse(a["href"]).path)
            if m and m.groups()[:2] == (region, prefecture):
                result.setdefault(m[3], a.get_text(strip=True))
    return require(result, "No warning area links; refusing to export empty warn_5")


def crawl(client):
    result = dataset({"weather": ["region", "prefecture", "weather_3", "municipality"], "warn": ["region", "prefecture", "warn_5"]}, {"region": True, "prefecture": True, "weather_3": False, "municipality": True, "warn_5": False})
    counters = defaultdict(int)

    region_names, prefecture_names = area_names(
        client.get(f"{BASE}/bousai/warn/")
    )

    for (region,), url in links(client.get(BASE + "/"), 1):
        html = client.get(url)

        name = require(
            region_names.get(region),
            f"Missing region name for {region}",
        )

        put(result, "region", region, name=name)
        region_node = {"id": region, "prefecture": []}
        result["children"]["region"].append(region_node)

        for (r, prefecture), pref_url in links(html, 2):
            require(r == region, f"Unexpected region in {pref_url}")
            pref_html = client.get(pref_url)

            name = require(
                prefecture_names.get(prefecture),
                f"Missing prefecture name for {prefecture}",
            )

            put(result, "prefecture", prefecture, name=name)
            node = {"id": prefecture, "weather_3": [], "warn_5": []}
            region_node["prefecture"].append(node)

            for metadata, cities in weather_groups(pref_html, region, prefecture):
                fid = metadata["forecast_id"]
                counters[fid] += 1
                id_ = f"{fid}_{counters[fid]}"
                put(result, "weather_3", id_, **metadata)
                node["weather_3"].append({"id": id_, "municipality": [{"id": city} for city in cities]})
                for city, name in cities.items():
                    put(result, "municipality", city, name=name)
            warnings = warning_areas(client.get(f"{BASE}/bousai/warn/{region}/{prefecture}/"), region, prefecture)
            for id_, name in warnings.items():
                put(result, "warn_5", id_, name=name)
                node["warn_5"].append({"id": id_})
    return result
