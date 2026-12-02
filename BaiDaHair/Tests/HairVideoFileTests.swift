import AVFoundation
import Foundation

@main
struct HairVideoFileTests {
  static func main() async throws {
    guard CommandLine.arguments.count == 2 else {
      fatalError("Pass an existing valid MP4 fixture path")
    }
    let files = FileManager.default
    let directory = files.temporaryDirectory.appendingPathComponent("HairVideoFileTests-" + UUID().uuidString)
    try files.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? files.removeItem(at: directory) }
    let temporary = directory.appendingPathComponent("download.tmp")
    let destination = directory.appendingPathComponent("video.mp4")
    try files.copyItem(at: URL(fileURLWithPath: CommandLine.arguments[1]), to: temporary)
    try await HairVideoFile.storeDownload(at: temporary, to: destination)
    assert(files.fileExists(atPath: destination.path))
    assert(!files.fileExists(atPath: temporary.path))
    let playable = try await AVURLAsset(url: destination).load(.isPlayable)
    assert(playable)

    let invalid = directory.appendingPathComponent("invalid.tmp")
    let invalidOutput = directory.appendingPathComponent("invalid.mp4")
    try Data("not a video".utf8).write(to: invalid)
    do {
      try await HairVideoFile.storeDownload(at: invalid, to: invalidOutput)
      fatalError("Invalid video must be rejected")
    } catch {}
    assert(!files.fileExists(atPath: invalidOutput.path))

    let retry = directory.appendingPathComponent("retry.tmp")
    try files.copyItem(at: destination, to: retry)
    let originalSize = try destination.resourceValues(forKeys: [.fileSizeKey]).fileSize
    do {
      try await HairVideoFile.storeDownload(at: retry, to: destination)
      fatalError("Existing videos must not be overwritten")
    } catch {}
    assert(files.fileExists(atPath: retry.path))
    let retainedSize = try destination.resourceValues(forKeys: [.fileSizeKey]).fileSize
    assert(originalSize == retainedSize)
    print("HairVideoFileTests: passed")
  }
}
