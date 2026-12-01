# 日本／台灣天氣地區爬蟲

Python 3.11+。輸出使用題目指定的 `level`、`children`、`data` 結構，所有 ID（含 forecast_id）均為字串。

## 安裝與執行（Windows PowerShell）

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -e .
python -m playwright install chromium
python main.py
```

若 PowerShell 不允許啟用環境，可直接使用 `.\.venv\Scripts\python.exe` 代替 `python`，不必修改系統政策。

macOS / Linux：

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -e .
python -m playwright install chromium
python main.py
```

Linux 若缺瀏覽器系統套件，使用 `python -m playwright install --with-deps chromium`。

預設輸出 `output/areas.json`，UTF-8、保留日文／中文、縮排 4 格。

```bash
python main.py --country japan --output output/japan.json
python main.py --country taiwan --output output/taiwan.json
python main.py --refresh
python main.py --taiwan-regions area_crawler/config/taiwan_regions.json
weather-areas --output output/areas.json
```

## 檔案分工

- `main.py`：直接執行入口。
- `area_crawler/cli.py`：參數、組合資料、成功後才原子覆寫 JSON。
- `area_crawler/common.py`：HTTP 重試、請求間隔、HTML 快取、資料檢查。
- `area_crawler/japan.py`：tenki.jp 地區地圖、預報分區與警報市區町村。
- `area_crawler/taiwan.py`：中央氣象署首頁種子、縣市與鄉鎮選單；必要時使用 Chromium 執行 JavaScript。
- `area_crawler/config/taiwan_regions.json`：台灣區域與縣市歸屬設定。

## 規則

1. 日本首頁只讀 `#forecast-map a.forecast-map-entry`，由 URL 判斷層級；名稱讀目的頁的標題並去除「の天気」之後文字。
2. 各 prefecture 從 `#forecast-others-point-entries` 的每個 h4 與其對應 ul 取得分區與城市。`宗谷地方(稚内)` 拆成 `name` 與 `comment`；沒有括號就不輸出 comment。
3. weather_3 的 ID 依爬取順序，在整份日本資料內針對同一 forecast_id 從 1 計數。例如 `1100_1`、`4410_1`、`4410_2`。網站若調整分區順序，後綴可能變動；它是本次輸出的識別碼，不是官方永久 ID。
4. warn_5 直接讀每個 prefecture 警報頁的表格連結，去重並保留第一次出現的順序。不由 municipality 補 00 推算，也不額外加入 municipality 與 warn_5 的對照欄位。
5. 台灣首頁只取第一個可用縣市作種子，再從該縣市頁的 `#CID` 讀完整縣市清單。每個縣市另外讀取 `#TID`，避免不同 CID 卻讀到相同鄉鎮。
6. JSON 設定只決定分區歸屬與區域排列。各區內縣市、county 名稱表均依網站 `#CID` 的順序；鄉鎮依 `#TID` 順序。設定列出的縣市與網站不一致會報錯。
7. CWA 原始 HTML 可能只有空的 option，程式會啟動 Playwright，等待 CID 與網址相符且 TID 出現有效選項。瀏覽器載入的內容不使用 HTTP 快取。
8. HTTP 預設間隔 1 秒，最多重試 3 次；HTTP HTML 保存在 `.cache/`，可續用失敗前已下載頁面。重新抓最新版本加 `--refresh`。網站結構缺失會中止，不會把不完整結果當成成功輸出。

此專案只整理地區索引，不抓即時天氣、警報內容，也不新增 warn_3／warn_4。

## 此次驗證

- 7 項離線解析／順序測試通過。
- 日本全國實際爬取成功：region 10、prefecture 50、weather_3 143、municipality 1912、warn_5 1805。完整實測輸出附於 `output/japan.json`。
- 已取得中央氣象署原始 HTML，確認選單由 JavaScript 產生，並檢查 County.v3.js 確認 CID 會控制 TID 內容。此執行環境下載 Chromium 失敗，故尚未完成台灣瀏覽器端全國爬取驗證。請完成上述 Chromium 安裝後執行 `python main.py --country taiwan`；專案未附未經驗證的台灣結果。
