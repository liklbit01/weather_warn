import json
import re
import time
from pathlib import Path

from .common import dataset, put, require, soup

BASE = "https://www.cwa.gov.tw"


def county_url(id_):
    return f"{BASE}/V8/C/W/County/County.html?CID={id_}"


def options(html, selector):
    found = {}

    for option in soup(html).select(selector + " option[value]"):
        id_ = option["value"].strip()

        if id_.isdigit() and int(id_) > 0:
            found.setdefault(id_, option.get_text(strip=True))

    return found


def seed_county(html):
    for a in soup(html).select(".weather_data a.icon_zone[name]"):
        if re.fullmatch(r"C\d+", a["name"]):
            title = a.get("title", "")
            name = re.split(r"[:：]", title, maxsplit=1)[0].strip()

            if name:
                return a["name"][1:], name

    raise ValueError("CWA homepage has no county seed")


class CwaPages:
    """Try static HTML first; render only pages whose selects are not ready."""
    def __init__(self, client):
        self.client = client
        self.playwright = self.browser = self.page = None
        self.last = 0.0

    def get(self, url, expected_county=None, home=False):
        html = self.client.get(url)

        def ready(text):
            if home:
                try:
                    seed_county(text)
                    return True
                except ValueError:
                    return False
            doc = soup(text)
            selected = doc.select_one('#CID option[selected]')
            return bool(options(text, "#CID") and options(text, "#TID") and selected and selected.get("value") == expected_county)

        if ready(html):
            return html

        if self.page is None:
            from playwright.sync_api import sync_playwright
            self.playwright = sync_playwright().start()
            self.browser = self.playwright.chromium.launch(headless=True)
            self.page = self.browser.new_page(locale="zh-TW")

        time.sleep(max(0, self.client.delay - (time.monotonic() - self.last)))

        try:
            self.page.goto(url, wait_until="domcontentloaded", timeout=60000)

            if home:
                self.page.wait_for_selector('.weather_data a.icon_zone[name^="C"]', timeout=30000)
            else:
                self.page.wait_for_function(r"""cid => {
                    const c = document.querySelector('#CID');
                    const t = document.querySelector('#TID');
                    return c && c.value === cid && t &&
                      [...t.options].some(o => /^\d+$/.test(o.value) && Number(o.value) > 0);
                }""", arg=expected_county, timeout=30000)
            return self.page.content()

        finally:
            self.last = time.monotonic()

    def close(self):
        if self.browser:
            self.browser.close()

        if self.playwright:
            self.playwright.stop()


def crawl(client, config_path=None):
    config_path = Path(config_path) if config_path else Path(__file__).parent / "config" / "taiwan_regions.json"
    mapping = json.loads(config_path.read_text(encoding="utf-8"))
    require(isinstance(mapping, dict) and mapping, "Region config must be a nonempty object")
    membership = {}

    for region, names in mapping.items():
        require(isinstance(names, list) and names, f"Invalid region config: {region}")

        for name in names:
            require(name not in membership, f"County configured twice: {name}")
            membership[name] = region

    result = dataset({"weather": ["region", "county", "town"], "warn": ["region", "county", "town"]}, {"region": False, "county": True, "town": True})
    nodes = {}

    for region in mapping:
        put(result, "region", region, name=region)
        node = {"id": region, "county": []}
        nodes[region] = node
        result["children"]["region"].append(node)

    pages = CwaPages(client)

    try:
        id_, _ = seed_county(pages.get(BASE + "/V8/C/", home=True))
        first = pages.get(county_url(id_), expected_county=id_)
        counties = require(options(first, "#CID"), "Missing county options")
        require(set(counties.values()) == set(membership), f"County/config mismatch: website-only={set(counties.values()) - set(membership)}, config-only={set(membership) - set(counties.values())}")

        # Iterate website options, not the order in the configuration lists.
        for county, name in counties.items():
            html = first if county == id_ else pages.get(county_url(county), expected_county=county)
            towns = require(options(html, "#TID"), f"Missing towns for {county} {name}")
            put(result, "county", county, name=name)
            nodes[membership[name]]["county"].append({"id": county, "town": [{"id": town} for town in towns]})

            for town, town_name in towns.items():
                put(result, "town", town, name=town_name)

    finally:
        pages.close()

    return result
