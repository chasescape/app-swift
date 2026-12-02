import Foundation

@main
struct HairVideoTemplateTests {
  static func main() throws {
    let category = HairVideoTemplateCategory.parse([
      "categoryId": 42, "name": "动作", "templates": [
        ["id": 800, "templateName": "轻转头", "coverUrl": "https://example.com/cover.jpg",
         "duration": 20, "aspectRatio": "16:9", "costPoints": 999],
        ["id": "801", "title": "自然微笑", "coverUrl": "http://example.com/unsafe.jpg"],
        ["id": 0, "title": "无效模板"]
      ]
    ])!
    assert(category.id == 42 && category.templates.count == 2)
    assert(category.templates[0].name == "轻转头" && category.templates[0].duration == 20)
    assert(category.templates[0].aspectRatio == "16:9")
    assert(category.templates[1].id == 801 && category.templates[1].coverURL == nil)
    let data = try JSONEncoder().encode(category.templates[0])
    let restored = try JSONDecoder().decode(HairVideoTemplate.self, from: data)
    assert(restored == category.templates[0])
    assert(HairVideoTemplateCategory.parse(["categoryId": 0]) == nil)
    let liveRows: [[String: Any]] = [
      ["id": 67, "templateName": "自然微笑", "coverUrl": "", "duration": 5,
       "aspectRatio": "9:16", "costPoints": 0, "modelUrl": ["https://example.com/smile.png"]],
      ["id": 68, "templateName": "轻转头", "coverUrl": "", "duration": 5,
       "aspectRatio": "9:16", "modelUrl": ["https://example.com/turn.png"]]
    ]
    let flat = try HairVideoTemplateList.parse(liveRows, categoryID: 34)
    assert(flat.map(\.id) == [67, 68])
    assert(flat[0].coverURL?.absoluteString == "https://example.com/smile.png")
    assert(flat.allSatisfy { $0.duration == 5 && $0.supportsGeneration })
    for duration in [1, 6, 12, 45] {
      let template = HairVideoTemplate.parse([
        "id": 67, "duration": duration, "aspectRatio": "9:16"
      ])!
      assert(template.duration == duration && template.supportsGeneration)
    }
    for duration in [0, -1] {
      let template = HairVideoTemplate.parse([
        "id": 67, "duration": duration, "aspectRatio": "9:16"
      ])!
      assert(!template.supportsGeneration)
    }
    let grouped = try HairVideoTemplateList.parse([
      ["categoryId": 34, "templates": liveRows],
      ["categoryId": 35, "templates": [["id": 99]]]
    ], categoryID: 34)
    assert(grouped == flat)
    let empty = try HairVideoTemplateList.parse([], categoryID: 34)
    assert(empty.isEmpty)
    do {
      _ = try HairVideoTemplateList.parse([["unexpected": "shape"]], categoryID: 34)
      fatalError("Malformed rows must not silently become an empty catalog")
    } catch {}
    print("HairVideoTemplateTests: passed")
  }
}
