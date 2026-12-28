# OpenCCSwift

`OpenCCSwift` 是依照 [OpenCC for C#](https://github.com/doggy8088/opencc) 實作移植的 SwiftPM OpenCC 函式庫。核心行為保留原實作的內嵌字典、locale preset、Trie 最長匹配與多階段轉換流程。

## 範例

請參考 [`Examples/`](Examples/)，內含基本轉換、不套用詞彙轉換、不同簡繁詞庫差異、自訂詞典與 HTML/XML 轉換範例。

## 功能

- 內建 `cn`、`hk`、`tw`、`tw2`、`tw2g`、`twp`、`jp` locale。
- 支援 `Full`、`Cn2t`、`T2cn` preset。
- 支援自訂字典與多個字典群組串接。
- 以 `UnicodeScalar` 實作 Trie，符合 C# Rune/code point 轉換語意。
- 支援 XML-compatible HTML 轉換與還原。
- MIT 授權，與原 C# OpenCC 專案相同。

## 支援平台

`HtmlConverter` 需要 macOS（含 Mac Catalyst）、Linux 或 Windows，因為 iOS、tvOS、watchOS、visionOS 的 SDK 沒有它使用的 `XMLDocument`。其他功能在 iOS、tvOS、watchOS、visionOS 都可以使用。

CI 在 macOS 執行測試，並編譯 iOS 版函式庫。Linux 只驗證過編譯，Windows 尚未驗證。

## 新手上路

### 開發環境需求

- Swift 6.0+
- Swift Package Manager
- Xcode Command Line Tools 或 Xcode
- Git

檢查環境：

```bash
swift --version
git --version
```

### 加入專案

在你的 `Package.swift` 加入：

```swift
.package(url: "https://github.com/doggy8088/opencc-swift.git", branch: "main")
```

並在 target dependency 加入：

```swift
.product(name: "OpenCCSwift", package: "opencc-swift")
```

### 第一個程式

```swift
import OpenCCSwift

let converter = try OpenCC.converter(from: "cn", to: "tw2")
print(converter.convert("汉语")) // 漢語
```

## Locale 與 preset

預設 `OpenCC.converter(from:to:)` 使用 full preset：

| from/to | 說明 |
| --- | --- |
| `cn` | 中國大陸簡體 |
| `hk` | 香港繁體異體字 |
| `tw` | 台灣繁體，採用台灣常見的寫法（污染、潮濕、發布） |
| `tw2` | 台灣繁體常用詞，以軟體與技術文件為準 |
| `tw2g` | 台灣繁體常用詞，給法律、醫藥、新聞等一般文件使用 |
| `twp` | 台灣繁體含 IT、姓名與其他詞彙 |
| `jp` | 日本新字體/異體字 |
| `t` | passthrough，不載入該階段字典 |

`tw2` 與 `tw2g` 的差別在「程序、對象、支持、設置、實現、性能、類型」這類詞。它們在軟體文件是「程式、物件、支援、設定、實作、效能、型別」，在法律、醫藥與新聞的意思不同，臺灣也照原樣寫。`tw2` 以軟體文件為準；`tw2g` 預設保留，只轉換「应用程序、系统设置、数据库对象」這類明確的軟體用語：

| 輸入 | `tw2` | `tw2g` |
| --- | --- | --- |
| 依法设置专责机构，保护对象 | 依法設定專責機構，保護物件 | 依法設置專責機構，保護對象 |
| 应用程序的系统设置 | 應用程式的系統設定 | 應用程式的系統設定 |
| 软件、信息、网络 | 軟體、資訊、網路 | 軟體、資訊、網路 |

`tw2` 的「台／臺」規則：日常用語用「台」（台北、舞台、電視台），「颱」「檯」不變（颱風、櫃檯），正式名稱保留「臺」（國立臺灣大學、臺北市政府、新臺幣）。輸入寫成「台」的正式名稱也會統一成「臺」。tw2 轉回其他地區時不會把「台」改回「臺」，所以 `tw → tw2 → tw` 不保證能還原原文。白名單來源是 opencc-js 的 `src/custom/TW2TaiProperNouns.js`，字典資料是 `TW2Tai`／`TW2TaiRev`，用 opencc-js 的 `tools/gen-tw2-tai.mjs` 產生。

方向限定 preset：

```swift
let cnToTw = try Presets.Cn2t.converter(from: "cn", to: "tw2")
let twToCn = try Presets.T2cn.converter(from: "tw", to: "cn")
```

## 自訂字典

字串格式與 C# 實作相同：每筆 `來源 目標`，筆與筆之間以 `|` 分隔。

```swift
let converter = OpenCC.customConverter("香蕉 banana|蘋果 apple|梨 pear")
print(converter.convert("香蕉 蘋果 梨")) // banana apple pear
```

也可以使用 `DictEntry`：

```swift
let converter = OpenCC.customConverter([
    DictEntry("“", "「"),
    DictEntry("”", "」"),
])
```

## 進階組合

`OpenCC.converterFactory(_:)` 會依序套用每個 `DictGroup`，等同 C# 版本先處理 `from` 群組，再處理 `to` 群組。

```swift
let first = DictGroup.fromEntries([DictEntry("a", "b")])
let second = DictGroup.fromEntries([DictEntry("b", "c")])
let converter = OpenCC.converterFactory([first, second])
print(converter.convert("a")) // c
```

## XML-compatible HTML 轉換

與 C# 版本一樣，這裡處理的是可被 XML parser 解析的 HTML/XML。會轉換 lang 範圍內的文字節點、`meta[name=description|keywords]` 的 `content`、`img alt`、`input[type=button] value`，略過 `script`、`style` 與 `ignore-opencc` class。

iOS、tvOS、watchOS、visionOS 沒有 `HtmlConverter`，見[支援平台](#支援平台)。

```swift
let converter = try OpenCC.converter(from: "hk", to: "cn")
let xml = "<html lang='zh-HK'><body><p lang='zh-HK'>漢語</p></body></html>"
let html = try HtmlConverter(converter: converter, xml: xml, fromLangTag: "zh-HK", toLangTag: "zh-CN")
html.convert()
print(html.xmlString())
try html.restore()
```

## 開發

```bash
swift test
swift run BasicExample
swift run CustomExample
swift run HtmlExample
```

更多移植細節請見 `DEVELOPMENT.md`。

## License

MIT

轉換字典源自 [OpenCC](https://github.com/BYVoid/OpenCC)（Apache-2.0）並經過修改，授權見 [LICENSE-OPENCC.txt](https://github.com/doggy8088/opencc-swift/blob/main/LICENSE-OPENCC.txt)。

罕用字對照表取自 Unicode 的 Unihan 資料，授權見 [LICENSE-UNICODE.txt](https://github.com/doggy8088/opencc-swift/blob/main/LICENSE-UNICODE.txt)。

## 台灣詞彙品質改善

`tw2` / `tw2g` / `twp` 的共用詞彙規則、語境限制、測試結果與效能對照，請見 [台灣詞彙品質說明](https://github.com/doggy8088/opencc-rust/blob/main/quality/README.md)。
