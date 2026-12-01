import hashlib
import logging
import time
from pathlib import Path

import requests
from bs4 import BeautifulSoup
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

log = logging.getLogger(__name__)


def soup(html):
    return BeautifulSoup(html, "html.parser")


def require(value, message):
    if not value:
        raise ValueError(message)
    return value


def dataset(levels, selectable):
    return {
        "level": levels,
        "children": {"region": []},
        "data": {key: {"selectable": flag, "data": {}} for key, flag in selectable.items()},
    }


def put(result, level, id_, **values):
    entries = result["data"][level]["data"]
    if id_ in entries and entries[id_] != values:
        raise ValueError(f"Conflicting {level} ID {id_}: {entries[id_]} / {values}")
    entries[id_] = values


class HttpClient:
    def __init__(self, cache_dir, delay=1.0, refresh=False):
        self.cache = Path(cache_dir)
        self.cache.mkdir(parents=True, exist_ok=True)
        self.delay, self.refresh = delay, refresh
        self.last = 0.0
        self.session = requests.Session()
        self.session.headers.update({"User-Agent": "Mozilla/5.0 (compatible; WeatherAreaCrawler/1.0)", "Accept-Language": "ja,zh-TW;q=0.9"})
        retry = Retry(total=3, backoff_factor=1, status_forcelist=[429, 500, 502, 503, 504], allowed_methods=["GET"])
        self.session.mount("https://", HTTPAdapter(max_retries=retry))

    def get(self, url):
        path = self.cache / (hashlib.sha256(url.encode()).hexdigest() + ".html")
        if path.exists() and not self.refresh:
            return path.read_text(encoding="utf-8")
        time.sleep(max(0, self.delay - (time.monotonic() - self.last)))
        log.info("GET %s", url)
        try:
            response = self.session.get(url, timeout=(15, 45))
            response.raise_for_status()
            response.encoding = "utf-8"
            html = response.text
            require("<html" in html.lower(), f"Not HTML: {url}")
            path.write_text(html, encoding="utf-8")
            return html
        finally:
            self.last = time.monotonic()

    def close(self):
        self.session.close()
