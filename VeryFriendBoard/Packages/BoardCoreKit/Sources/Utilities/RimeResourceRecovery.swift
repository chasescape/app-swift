import Foundation

/// 补回丢失的输入资源，不覆盖共享容器里的配置和用户词典。
public enum RimeResourceRecovery {
  @discardableResult
  public static func restoreMissingFiles(from source: URL, to destination: URL) throws -> Int {
    let fm = FileManager.default
    guard fm.fileExists(atPath: source.path) else { return 0 }
    try fm.createDirectory(at: destination, withIntermediateDirectories: true)

    var restored = 0
    for item in try fm.contentsOfDirectory(at: source, includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey]) {
      let values = try item.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
      guard values.isSymbolicLink != true else { continue }
      let target = destination.appendingPathComponent(item.lastPathComponent)
      let exists = fm.fileExists(atPath: target.path)

      if values.isDirectory == true {
        // LevelDB 目录必须作为整体保留，不能混入旧备份中的数据库片段。
        if exists, item.pathExtension == "userdb" { continue }
        restored += try restoreMissingFiles(from: item, to: target)
      } else if !exists {
        try fm.copyItem(at: item, to: target)
        restored += 1
      }
    }
    return restored
  }
}
