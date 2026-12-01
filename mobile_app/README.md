# 天氣預報與警報

以 Flutter 製作的台灣、日本天氣 APP，支援地點管理、天氣預報、繁體中文／英文／日文介面，以及主題與溫度單位設定。

## 設定與執行 Flutter App

最低版本為 Dart 3.6、Flutter 3.27。Android 與 iOS 共用 `lib/`、`pubspec.yaml` 和資源檔，各自的平台設定放在 `android/` 與 `ios/`。本節指令皆在 `mobile_app` 目錄執行。

### 1. 準備平台專案

確認目前目錄包含 `lib/main.dart` 和 `pubspec.yaml`。如果要執行的平台目錄已存在，可以直接進行下一步。缺少平台目錄時，依需求執行下列指令。

| 需要補建的平台 | 指令 |
|---|---|
| Android | `flutter create --platforms=android .` |
| iOS | `flutter create --platforms=ios .` |
| Android 和 iOS | `flutter create --platforms=android,ios .` |

`.` 代表目前的 `mobile_app` 目錄。執行 `flutter create` 時省略 `--overwrite`，以保留現有的 `lib/main.dart`、`pubspec.yaml` 等檔案。

如果缺少 `pubspec.yaml`，優先從原專案取回。若需要重新產生，請在上表的指令中加上 `--project-name`，指定 Dart 程式 `package:` 匯入所用的套件名稱，再補回下一步的設定。

如果要把這份程式碼合併到另一個既有 Flutter 專案，請保留原專案的名稱、版本號與必要的平台設定。合併 `pubspec.yaml` 時，把套件與資源設定加入既有的 YAML 區塊。

### 2. 檢查共用設定

1. 確認有 `assets/data/areas.json`、根目錄的 `l10n.yaml`，以及 `lib/l10n/` 下的 ARB 檔案。
2. 確認 `pubspec.yaml` 的 Dart SDK 限制符合最低版本，並宣告 `shared_preferences`、`intl`、`url_launcher`、`http`、`html`、`flutter_svg`，以及 Flutter SDK 提供的 `flutter_localizations`。
3. 確認 `pubspec.yaml` 的 `flutter:` 區塊包含 `generate: true`，並在 `assets:` 清單宣告 `assets/data/areas.json`。

執行以下指令安裝套件、產生語系檔並驗證程式。

```sh
flutter pub get
flutter gen-l10n
flutter analyze
```

`flutter gen-l10n` 會依 ARB 產生 `lib/l10n/app_localizations.dart` 與各語言類別。修改 ARB 後，請重新執行該指令。

### 3. 準備執行裝置

**Android** 可在 Windows 或 macOS 上開發。設定 Android SDK 後，啟動 Android 模擬器，或連接已開啟 USB 偵錯的 Android 手機。

確認 `android/app/src/main/AndroidManifest.xml` 的 `<manifest>` 內有以下網路權限，並將它放在 `<application>` 外。正式版也會使用這份主 manifest 的設定。

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

**iOS** 需要在 macOS 上安裝並設定 Xcode。可以使用 iOS 模擬器，或連接 iPhone 並在 Xcode 完成簽署設定後執行。

兩個平台都可以用以下指令列出裝置，再將 `<device-id>` 換成要執行的裝置 ID。

```sh
flutter devices
flutter run -d <device-id>
```

## 重新產生地點資料

Flutter App 使用 `mobile_app/assets/data/areas.json`。已有這個檔案時，可以直接執行 App。需要重新爬取地點資料時，才需設定 `area_builder` 的 Python 環境。

在 Windows PowerShell 中，從 `area_builder` 目錄安裝 Python 專案依賴後，執行：

```powershell
.\.venv\Scripts\python.exe -m playwright install chromium
```

此指令會下載專案所用 Playwright 版本對應的 Chromium。下載完成後，再執行原本的地點爬蟲指令。

## 功能

底部導覽包含主畫面、地點選擇、參考資料與設定四個頁面。

### 主畫面

- 依添加的地點與排序顯示天氣卡片。
- 沒有地點時顯示「添加地點」按鈕，直接開啟共用的地點選擇畫面；添加成功後留在主畫面並顯示天氣。
- 天氣圖示、溫度範圍（例如 `9~11°C`）與降雨機率（例如「降雨機率20%」）顯示於同一排。
- 天氣描述不顯示文字，保留為圖示的無障礙朗讀標籤。
- 點擊整排天氣（圖示、溫度或降雨機率）會以外部應用程式開啟所選地點的預報頁，右側以另開連結圖示提示。警報與停班停課不屬於此點擊範圍。
- 支援下拉更新、工具列更新及單張卡片載入失敗重試。
- 天氣描述保留來源原文；圖示下載失敗時依描述顯示內建圖示。
- 台灣卡片列出該地點的氣象署警特報，可點擊開啟來源頁。台灣停班停課仍為 TODO。

### 地點選擇

- 支援新增、分層瀏覽、完整路徑搜尋及防止重複添加。
- 添加成功立即保存並將「＋」變為「✓」，底部顯示三秒「已加入 ○○」提示（連續添加時更新為最新地點，不排隊累積），保留搜尋文字與瀏覽層級，方便連續添加。按右上角「完成」直接回原頁；返回鍵先清除搜尋、再逐層返回，最外層才離開。保存期間停用添加與離開操作；失敗時留在選擇頁並提示重試。
- 可添加類型為 `region`、`prefecture`、`municipality`、`county`、`town`，且資料必須標記 `selectable=true`。
- `weather_3` 僅供階層瀏覽，不可添加；使用 weather 階層，避免重複 warn 地點。
- 搜尋支援原地名、多關鍵字與「臺／台」正規化，不包含地名翻譯或羅馬拼音轉換。
- 支援移除與復原；兩個以上地點可開啟排序，拖曳右側把手調整順序。
- 地點與順序保存至本機；儲存失敗會回復原清單並顯示提示。

### 參考資料

提供日本気象協会 tenki.jp、交通部中央氣象署與行政院人事行政總處的相關連結。

### 設定

| 項目 | 選項 | 預設值 |
|---|---|---|
| 語言 | 跟隨手機設定／繁體中文／English／日本語 | 跟隨手機設定 |
| 顏色 | 淺色／深色／跟隨手機設定 | 跟隨手機設定 |
| 溫度 | 攝氏／華氏 | 攝氏 |

設定保存至本機，重新啟動仍保留；儲存失敗時維持原值並提示。主題與溫度設定由共用的 `SettingsController` 管理。窄畫面或較大字體時，設定控制項會移至標題下方。

## 天氣資料來源與解析規則

### 日本：tenki.jp

| 地點類型 | 來源 | 解析方式 |
|---|---|---|
| `region` | `https://tenki.jp/` | 依地圖連結的精確 href 取圖示、最高最低溫與降雨機率 |
| `prefecture` | `https://tenki.jp/forecast/{region}/` | 依地圖連結的精確 href 取資料 |
| `municipality` | `https://tenki.jp/forecast/{region}/{prefecture}/{weather_3}/{municipality}/` | 取今日預報，降雨機率取第一個非缺值欄位 |

`region` 與 `prefecture` 使用來源地圖的代表城市預報，主畫面不顯示代表城市名稱。`weather_3` 的內部後綴（例如 `_1`）會在組合網址時移除。

日本來源只保留攝氏；選擇華氏時使用 `°F = °C × 9 / 5 + 32` 換算，顯示時四捨五入為整數。

### 台灣：中央氣象署

#### 縣市 county

來源：`https://www.cwa.gov.tw/Data/js/TableData_36hr_County_C.js`。

依 county ID 取得 `TableData_36hr` 的第一筆預報，包含天氣圖示、描述、攝氏／華氏最高最低溫與降雨機率；主畫面不顯示預報起訖時間。

#### 鄉鎮 town

直接請求官網動態載入的 HTML 資料片段，不執行 JavaScript，也不再套用所屬縣市的預報。

| 資訊 | 來源與取值方式 |
|---|---|
| 圖示、描述、攝氏／華氏最高最低溫 | `https://www.cwa.gov.tw/V8/C/W/Town/MOD/Week/{TID}_Week_PC.html` 第一欄 |
| 降雨機率 | `https://www.cwa.gov.tw/V8/C/W/Town/MOD/3hr/{TID}_3hr_PC.html` 第一格 |

`Town.html?TID={TID}` 的表格由 JavaScript 填入，因此直接抓主頁 HTML 無法取得完整預報。

溫度是白天／夜晚的範圍；降雨機率為較短時段，並非整個白天／夜晚的平均。主畫面不顯示預報時段，降雨機率僅顯示百分比。降雨機率第一格若為缺值即顯示 `—`，不跳到下一格；`0%` 則正常顯示。

台灣 county 與 town 均保留來源提供的攝氏、華氏數值，依設定直接切換；若缺少華氏，才由攝氏換算。

#### 台灣警特報

從氣象署 `/Data/js/warn/` 直接讀取資料。使用 `Warning_Content.js` 的 `WarnAll` 確認發布中的類型，再用 `Warning_Taiwan.js` 比對縣市，或用 `Warning_{CID}.js` 比對完整鄉鎮代碼。APP 只解析資料，不執行下載的 JS。

支援地區資料中的陸上颱風、陸上強風、豪（大）雨、濃霧、低溫、高溫及大雷雨即時訊息。縣市每種類型顯示縣市內最高等級，並用縣市的鄉鎮資料列出該類型影響的鄉鎮。鄉鎮卡片顯示該鄉鎮的警特報。依氣象署 `Info_Warning.js` 的顏色對照顯示燈號。陸上強風、豪（大）雨、低溫及高溫附官網圖例的門檻；陸上颱風與濃霧使用官網的單一標示色；大雷雨即時訊息的後綴是事件編號。載入失敗可重試。

### 請求與快取

- 相同來源頁共用進行中的請求。
- 來源頁快取 10 分鐘，失敗的請求不快取。
- 已顯示的卡片透過手動更新重新抓取，不會每 10 分鐘自動刷新。
- Flutter Web 可能受來源網站 CORS 限制，目前未加入代理伺服器。

## 多語系與語言優先順序

1. 有使用者選擇時，固定使用該語言。
2. 未選擇或選擇跟隨手機設定時，依手機主要語言判定。
3. 手機中文（任何地區或簡繁變體）使用繁體中文；英文使用英文；日文使用日文。
4. 其他語言或無法取得手機語言時使用英文，不依手機的第二語言選擇。

跟隨手機設定時會隨手機語言變更；手動選擇後不受影響。啟動時先讀取設定，避免閃現錯誤語言。瀏覽的國家或地點不影響介面語言，地名一律保留原文。

翻譯資源位於 `lib/l10n/`，`app_en.arb` 為模板，日文與中文資源依 `l10n.yaml` 生成。新增介面文字時，應在各語言 ARB 加入相同 key，再執行 `flutter gen-l10n`。

標題、按鈕、tooltip、搜尋提示、空清單、排序提示、錯誤訊息與國家名稱透過 ARB 顯示。Controller 使用錯誤類型表達狀態，由畫面決定顯示的翻譯文字。

## 程式結構

| 路徑 | 用途 |
|---|---|
| `android/` | Android 原生專案與平台設定 |
| `ios/` | iOS 原生專案與平台設定 |
| `lib/main.dart` | 啟動程式 |
| `lib/app.dart` | 主題、語系與 MaterialApp |
| `lib/pages/` | 主容器與各功能畫面 |
| `lib/widgets/empty_locations_view.dart` | 主畫面與地點選擇共用的空地點畫面 |
| `lib/pages/add_location_flow.dart` | 共用地點選擇、重複檢查、儲存與錯誤提示流程 |
| `lib/models/area.dart` | 地點模型，保留各階層祖先 ID |
| `lib/controllers/locations_controller.dart` | 共用地點狀態與排序 |
| `lib/controllers/language_controller.dart` | 語言設定 |
| `lib/controllers/settings_controller.dart` | 主題與溫度單位設定 |
| `lib/services/area_catalog.dart` | 地點 JSON 解析與搜尋 |
| `lib/services/weather_service.dart` | 天氣請求、快取與資料解析 |
| `lib/services/location_storage.dart` | 地點與順序的本機儲存 |
| `lib/services/language_storage.dart` | 語言設定的本機儲存 |
| `lib/services/settings_storage.dart` | 主題與溫度設定的本機儲存 |
| `lib/l10n/` | 翻譯資源與地點顯示文字 |
| `assets/data/areas.json` | 台灣、日本地點階層資料 |

`MainPage` 持有共用的地點 controller，傳入主畫面與地點頁。主畫面監聽地點及設定變更，更新卡片內容與顯示單位。

## 驗證狀態

已完成的檢查：

- ARB 鍵名、參數、程式引用、YAML 與 JSON 格式檢查。
- 使用 Dart 執行實際 CWA、tenki.jp 資料解析，確認不同縣市 ID、來源華氏、代表地點、日本 municipality 降雨欄位與缺值處理。
- 實際 `areas.json` 共 2362 個可選地點，已檢查祖先 ID 對應。
- `WeatherService` 在獨立 Dart 專案通過靜態分析。
- 使用 `6500300` 中和區的 Week／3hr 資料確認 `16～20°C`、`61～68°F`、第一格 `30%`，以及第一格為 `0%` 或 `---` 的處理；相關 fixture 已附。

上述天氣數值為驗證當時的來源快照，不代表目前天氣。

原驗證環境未安裝 Flutter SDK。完整的 `flutter gen-l10n`、`flutter analyze`、Android APK 編譯、iOS 編譯，以及兩個平台的裝置畫面測試仍待執行。請在 `mobile_app` 完成設定後，執行上方的共用檢查並在目標平台驗證。
