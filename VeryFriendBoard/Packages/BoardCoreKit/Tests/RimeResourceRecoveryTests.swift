@testable import BoardCoreKit
import XCTest

final class RimeResourceRecoveryTests: XCTestCase {
  func testRestoresMissingBuildWithoutOverwritingUserFiles() throws {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? fm.removeItem(at: root) }
    let source = root.appendingPathComponent("sandbox")
    let target = root.appendingPathComponent("shared")
    try fm.createDirectory(at: source.appendingPathComponent("build"), withIntermediateDirectories: true)
    try fm.createDirectory(at: source.appendingPathComponent("rime_ice.userdb"), withIntermediateDirectories: true)
    try Data("schema".utf8).write(to: source.appendingPathComponent("build/t9.schema.yaml"))
    try Data("prism".utf8).write(to: source.appendingPathComponent("build/t9.prism.bin"))
    try Data("old settings".utf8).write(to: source.appendingPathComponent("user.yaml"))
    try Data("stale database fragment".utf8).write(to: source.appendingPathComponent("rime_ice.userdb/000001.ldb"))

    XCTAssertEqual(try RimeResourceRecovery.restoreMissingFiles(from: source, to: target), 4)
    try Data("user settings".utf8).write(to: target.appendingPathComponent("user.yaml"))
    try fm.removeItem(at: target.appendingPathComponent("build/t9.prism.bin"))
    try fm.removeItem(at: target.appendingPathComponent("rime_ice.userdb/000001.ldb"))
    try Data("current database".utf8).write(to: target.appendingPathComponent("rime_ice.userdb/000002.ldb"))

    XCTAssertEqual(try RimeResourceRecovery.restoreMissingFiles(from: source, to: target), 1)
    XCTAssertEqual(try String(contentsOf: target.appendingPathComponent("user.yaml")), "user settings")
    XCTAssertEqual(try String(contentsOf: target.appendingPathComponent("build/t9.prism.bin")), "prism")
    XCTAssertFalse(fm.fileExists(atPath: target.appendingPathComponent("rime_ice.userdb/000001.ldb").path))
    XCTAssertEqual(try String(contentsOf: target.appendingPathComponent("rime_ice.userdb/000002.ldb")), "current database")
    XCTAssertEqual(try RimeResourceRecovery.restoreMissingFiles(from: source, to: target), 0)
  }

  func testMissingBackupDoesNotCreateAnEmptySharedDirectory() throws {
    let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let target = root.appendingPathComponent("shared")
    XCTAssertEqual(try RimeResourceRecovery.restoreMissingFiles(from: root.appendingPathComponent("absent"), to: target), 0)
    XCTAssertFalse(FileManager.default.fileExists(atPath: target.path))
  }
}
