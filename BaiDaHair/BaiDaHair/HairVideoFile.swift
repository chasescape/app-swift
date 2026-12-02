import AVFoundation
import Foundation

enum HairVideoFileError: LocalizedError {
  case unplayable
  var errorDescription: String? {
    "视频已生成，但下载文件暂时无法播放，请重试查询。"
  }
}

enum HairVideoFile {
  /// URLSession downloads use .tmp names, which AVFoundation may reject even
  /// for valid MP4 bytes. Validate only after giving the file its real suffix.
  static func storeDownload(at temporary: URL, to destination: URL) async throws {
    try FileManager.default.moveItem(at: temporary, to: destination)
    var keepFile = false
    defer {
      if !keepFile { try? FileManager.default.removeItem(at: destination) }
    }
    guard try await AVURLAsset(url: destination).load(.isPlayable) else {
      throw HairVideoFileError.unplayable
    }
    keepFile = true
  }
}
