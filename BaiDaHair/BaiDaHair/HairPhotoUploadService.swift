import CryptoKit
import Foundation
import HaiCCBbaseSDK

struct HairUploadedPhoto {
  let sourceURL: URL
  let md5: String
}

enum HairPhotoUploadError: LocalizedError {
  case sdkNotReady
  case localPhotoRequired
  case invalidSignResponse(String)
  case uploadFailed(Int)

  var errorDescription: String? {
    switch self {
    case .sdkNotReady: return "图片上传服务尚未配置或初始化。"
    case .localPhotoRequired: return "请选择一张本机照片。"
    case .invalidSignResponse(let detail): return "照片上传未开始：\(detail)"
    case .uploadFailed: return "图片上传失败，请稍后重试。"
    }
  }
}

/// Prepares a local user photo for the image-generation API. The returned URL
/// and MD5 must refer to the same JPEG bytes uploaded to OSS.
final class HairPhotoUploadService {
  static let shared = HairPhotoUploadService()

  private init() {}

  func upload(_ photo: InputPhoto) async throws -> HairUploadedPhoto {
    guard HairSDKService.shared.canRequestBusinessAPI else {
      throw HairPhotoUploadError.sdkNotReady
    }
    guard let filename = photo.file else { throw HairPhotoUploadError.localPhotoRequired }
    let imageURL = HairStore.directory.appendingPathComponent(filename)
    let imageData = try Data(contentsOf: imageURL)
    guard !imageData.isEmpty else { throw HairPhotoUploadError.localPhotoRequired }

    let result: Any
    do {
      result = try await PutrescineGenusoenantheLeontonautumnalis.queueupScowl
        .intrigueHypersomniaDropoff(
          carryMountsthelensNoughtsandcrosses: .hairOSSUploadSign,
          bearwnWranglePyorrhoeaPollack: ["data": ["businessPath": "9", "fileTypeStr": "jpg"]]
        )
    } catch let error as NitrogenmustardBrawn {
      if case .pullGenussiumAvailableness(let code, let message) = error,
        code == 10006 || message == "10006" {
        throw HairCraftAPIError.membershipRequired
      }
      throw error
    }
    guard let sign = result as? [String: Any] else {
      throw HairPhotoUploadError.invalidSignResponse("签名接口没有返回数据，请检查产品号或接口配置。")
    }
    guard let signText = sign["signUrl"] as? String, !signText.isEmpty else {
      throw HairPhotoUploadError.invalidSignResponse("签名接口未返回 signUrl。")
    }
    guard let sourceText = (sign["sourceOssUrl"] as? String)
      ?? (sign["sourceUrl"] as? String), !sourceText.isEmpty else {
      throw HairPhotoUploadError.invalidSignResponse("签名接口未返回照片访问地址。")
    }
    let signURL = try secureURL(signText, label: "签名上传地址")
    let sourceURL = try secureURL(sourceText, label: "照片访问地址")
    // The bytes above are always JPEG. Some sign responses omit contentType;
    // requiring it would reject an otherwise usable signed upload URL.
    let contentType = (sign["contentType"] as? String).flatMap { $0.isEmpty ? nil : $0 }
      ?? "image/jpeg"

    var request = URLRequest(url: signURL)
    request.httpMethod = "PUT"
    request.setValue(contentType, forHTTPHeaderField: "Content-Type")
    let (_, response) = try await URLSession.shared.upload(for: request, from: imageData)
    guard let response = response as? HTTPURLResponse,
      (200...299).contains(response.statusCode)
    else { throw HairPhotoUploadError.uploadFailed((response as? HTTPURLResponse)?.statusCode ?? 0) }

    let md5 = Insecure.MD5.hash(data: imageData).map { String(format: "%02x", $0) }.joined()
    return HairUploadedPhoto(sourceURL: sourceURL, md5: md5)
  }

  /// OSS can return an HTTP URL even when its host supports TLS. Preserve the
  /// signed path and query verbatim while upgrading the transport; never send
  /// the user's photo over an HTTP connection.
  private func secureURL(_ raw: String, label: String) throws -> URL {
    let normalized: String
    if raw.lowercased().hasPrefix("http://") {
      normalized = "https://" + raw.dropFirst(7)
    } else {
      normalized = raw
    }
    guard let url = URL(string: normalized), url.scheme?.lowercased() == "https",
      url.host != nil, url.user == nil, url.password == nil else {
      throw HairPhotoUploadError.invalidSignResponse("\(label)格式无效。")
    }
    return url
  }
}
