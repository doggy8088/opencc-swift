import Testing
@testable import OpenCCSwift

@Test func trieUsesLongestMatch() {
    let trie = Trie()
    trie.addWord(source: "ab", target: "X")
    trie.addWord(source: "a", target: "Y")

    #expect(trie.convert("abca") == "XcY")
}

@Test func trieLoadsPipeSeparatedDictionaryAndSkipsMalformedLines() {
    let trie = Trie()
    trie.loadDict("a b|invalid|c d|Web 平台庫\tWeb 平台函式庫")

    #expect(trie.convert("a") == "b")
    #expect(trie.convert("c") == "d")
    #expect(trie.convert("Web 平台庫") == "Web 平台函式庫")
    #expect(trie.convert("x") == "x")
}

@Test func converterFactoryConvertsSequentially() {
    let group1 = DictGroup.fromEntries([DictEntry("a", "b")])
    let group2 = DictGroup.fromEntries([DictEntry("b", "c")])

    let converter = OpenCC.converterFactory([group1, group2])

    #expect(converter.convert("a") == "c")
}

@Test func builtInConverterConvertsCnToTw2() throws {
    let converter = try OpenCC.converter(from: "cn", to: "tw2")

    #expect(converter.convert("汉语") == "漢語")
}

@Test func builtInConverterConvertsPreferredTaiwanTermsToTw2() throws {
    let converter = try OpenCC.converter(from: "cn", to: "tw2")
    let cases = [
        ("视频", "影片"),
        ("音频", "音訊"),
        ("软件", "軟體"),
        ("硬件", "硬體"),
        ("程序", "程式"),
        ("进程", "行程"),
        ("进程间通信", "行程間通訊"),
        ("线程", "執行緒"),
        ("数据", "資料"),
        ("数据库", "資料庫"),
        ("网络", "網路"),
        ("信息", "資訊"),
        ("质量", "質量"),
        ("用户", "使用者"),
        ("默认", "預設"),
        ("创建", "建立"),
        ("实现", "實作"),
        ("运行", "執行"),
        ("发布", "發布"),
        ("屏幕", "螢幕"),
        ("界面", "介面"),
        ("文档", "文件"),
        ("操作系统", "作業系統"),
        ("剑指", "針對"),
        ("痛点", "痛點"),
        ("硬伤", "罩門"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func builtInConverterConvertsHighConfidenceTaiwanTechTermsToTw2() throws {
    let converter = try OpenCC.converter(from: "cn", to: "tw2")
    let cases = [
        ("电子邮件", "電子郵件"),
        ("数据库", "資料庫"),
        ("网络服务", "網路服務"),
        ("应用程序网关", "應用程式閘道"),
        ("镜像文件", "映像檔"),
        ("保存更改", "儲存變更"),
        ("文件名和文件系统", "檔名和檔案系統"),
        ("文件描述符和函数调用", "檔案描述子和函式呼叫"),
        ("渲染管线和内存分配", "算繪管線和記憶體配置"),
        ("网络栈和网络适配器", "網路堆疊和網路介面卡"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func builtInConverterHandlesCnToTw2ProjectItemContexts() throws {
    let converter = try OpenCC.converter(from: "cn", to: "tw2")
    let cases = [
        ("项目", "項目"),
        ("清单项目", "清單項目"),
        ("每个项目", "每個項目"),
        ("项目文件夹", "專案資料夾"),
        ("项目的", "項目的"),
        ("项目目录", "專案目錄"),
        ("项目管理", "項目管理"),
        ("项目设置", "專案設定"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func builtInConverterHandlesCnToTw2ResearchEdgeCases() throws {
    let converter = try OpenCC.converter(from: "cn", to: "tw2")
    let cases = [
        ("数据结构数据库", "資料結構資料庫"),
        ("响应式编程响应头", "響應式程式設計回應標頭"),
        ("命令行工具", "命令列工具"),
        ("Web 平台库", "Web 平台函式庫"),
        ("for 循环和while 循环", "for 迴圈和while 迴圈"),
        ("控制台打印日志", "輸出到 Console記錄"),
        ("元数据 API", "中繼資料 API"),
        ("类（ Class ）加载器", "類別（ Class ）載入器"),
        ("“数据库”, “网络请求”", "“資料庫”, “網路請求”"),
        ("项目设置：默认值", "專案設定：預設值"),
        ("「类」", "「類別」"),
        ("类。", "類別。"),
        ("（视频）", "（影片）"),
        ("千钧一发", "千鈞一髮"),
        ("一触即发", "一觸即發"),
        ("百发百中", "百發百中"),
        ("爆发发布", "爆發發布"),
        ("台湾台球桌", "台灣撞球桌"),
        ("折叠粘土", "折疊黏土"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func builtInConverterHandlesCnToTw2SentenceEdgeCases() throws {
    let converter = try OpenCC.converter(from: "cn", to: "tw2")
    let cases = [
        ("默认用户界面支持数据库和网络请求。", "預設使用者介面支援資料庫和網路請求。"),
        ("命令行工具加载配置文件。", "命令列工具載入設定檔。"),
        ("创建软件项目目录和项目设置。", "建立軟體專案目錄和專案設定。"),
        ("调试器显示调用堆栈和断点。", "偵錯工具顯示呼叫堆疊和中斷點。"),
        ("响应式编程教程包含缓存策略。", "響應式程式設計教學課程包含快取策略。"),
        ("我们的程序使用数据库和线程。", "我們的應用程式使用資料庫和執行緒。"),
        ("请打开用户界面并刷新屏幕。", "請打開使用者介面並重新整理螢幕。"),
        ("API 返回默认值和错误消息。", "API 返回預設值和錯誤訊息。"),
        ("在 while 循环中调用函数。", "在 while 迴圈中呼叫函式。"),
        ("for 循环处理数组和字符串。", "for 迴圈處理陣列和字串。"),
        ("配置文件位于项目目录。", "設定檔位於專案目錄。"),
        ("命令行工具输出调试信息。", "命令列工具輸出除錯資訊。"),
        ("代码审查发现内存泄漏。", "程式碼審查發現記憶體洩漏。"),
        ("进程间通信和多线程", "行程間通訊和多執行緒"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func builtInConverterHandlesCnToTw2MixedMediaUiAndUnicodeCases() throws {
    let converter = try OpenCC.converter(from: "cn", to: "tw2")
    let cases = [
        ("接口和抽象类", "介面和抽象類別"),
        ("控制台打印", "輸出到 Console"),
        ("文档注释", "文件註解"),
        ("监控摄像头", "監視攝影機"),
        ("赛博朋克", "賽博龐克"),
        ("黑客帝国", "駭客任務"),
        ("星球大战", "星際大戰"),
        ("指环王", "魔戒"),
        ("泰坦尼克号", "鐵達尼號"),
        ("星际穿越", "星際效應"),
        ("钢铁侠", "鋼鐵人"),
        ("单反相机", "單眼相機"),
        ("鼠标事件", "滑鼠事件"),
        ("菜单链接账户账号", "選單連結帳戶帳號"),
        ("🚀发布数据库 v2.0", "🚀發布資料庫 v2.0"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func builtInConverterDocumentsCurrentPublishReleaseBehaviorToTw2() throws {
    let converter = try OpenCC.converter(from: "cn", to: "tw2")
    let cases = [
        ("软件发布", "軟體發布"),
        ("发布响应式编程教程", "發布響應式程式設計教學課程"),
        ("发布数据库迁移脚本", "發布資料庫遷移指令碼"),
        ("发布公告", "發布公告"),
        ("发布新版本", "發布新版本"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func builtInConverterUsesPingTaiNotPingTaiInTw2() throws {
    let cnToTw2 = try OpenCC.converter(from: "cn", to: "tw2")
    let cases: [(String, String)] = [
        // bare 平台 (simplified) → 平台 (tw2), never 平臺
        ("平台", "平台"),
        // common platform compounds
        ("跨平台", "跨平台"),
        ("软件平台", "軟體平台"),
        ("作业平台", "作業平台"),
        // library compounds still expand 庫→函式庫
        ("Web 平台库", "Web 平台函式庫"),
        ("全平台库列表", "全平台函式庫列表"),
        ("原生平台库", "原生平台函式庫"),
    ]
    for (source, expected) in cases {
        #expect(cnToTw2.convert(source) == expected)
    }

    // tw2 → cn reverse: 平台 maps back to 平台
    let tw2ToCn = try OpenCC.converter(from: "tw2", to: "cn")
    let revCases: [(String, String)] = [
        ("跨平台", "跨平台"),
        ("軟體平台", "软件平台"),
    ]
    for (source, expected) in revCases {
        #expect(tw2ToCn.convert(source) == expected)
    }
}

@Test func builtInConverterUsesTaiExceptOfficialNamesInTw2() throws {
    let cnToTw2 = try OpenCC.converter(from: "cn", to: "tw2")
    let cases: [(String, String)] = [
        // 日常用語用「台」
        ("台北", "台北"),
        ("台湾", "台灣"),
        ("台中", "台中"),
        ("台阶", "台階"),
        ("电视台", "電視台"),
        ("舞台", "舞台"),
        ("后台", "後台"),
        ("台积电", "台積電"),
        // 「颱」「檯」不受影響
        ("台风", "颱風"),
        ("柜台", "櫃檯"),
        ("吧台", "吧檯"),
        ("台灯", "檯燈"),
        // 正式名稱保留「臺」
        ("国立台湾大学", "國立臺灣大學"),
        ("台北市政府", "臺北市政府"),
        ("新台币", "新臺幣"),
        ("台湾银行", "臺灣銀行"),
        ("台湾台北地方法院", "臺灣臺北地方法院"),
        ("我在台北市政府上班", "我在臺北市政府上班"),
    ]
    for (source, expected) in cases {
        #expect(cnToTw2.convert(source) == expected)
    }
}

@Test func builtInConverterNormalizesTaiInTw2OfficialNames() throws {
    let cases: [(String, String, String, String)] = [
        ("tw", "tw2", "臺北", "台北"),
        ("tw", "tw2", "國立臺灣大學", "國立臺灣大學"),
        // 寫成「台」的正式名稱統一成「臺」
        ("tw2", "tw2", "台北市政府", "臺北市政府"),
        ("tw2", "tw2", "新台幣", "新臺幣"),
        ("tw2", "tw2", "台灣臺北地方法院", "臺灣臺北地方法院"),
        ("tw2", "cn", "國立臺灣大學", "国立台湾大学"),
        ("tw2", "cn", "台北", "台北"),
    ]
    for (from, to, source, expected) in cases {
        let converter = try OpenCC.converter(from: from, to: to)
        #expect(converter.convert(source) == expected)
    }
}

@Test func tw2TaiKeepsEveryProperNounInContext() throws {
    let properNouns = Set(
        DictData.TW2Tai.split(separator: "\n").compactMap { line -> String? in
            let parts = line.split(separator: "\t")
            return parts.count == 2 ? String(parts[1]) : nil
        }
    ).subtracting(["台"])
    let cnToTw2 = try OpenCC.converter(from: "cn", to: "tw2")
    let tw2ToCn = try OpenCC.converter(from: "tw2", to: "cn")
    let twToTw2 = try OpenCC.converter(from: "tw", to: "tw2")
    let tw2ToTw2 = try OpenCC.converter(from: "tw2", to: "tw2")

    #expect(!properNouns.isEmpty)
    for noun in properNouns {
        let text = "在\(noun)前"
        #expect(cnToTw2.convert(tw2ToCn.convert(text)) == text)
        #expect(twToTw2.convert(text) == text)
        #expect(tw2ToTw2.convert(text) == text)
    }
}

@Test func builtInConverterConvertsTwToCn() throws {
    let converter = try OpenCC.converter(from: "tw", to: "cn")

    #expect(converter.convert("漢語") == "汉语")
}

@Test func builtInConverterConvertsTw2TechnicalPhrasesToCn() throws {
    let converter = try OpenCC.converter(from: "tw2", to: "cn")
    let cases = [
        ("檔名和檔案系統", "文件名和文件系统"),
        ("檔案描述子和函式呼叫", "文件描述符和函数调用"),
        ("算繪管線和記憶體配置", "渲染管线和内存分配"),
        ("網路堆疊和網路介面卡", "网络栈和网络适配器"),
        ("LLM 模型", "LLM 模型"),
        ("單體應用", "单体应用"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func builtInConverterHandlesTw2ToCnProjectItemContexts() throws {
    let converter = try OpenCC.converter(from: "tw2", to: "cn")
    let cases = [
        ("專案", "专案"),
        ("專案資料夾", "项目文件夹"),
        ("專案的", "项目的"),
        ("專案目錄", "项目目录"),
        ("專案管理", "项目管理"),
        ("專案設定", "项目设置"),
    ]

    for (source, expected) in cases {
        #expect(converter.convert(source) == expected)
    }
}

@Test func customConvertersConvertEntriesAndRawDictionary() {
    let raw = OpenCC.customConverter("香蕉 banana|蘋果 apple|梨 pear")
    let entries = OpenCC.customConverter([
        DictEntry("banana", "香蕉"),
        DictEntry("apple", "蘋果"),
    ])

    #expect(raw.convert("香蕉 蘋果 梨") == "banana apple pear")
    #expect(entries.convert("banana apple") == "香蕉 蘋果")
}

@Test func converterReportsMissingAndUnknownLocales() {
    #expect(throws: OpenCCError.missingLocale(kind: "from")) {
        try OpenCC.converter(from: "", to: "cn")
    }

    #expect(throws: OpenCCError.unknownLocale(kind: "from", locale: "missing")) {
        try OpenCC.converter(from: "missing", to: "cn")
    }
}

@Test func presetsRestrictSupportedDirections() throws {
    _ = try Presets.Cn2t.converter(from: "cn", to: "tw2")
    #expect(throws: OpenCCError.unknownLocale(kind: "from", locale: "tw")) {
        try Presets.Cn2t.converter(from: "tw", to: "cn")
    }

    _ = try Presets.T2cn.converter(from: "tw2", to: "cn")
    #expect(throws: OpenCCError.unknownLocale(kind: "from", locale: "cn")) {
        try Presets.T2cn.converter(from: "cn", to: "tw")
    }
}

#if os(macOS) || targetEnvironment(macCatalyst) || canImport(FoundationXML)
@Test func htmlConverterConvertsXmlCompatibleHtmlAndRestores() throws {
    let converter = OpenCC.customConverter("hello HELLO|keywords KEYWORDS")
    let xml = #"<html lang="zh"><head><meta name="description" content="hello"/><meta name="keywords" content="keywords"/></head><body><p>hello</p><img alt="hello"/><input type="button" value="hello"/><input type="text" value="hello"/><div class="ignore-opencc">hello</div><span lang="en">hello</span><script>hello</script><style>hello</style></body></html>"#
    let html = try HtmlConverter(converter: converter, xml: xml, fromLangTag: "zh", toLangTag: "zh-Hant")

    html.convert()
    let converted = html.xmlString()

    #expect(converted.contains(#"lang="zh-Hant""#))
    #expect(converted.contains(">HELLO</p>"))
    #expect(converted.contains(#"content="HELLO""#))
    #expect(converted.contains(#"content="KEYWORDS""#))
    #expect(converted.contains(#"alt="HELLO""#))
    #expect(converted.contains(#"value="HELLO""#))
    #expect(converted.contains(#"<span lang="en">hello</span>"#))
    #expect(converted.contains(#"<script>hello</script>"#))
    #expect(converted.contains(#"<style>hello</style>"#))

    try html.restore()
    let restored = html.xmlString()
    #expect(restored.contains(#"lang="zh""#))
    #expect(restored.contains(">hello</p>"))
}
#endif
