import AVFoundation
import UIKit

/// A local, visibly labelled preview clip. No claim is made that an AI motion was generated.
enum HairDemoVideo {
  static func url(for work: HairWork) async throws -> URL {
    let url = HairStore.directory.appendingPathComponent("preview-\(work.id.uuidString).mp4")
    if FileManager.default.fileExists(atPath: url.path) { return url }
    guard let image = hairImageResource(work.imageName)?.cgImage else {
      throw CocoaError(.fileReadCorruptFile)
    }
    let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
    let width = 540
    let height = 720
    let input = AVAssetWriterInput(
      mediaType: .video,
      outputSettings: [
        AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: width, AVVideoHeightKey: height,
      ])
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(
      assetWriterInput: input,
      sourcePixelBufferAttributes: [
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
        kCVPixelBufferWidthKey as String: width, kCVPixelBufferHeightKey as String: height,
        kCVPixelBufferCGImageCompatibilityKey as String: true,
        kCVPixelBufferCGBitmapContextCompatibilityKey as String: true,
      ])
    writer.add(input)
    guard writer.startWriting() else { throw writer.error ?? CocoaError(.fileWriteUnknown) }
    writer.startSession(atSourceTime: .zero)
    do {
      for frame in 0..<60 {
        while !input.isReadyForMoreMediaData {
          guard writer.status == .writing else {
            throw writer.error ?? CocoaError(.fileWriteUnknown)
          }
          try await Task.sleep(nanoseconds: 5_000_000)
        }
        var optional: CVPixelBuffer?
        guard let pool = adaptor.pixelBufferPool,
          CVPixelBufferPoolCreatePixelBuffer(nil, pool, &optional) == kCVReturnSuccess,
          let pixel = optional
        else { throw CocoaError(.fileWriteUnknown) }
        CVPixelBufferLockBaseAddress(pixel, [])
        guard
          let context = CGContext(
            data: CVPixelBufferGetBaseAddress(pixel), width: width, height: height,
            bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(pixel),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)
        else {
          CVPixelBufferUnlockBaseAddress(pixel, [])
          throw CocoaError(.fileWriteUnknown)
        }
        let scale =
          max(CGFloat(width) / CGFloat(image.width), CGFloat(height) / CGFloat(image.height))
          * (1 + 0.035 * CGFloat(frame) / 60)
        let w = CGFloat(image.width) * scale
        let h = CGFloat(image.height) * scale
        context.draw(
          image,
          in: CGRect(x: (CGFloat(width) - w) / 2, y: (CGFloat(height) - h) / 2, width: w, height: h)
        )
        CVPixelBufferUnlockBaseAddress(pixel, [])
        guard
          adaptor.append(pixel, withPresentationTime: CMTime(value: Int64(frame), timescale: 20))
        else { throw writer.error ?? CocoaError(.fileWriteUnknown) }
      }
      input.markAsFinished()
      await writer.finishWriting()
      guard writer.status == .completed else { throw writer.error ?? CocoaError(.fileWriteUnknown) }
      return url
    } catch {
      writer.cancelWriting()
      try? FileManager.default.removeItem(at: url)
      throw error
    }
  }
}
