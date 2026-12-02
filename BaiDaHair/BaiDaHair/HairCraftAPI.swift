import Foundation
import HaiCCBbaseSDK
import UIKit

struct HairTemplateCategory {
  let id: Int
  let name: String
  let beforeIconURL: URL?
  let afterIconURL: URL?
  let backgroundURL: URL?
  let tags: String

  func hasTag(_ tag: String) -> Bool {
    tags.split { ",;|，；".contains($0) || $0.isWhitespace }.contains { $0 == tag }
  }
}

struct HairTemplatePage {
  let records: [HairRemoteTemplate]
  let current: Int
  let pages: Int
  let total: Int
}

struct HairBannerItem {
  let id: Int
  let title: String
  let imageURL: URL
  let jumpType: Int?
  let jumpID: String
}

struct HairImageCreateReceipt {
  let requestID: String
}

enum HairImageResultState {
  case pending
  case completed(URL)
  case failed(String)
}

enum HairCraftAPIError: LocalizedError {
  case sdkNotReady
  case invalidResponse
  case unsupportedTemplate
  case membershipRequired
  case generationRejected(String)
  case resultTimedOut
  case comparisonImageUnavailable
  case comparisonResponseEmpty

  var errorDescription: String? {
    switch self {
    case .sdkNotReady: return "服务尚未初始化，请稍后重试。"
    case .invalidResponse: return "接口返回的数据不完整，请稍后重试。"
    case .unsupportedTemplate: return "该模板暂不支持图片创作。"
    case .membershipRequired: return "当前账号没有图片创作权益，请先开通会员或充值后重试。"
    case .generationRejected(let message): return message.isEmpty ? "图片生成请求未被接受。" : message
    case .resultTimedOut: return "生成仍在处理中，请稍后查询状态。"
    case .comparisonImageUnavailable: return "对比图片已不存在，请重新选择作品。"
    case .comparisonResponseEmpty: return "分析接口没有返回内容，请稍后重试。"
    }
  }
}

/// Uses the SDK's AES encryption, signature and response decryption pipeline.
/// The `obj` field in the API documentation describes the plaintext payload;
/// callers supply it under `data` and never send `obj` directly.
final class HairCraftAPI {
  static let shared = HairCraftAPI()

  private let transport: PutrescineGenusoenantheLeontonautumnalis

  private init() {
    #if DEBUG
      let values = Bundle.main.url(forResource: "SDKConfiguration", withExtension: "plist")
        .flatMap { NSDictionary(contentsOf: $0) }
      let fields = values?["Debug"] as? [String: Any]
      if let address = fields?["BusinessAPIBaseURL"] as? String,
        let url = URL(string: address), url.scheme == "https", url.host != nil {
        transport = PutrescineGenusoenantheLeontonautumnalis(
          carryMarkettownHeatprostration: [HairDirectAPIEndpoint(baseURL: url), PierFixedness()])
      } else {
        transport = .queueupScowl
      }
    #else
      transport = .queueupScowl
    #endif
  }

  func categories(type: Int = 6) async throws -> [HairTemplateCategory] {
    let payload = try await request(.hairTemplateCategories, data: ["type": type])
    guard let rows = payload["categoryList"] as? [[String: Any]] else {
      throw HairCraftAPIError.invalidResponse
    }
    #if DEBUG
      NSLog("[HairCatalog] type=%d categoryCount=%d", type, rows.count)
    #endif
    let sortedRows = rows.sorted {
      (Self.integer($0["sort"]) ?? 0) < (Self.integer($1["sort"]) ?? 0)
    }
    return sortedRows.compactMap { row in
      guard let id = Self.integer(row["id"]), let name = row["name"] as? String else { return nil }
      return HairTemplateCategory(id: id, name: name,
        beforeIconURL: Self.httpsURL(row["beforeIcon"]),
        afterIconURL: Self.httpsURL(row["afterIcon"]),
        backgroundURL: Self.httpsURL(row["backgroundUrl"]), tags: row["tags"] as? String ?? "")
    }
  }

  func banners(moduleType: Int = 1) async throws -> [HairBannerItem] {
    let payload = try await request(.hairBannerList, data: ["moduleType": moduleType])
    guard let rows = payload["itemDtoList"] as? [[String: Any]] else {
      throw HairCraftAPIError.invalidResponse
    }
    #if DEBUG
      NSLog("[HairBanner] moduleType=%d count=%d", moduleType, rows.count)
    #endif
    return rows.compactMap { row in
      guard let id = Self.integer(row["id"]),
        let imageURL = Self.httpsURL(row["itemCoverImage"]) else { return nil }
      return HairBannerItem(id: id, title: row["itemTitle"] as? String ?? "",
        imageURL: imageURL, jumpType: Self.integer(row["itemJumpType"]),
        jumpID: Self.string(row["itemJumpId"]) ?? "")
    }
  }

  func template(mainID: Int) async throws -> HairRemoteTemplate {
    let payload = try await request(.hairTemplateDetail, data: ["mainId": mainID])
    guard let template = Self.parseTemplate(payload, categoryID: 0) else {
      throw HairCraftAPIError.invalidResponse
    }
    return template
  }

  func templates(categoryID: Int, pageNo: Int = 1, pageSize: Int = 20,
    pageGroup: Int? = nil) async throws -> HairTemplatePage {
    guard pageNo > 0, pageSize > 0 else { throw HairCraftAPIError.invalidResponse }
    var data: [String: Any] = ["categoryId": categoryID, "pageNo": pageNo, "pageSize": pageSize]
    if let pageGroup { data["pageGroup"] = pageGroup }
    let payload = try await request(.hairTemplatePage, data: data)
    guard let rows = payload["records"] as? [[String: Any]] else {
      throw HairCraftAPIError.invalidResponse
    }
    let records = rows.compactMap { Self.parseTemplate($0, categoryID: categoryID) }
    return HairTemplatePage(records: records,
      current: Self.integer(payload["current"]) ?? pageNo,
      pages: Self.integer(payload["pages"]) ?? 0,
      total: Self.integer(payload["total"]) ?? records.count)
  }

  private static func parseTemplate(_ row: [String: Any], categoryID: Int) -> HairRemoteTemplate? {
    let items = row["itemList"] as? [[String: Any]] ?? []
    let item = items.first { ($0["sourceType"] as? String) == "HS_IMAGE_CREATE" }
      ?? items.first ?? [:]
    guard let mainID = Self.integer(row["mainId"]) ?? Self.integer(item["mainId"]) else {
      return nil
    }
    let templateID = Self.string(item["templateId"]) ?? Self.string(row["templateId"]) ?? ""
    return HairRemoteTemplate(mainID: mainID, templateID: templateID,
      name: row["templateName"] as? String ?? item["templateName"] as? String ?? "",
      categoryID: Self.integer(row["categoryId"]) ?? Self.integer(item["categoryId"]) ?? categoryID,
      sourceType: item["sourceType"] as? String ?? row["sourceType"] as? String ?? "",
      templateURL: Self.httpsURL(row["templateLink"]) ?? Self.httpsURL(row["templateLinkNew"])
        ?? Self.httpsURL(item["templateLink"]) ?? Self.httpsURL(item["templateLinkNew"]),
      tags: item["tags"] as? String ?? row["tags"] as? String ?? "",
      extJSON: item["extJson"] as? String ?? row["extJson"] as? String ?? "")
  }

  func createImage(template: HairRemoteTemplate, photo: InputPhoto,
    picCount: Int = 1) async throws -> HairImageCreateReceipt {
    guard !template.templateID.isEmpty,
      template.sourceType.isEmpty || template.sourceType == "HS_IMAGE_CREATE" else {
      throw HairCraftAPIError.unsupportedTemplate
    }
    guard picCount > 0 else { throw HairCraftAPIError.invalidResponse }
    let uploaded = try await HairPhotoUploadService.shared.upload(photo)
    var imageURLs: [String] = []
    var enhance = ""
    if let extData = template.extJSON.data(using: .utf8),
      let ext = try? JSONSerialization.jsonObject(with: extData) as? [String: Any],
      let imgCreate = ext["imgCreate"] as? [String: Any] {
      enhance = imgCreate["enhance"] as? String ?? ""
      imageURLs = (imgCreate["templateList"] as? [String] ?? []).filter {
        Self.httpsURL($0) != nil
      }
    }
    imageURLs.append(uploaded.sourceURL.absoluteString)
    return try await submitImage(data: [
      "enhance": enhance,
      "imgUrls": imageURLs,
      "picCount": picCount,
      "sourceType": "HS_IMAGE_CREATE",
      "tags": template.tags,
      "templateId": template.templateID,
      "userImgMd5": uploaded.md5
    ])
  }

  /// The documented create request does not mark templateId as required. The
  /// editor tools submit their chosen effect as an enhancement prompt when
  /// they do not have a server-issued template ID.
  func createImage(draft: CreationDraft, photo: InputPhoto) async throws -> HairImageCreateReceipt {
    if let template = draft.style.remoteTemplate {
      return try await createImage(template: template, photo: photo)
    }
    let chosenColor = draft.color == 0 ? "保留原有发色" : "将发色改成\(HairStore.colors[draft.color])"
    let prompt: String
    switch draft.function {
    case .bangs:
      prompt = "保持原照片人物身份、五官、姿势和背景不变，参考所选\(draft.style.title)造型，将刘海改成\(draft.title)，\(chosenColor)，效果自然真实。"
    case .volume:
      prompt = "保持原照片人物身份、五官、姿势和背景不变，\(draft.option == 0 ? "轻度延长" : "明显延长")头发，保留原有发质，\(chosenColor)，效果自然真实。"
    case .color:
      prompt = "保持原照片人物身份、五官、姿势、发型和背景不变，只将头发颜色改成\(HairStore.colors[draft.color])，效果自然真实。"
    case .style:
      prompt = "保持原照片人物身份、五官、姿势和背景不变，将发型改成\(draft.style.title)，\(chosenColor)，效果自然真实。"
    case .compare, .card:
      throw HairCraftAPIError.unsupportedTemplate
    }
    let uploaded = try await HairPhotoUploadService.shared.upload(photo)
    return try await submitImage(data: [
      "enhance": prompt,
      "imgUrls": [uploaded.sourceURL.absoluteString],
      "picCount": 1,
      "sourceType": "HS_IMAGE_CREATE",
      "tags": draft.function.rawValue,
      "userImgMd5": uploaded.md5
    ])
  }

  private func submitImage(data: [String: Any]) async throws -> HairImageCreateReceipt {
    let payload = try await request(.hairImageCreate, data: data)
    guard payload["success"] as? Bool != false else {
      let message = payload["message"] as? String ?? ""
      if message == "10006" { throw HairCraftAPIError.membershipRequired }
      throw HairCraftAPIError.generationRejected(message)
    }
    guard let requestID = payload["requestId"] as? String, !requestID.isEmpty else {
      throw HairCraftAPIError.invalidResponse
    }
    return HairImageCreateReceipt(requestID: requestID)
  }

  func imageResult(requestID: String) async throws -> HairImageResultState {
    guard !requestID.isEmpty else { throw HairCraftAPIError.invalidResponse }
    let payload = try await request(.hairImageResult,
      data: ["requestId": requestID, "sourceType": "ImageFaceSwap"])
    let status = Self.integer(payload["status"])
    if status == 3 {
      return .failed(payload["message"] as? String ?? "图片生成失败，请重试。")
    }
    if status == 2 {
      let images = payload["picComps"] as? [[String: Any]] ?? []
      guard let url = images.compactMap({ Self.httpsURL($0["url"]) }).first else {
        throw HairCraftAPIError.invalidResponse
      }
      return .completed(url)
    }
    return .pending
  }

  func waitForImage(requestID: String) async throws -> URL {
    for attempt in 0..<30 {
      if attempt > 0 { try await Task.sleep(nanoseconds: 2_000_000_000) }
      switch try await imageResult(requestID: requestID) {
      case .completed(let url): return url
      case .failed(let message): throw HairCraftAPIError.generationRejected(message)
      case .pending: continue
      }
    }
    throw HairCraftAPIError.resultTimedOut
  }

  @MainActor
  func createVideo(draft: CreationDraft) async throws -> String {
    // Animate the generated result, not the original photo or template thumbnail.
    let photo: InputPhoto
    if let source = draft.sourceResult {
      guard !source.isDemo, hairImageResource(source.imageName) != nil else {
        throw HairPhotoUploadError.localPhotoRequired
      }
      photo = InputPhoto(id: source.id.uuidString, file: source.imageName)
    } else if let selected = draft.photo, selected.file != nil {
      photo = selected
    } else {
      throw HairPhotoUploadError.localPhotoRequired
    }
    guard let template = draft.videoTemplate, template.id > 0,
      template.supportsGeneration else {
      throw HairCraftAPIError.generationRejected("视频模板参数不完整，请重新选择或联系工作人员检查配置。")
    }
    let uploaded = try await HairPhotoUploadService.shared.upload(photo)
    let payload = try await request(.hairVideoGenerate, data: [
      "taskType": "VIDEO", "duration": template.duration, "aspectRatio": template.aspectRatio,
      "imageUrls": [uploaded.sourceURL.absoluteString],
      "templateId": template.id, "title": draft.sourceResult?.title ?? draft.title,
      "authorName": template.authorName,
      "withWatermark": 0
    ])
    // Video uses membership entitlement; pointStatus does not gate this product.
    guard let recordID = Self.integer(payload["recordId"]), recordID > 0 else {
      throw HairCraftAPIError.invalidResponse
    }
    return String(recordID)
  }

  func videoTemplateCategories() async throws -> [HairVideoTemplateCategory] {
    let payload = try await request(.hairVideoTemplateCategories,
      data: ["videoType": "AI_VIDEO_COMMON"])
    guard let rows = payload["categories"] as? [[String: Any]] else {
      throw HairCraftAPIError.invalidResponse
    }
    return rows.compactMap(HairVideoTemplateCategory.parse)
  }

  func videoTemplates(categoryID: Int, pageNo: Int) async throws -> (templates: [HairVideoTemplate], hasMore: Bool) {
    let payload = try await request(.hairVideoTemplateList,
      data: ["videoType": "AI_VIDEO_COMMON", "categoryId": categoryID,
        "pageNo": pageNo, "pageSize": 20])
    guard let rows = payload["data"] as? [[String: Any]] else {
      throw HairCraftAPIError.invalidResponse
    }
    let templates: [HairVideoTemplate]
    do { templates = try HairVideoTemplateList.parse(rows, categoryID: categoryID) }
    catch { throw HairCraftAPIError.invalidResponse }
    return (templates, templates.count >= 20)
  }

  func videoResult(recordID: String) async throws -> HairImageResultState {
    // This endpoint is a paged history, not a single-task lookup. Never take
    // the first row: only the record returned by this submission is eligible.
    for pageNo in 1...20 {
      let payload = try await request(.hairVideoDetail,
        data: ["pageNo": pageNo, "pageSize": 50])
      guard let rows = payload["data"] as? [[String: Any]] else {
        throw HairCraftAPIError.invalidResponse
      }
      do {
        if let result = try HairVideoRecordState.matching(rows, recordID: recordID) {
          switch result {
          case .pending: return .pending
          case .completed(let url): return .completed(url)
          case .failed(let message): return .failed(message)
          }
        }
      } catch {
        throw HairCraftAPIError.invalidResponse
      }
      if rows.count < 50 { break }
    }
    return .pending
  }

  func waitForVideo(recordID: String) async throws -> URL {
    guard Int(recordID).map({ $0 > 0 }) == true else {
      throw HairCraftAPIError.invalidResponse
    }
    for attempt in 0..<120 {
      try Task.checkCancellation()
      if attempt > 0 { try await Task.sleep(nanoseconds: 5_000_000_000) }
      switch try await videoResult(recordID: recordID) {
      case .completed(let url): return url
      case .failed(let message): throw HairCraftAPIError.generationRejected(message)
      case .pending: continue
      }
    }
    throw HairCraftAPIError.resultTimedOut
  }

  /// Images follow the selected order, matching the comparison preview and report.
  @MainActor
  func compareHairstyles(_ works: [HairWork]) async throws -> HairComparisonAnalysis {
    guard (2...3).contains(works.count) else { throw HairCraftAPIError.invalidResponse }
    let images = try works.map { work -> String in
      guard let image = hairImageResource(work.imageName),
        image.size.width > 0, image.size.height > 0 else {
        throw HairCraftAPIError.comparisonImageUnavailable
      }
      // The API accepts data:image Base64. Bound the payload without uploading
      // another copy or re-running image generation.
      let scale = min(1, 1280 / max(image.size.width, image.size.height))
      let size = CGSize(width: max(1, image.size.width * scale), height: max(1, image.size.height * scale))
      let format = UIGraphicsImageRendererFormat()
      format.scale = 1
      format.opaque = true
      let resized = UIGraphicsImageRenderer(size: size, format: format).image { context in
        UIColor.white.setFill()
        context.fill(CGRect(origin: .zero, size: size))
        image.draw(in: CGRect(origin: .zero, size: size))
      }
      guard let data = resized.jpegData(compressionQuality: 0.85) else {
        throw HairCraftAPIError.comparisonImageUnavailable
      }
      return "data:image/jpeg;base64," + data.base64EncodedString()
    }
    let names = works.enumerated().map { "图片\($0.offset + 1)：\($0.element.title)" }.joined(separator: "；")
    let payload = try await request(.hairComparisonAnalysis, data: [
      "promptType": "HAIR_STYLE_COMPARISON",
      "userImgs": images,
      "usrMsg": "请按图片顺序对比这些发型：\(names)。从风格、打理难度、整体感觉三个维度分析，以图片可见内容为依据，不确定的地方请说明。请用中文，尽量返回JSON对象，style、maintenance、overallFeeling三个字段的值均为文本。"
    ])
    guard let message = payload["message"] as? [String: Any],
      let text = message["content"] as? String,
      let report = HairComparisonAnalysis(content: text) else {
      throw HairCraftAPIError.comparisonResponseEmpty
    }
    return report
  }

  private func request(_ endpoint: MuscoviteLawofdiminishingreturns,
    data: [String: Any]) async throws -> [String: Any] {
    guard HairSDKService.shared.canRequestBusinessAPI else { throw HairCraftAPIError.sdkNotReady }
    let response: Any
    do {
      response = try await transport
        .intrigueHypersomniaDropoff(carryMountsthelensNoughtsandcrosses: endpoint,
          bearwnWranglePyorrhoeaPollack: ["data": data])
    } catch let error as NitrogenmustardBrawn {
      if case .pullGenussiumAvailableness(let code, let message) = error,
        code == 10006 || message == "10006" {
        throw HairCraftAPIError.membershipRequired
      }
      throw error
    }
    guard let payload = response as? [String: Any] else { throw HairCraftAPIError.invalidResponse }
    return payload
  }

  private static func integer(_ value: Any?) -> Int? {
    if let value = value as? Int { return value }
    if let value = value as? NSNumber { return value.intValue }
    if let value = value as? String { return Int(value) }
    return nil
  }

  private static func string(_ value: Any?) -> String? {
    if let value = value as? String, !value.isEmpty { return value }
    if let value = integer(value) { return String(value) }
    return nil
  }

  private static func httpsURL(_ value: Any?) -> URL? {
    guard let text = value as? String, let url = URL(string: text),
      url.scheme?.lowercased() == "https", url.host != nil else { return nil }
    return url
  }
}
