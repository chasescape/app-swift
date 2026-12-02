import UIKit

final class HairProgressViewModel {
  let taskID: UUID

  init(taskID: UUID) { self.taskID = taskID }

  var task: HairTask? { HairStore.shared.tasks.first { $0.id == taskID } }
  var completedWork: HairWork? {
    guard let id = task?.workID else { return nil }
    return HairStore.shared.work(id)
  }

  var isVideo: Bool { task?.draft.video == true }

  var illustrationName: String {
    guard let task else { return "generationRunning" }
    return task.status == .failure ? "generationFailed"
      : task.draft.video ? "generationVideoRunning" : "generationRunning"
  }

  var heading: String {
    guard let task else { return "" }
    if task.status == .failure { return "制作暂未完成..." }
    if task.status == .unknown { return "正在确认制作状态..." }
    return task.draft.video ? "正在为您制作新造型视频..." : "正在为您生成新发型..."
  }

  var subtitle: String {
    guard let task else { return "" }
    if task.status == .failure {
      if task.draft.video { return task.statusMessage ?? "已保留您的图片和动作选择" }
      return "已自动保留您刚才上传的照片和选择"
    }
    if task.status == .unknown {
      return task.statusMessage ?? "请勿重复提交，查询后继续"
    }
    return "魔法生效中，请稍候..."
  }

  var canRetry: Bool { task?.status == .failure || task?.status == .unknown }
  var retryTitle: String {
    return task?.status == .unknown ? "查询状态" : "重新尝试"
  }
}

final class HairResultViewModel {
  let work: HairWork

  init(work: HairWork) { self.work = work }

  var resultImage: UIImage? { hairImageResource(work.imageName) }

  func draft(video: Bool) -> CreationDraft {
    HairStore.shared.resultDraft(for: work, video: video)
  }

  func videoURL() async throws -> URL {
    guard let file = work.videoFile else { throw CocoaError(.fileNoSuchFile) }
    let url = HairStore.directory.appendingPathComponent(file)
    guard FileManager.default.fileExists(atPath: url.path) else {
      throw CocoaError(.fileNoSuchFile)
    }
    return url
  }
}
