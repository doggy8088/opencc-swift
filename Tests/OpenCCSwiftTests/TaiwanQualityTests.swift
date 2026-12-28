import Foundation
import Testing
@testable import OpenCCSwift

@Test func taiwanQualityAndIdempotenceOnEveryRoute() throws {
    let file = Bundle.module.url(forResource: "taiwan-quality", withExtension: "tsv")!
    let lines = try String(contentsOf: file, encoding: .utf8).split(separator: "\n")
    let cases = Dictionary(grouping: lines.map { $0.split(separator: "\t").map(String.init) }, by: { $0[0] })
    #expect(Set(cases.keys) == ["t", "tw", "hk", "tw2", "twp", "tw2g"])
    for (route, rows) in cases {
        let c = try OpenCC.converter(from: "cn", to: route)
        for row in rows {
            #expect(c.convert(row[1]) == row[2], "\(route): \(row[1])")
            #expect(c.convert(row[2]) == row[2], "idempotence \(route): \(row[2])")
            if ["tw2", "twp", "tw2g"].contains(route) {
                #expect(!row[2].contains("賬") && !row[2].contains("羣"))
            }
        }
    }
}

@Test(arguments: [
    ("tw2", "t", "開發者的開發環境與競品", "開發者的開發環境與競品"),
    ("tw2", "hk", "開發者的開發環境與競品", "開發者的開發環境與競品"),
    ("twp", "t", "類別範本", "類模板"),
    ("jp", "t", "侠と蝉、反乱を放棄、遥かな猪", "俠と蟬、叛亂を拋棄、遙かな豬"),
])
func otherSourcesLeaveNoSimplifiedCharacters(from: String, to: String, source: String, expected: String) throws {
    #expect(try OpenCC.converter(from: from, to: to).convert(source) == expected)
}
