import Foundation

// Run with:
// swiftc BaiDaHair/Comparison/HairComparisonAnalysis.swift Tests/HairComparisonAnalysisTests.swift -o /tmp/hair-analysis-tests
@main
struct HairComparisonAnalysisTests {
  static func main() {
    let json = #"{"style":"风格内容","maintenance":"打理内容","overallFeeling":"整体内容"}"#
    let structured = HairComparisonAnalysis(content: json)!
    assert(structured.sections.map(\.title) == ["风格", "打理难度", "整体感觉"])
    assert(structured.sections.map(\.content) == ["风格内容", "打理内容", "整体内容"])
    let fenced = HairComparisonAnalysis(content: "```json\n\(json)\n```")!
    assert(fenced.sections.count == 3)
    let plain = "第一款较短，第二款层次较多。\n建议结合日常打理习惯选择。"
    let fallback = HairComparisonAnalysis(content: plain)!
    assert(fallback.sections.count == 1 && fallback.sections[0].content == plain)
    let partial = #"{"style":"不能丢掉这段内容","extra":"补充内容"}"#
    assert(HairComparisonAnalysis(content: partial)!.sections[0].content == partial)
    assert(HairComparisonAnalysis(content: " \n ") == nil)
    let whitespace = #"{"style":"风格","maintenance":" ","overallFeeling":"整体"}"#
    assert(HairComparisonAnalysis(content: whitespace)!.sections[0].content == whitespace)
    print("HairComparisonAnalysis: 6 cases passed")
  }
}
