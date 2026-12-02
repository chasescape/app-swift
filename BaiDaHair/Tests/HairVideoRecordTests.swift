import Foundation

@main
struct HairVideoRecordTests {
  static func check(_ value: Bool) { assert(value) }
  static func main() throws {
    let rows: [[String: Any]] = [
      ["recordId": 12, "taskStatus": "SUCCESS", "videoUrl": "https://example.com/other.mp4"],
      ["recordId": 34, "taskStatus": "ING", "gorkStatus": "SUCCESS",
       "clips": [["taskStatus": "SUCCESS", "videoUrl": "https://example.com/clip.mp4"]]]
    ]
    check(try HairVideoRecordState.matching(rows, recordID: "34") == .pending)
    check(try HairVideoRecordState.matching(rows, recordID: "99") == nil)
    check(try HairVideoRecordState.matching([
      ["recordId": "34", "taskStatus": "SUCCESS", "videoUrl": "https://example.com/final.mp4"]
    ], recordID: "34") == .completed(URL(string: "https://example.com/final.mp4")!))
    check(try HairVideoRecordState.matching([
      ["recordId": 34, "taskStatus": "FAIL", "errorMsg": "失败原因"]
    ], recordID: "34") == .failed("失败原因"))
    let ossPath = "xmtool.oss-cn-shanghai.aliyuncs.com/video/grok/result/clip.mp4?token=a%2Bb&n=1"
    check(try HairVideoRecordState.matching([
      ["recordId": 86, "taskStatus": "SUCCESS", "videoUrl": "http://" + ossPath]
    ], recordID: "86") == .completed(URL(string: "https://" + ossPath)!))
    for row: [String: Any] in [
      ["recordId": 34, "taskStatus": "SUCCESS"],
      ["recordId": 34, "taskStatus": "SUCCESS", "videoUrl": "http://example.com/video.mp4"],
      ["recordId": 34, "taskStatus": "SUCCESS", "videoUrl": "http://xmtool.oss-cn-shanghai.aliyuncs.com.evil.example/video.mp4"],
      ["recordId": 34, "taskStatus": "SUCCESS", "videoUrl": "http://xmtool.oss-cn-shanghai.aliyuncs.com:80/video.mp4"],
      ["recordId": 34, "taskStatus": "SUCCESS", "videoUrl": "https://user:password@example.com/video.mp4"],
      ["recordId": 34, "taskStatus": "UNKNOWN"]
    ] {
      do {
        _ = try HairVideoRecordState.matching([row], recordID: "34")
        fatalError("Invalid task response must not be accepted")
      } catch {}
    }
    print("HairVideoRecordTests: passed")
  }
}
