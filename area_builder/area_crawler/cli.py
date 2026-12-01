import argparse
import json
import logging
from pathlib import Path

from . import japan, taiwan
from .common import HttpClient


def main():
    project_root = Path(__file__).resolve().parents[2]
    default_output = project_root / "mobile_app" / "assets" / "data" / "areas.json"
    parser = argparse.ArgumentParser(description="爬取日本與台灣天氣地區，輸出 UTF-8 JSON")
    parser.add_argument("--country", choices=["all", "japan", "taiwan"], default="all")
    parser.add_argument("--output", type=Path, default=default_output)
    parser.add_argument("--cache-dir", type=Path, default=Path(".cache"))
    parser.add_argument("--refresh", action="store_true", help="重新下載 HTTP HTML 快取")
    parser.add_argument("--delay", type=float, default=1.0, help="請求最小間隔秒數")
    parser.add_argument("--taiwan-regions", type=Path, help="自訂台灣分區 JSON")
    args = parser.parse_args()

    if args.delay < 0:
        parser.error("--delay 不可小於 0")

    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
    client = HttpClient(args.cache_dir, args.delay, args.refresh)

    try:
        result = {}

        if args.country in ("all", "japan"):
            result["japan"] = japan.crawl(client)

        if args.country in ("all", "taiwan"):
            result["taiwan"] = taiwan.crawl(client, args.taiwan_regions)

        args.output.parent.mkdir(parents=True, exist_ok=True)
        temp = args.output.with_suffix(args.output.suffix + ".tmp")
        temp.write_text(json.dumps(result, ensure_ascii=False, indent=4) + "\n", encoding="utf-8")
        temp.replace(args.output)
        logging.info("完成：%s", args.output.resolve())

        for country, data in result.items():
            logging.info("%s: %s", country, {level: len(value["data"]) for level, value in data["data"].items()})

    except Exception:
        logging.exception("爬取失敗，未覆蓋輸出檔案")
        raise SystemExit(1)

    finally:
        client.close()
