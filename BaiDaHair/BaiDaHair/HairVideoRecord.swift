import Foundation

/// A final task result, never a successful individual clip.
enum HairVideoRecordState: Equatable {
  case pending
  case completed(URL)
  case failed(String)

  static func matching(_ rows: [[String: Any]], recordID: String) throws -> Self? {
    guard let row = rows.first(where: {
      if let value = $0["recordId"] as? NSNumber { return value.stringValue == recordID }
      return $0["recordId"] as? String == recordID
    }) else { return nil }
    switch row["taskStatus"] as? String {
    case "ING": return .pending
    case "FAIL":
      let message = row["errorMsg"] as? String ?? ""
      return .failed(message.isEmpty ? "视频生成失败，请重试。" : message)
    case "SUCCESS":
      guard let text = row["videoUrl"] as? String, let url = secureVideoURL(text) else {
        throw CocoaError(.coderReadCorrupt)
      }
      return .completed(url)
    default: throw CocoaError(.coderReadCorrupt)
    }
  }

  private static func secureVideoURL(_ text: String) -> URL? {
    guard let original = URL(string: text), let host = original.host,
      original.user == nil, original.password == nil else { return nil }
    if original.scheme?.lowercased() == "https" { return original }
    // The generation service returns HTTP for this OSS host, whose identical
    // HTTPS object URL has been verified. Preserve path/query byte-for-byte;
    // never permit an HTTP download or upgrade arbitrary unverified hosts.
    guard original.scheme?.lowercased() == "http",
      host.lowercased() == "xmtool.oss-cn-shanghai.aliyuncs.com",
      original.port == nil,
      let separator = text.range(of: "://") else { return nil }
    return URL(string: "https" + text[separator.lowerBound...])
  }
}
