import AVFoundation
import UIKit

// Local prototype data is isolated here so a network-backed generator can replace it later.
enum HairFunction: String, Codable, CaseIterable {
  case style, bangs, volume, color, compare, card
  var title: String {
    switch self {
    case .style: return "换发型"
    case .bangs: return "刘海"
    case .volume: return "长头发"
    case .color: return "发色"
    case .compare: return "对比"
    case .card: return "发型卡"
    }
  }
}
enum WorkFormat: String, Codable { case image, video, comparison, card }
struct InputPhoto: Codable, Identifiable {
  var id: String
  var asset: String?
  var file: String?
  var used: Date = Date()
  var image: UIImage? {
    if let asset { return UIImage(named: asset) }
    if let file {
      return UIImage(contentsOfFile: HairStore.directory.appendingPathComponent(file).path)
    }
    return nil
  }
}
struct HairMark: Codable, Identifiable {
  var id = UUID()
  var x: CGFloat
  var y: CGFloat
  var text: String
}
struct HairCommunicationCard: Codable {
  var name: String
  var imageName: String
  var points: String
  var notes: String
  var dye = "待定"
  var perm = "待定"
  var color = "保留原色"
  var marks: [HairMark]
}
struct HairWork: Codable, Identifiable {
  var id = UUID()
  var title: String
  var function: HairFunction
  var format: WorkFormat
  var styleID: Int
  var imageName: String
  var original: InputPhoto?
  var rootPhotoID: String?
  var option = 0
  var color = 0
  var motion = 0
  var created = Date()
  var card: HairCommunicationCard?
  var comparisonIDs: [UUID] = []
  var isDemo = true
  var videoFile: String?
  var videoTemplate: HairVideoTemplate?
}
final class CreationDraft {
  var style: HairStyle
  var function: HairFunction
  var option = 0
  var color = 0
  var motion = 0
  var photo: InputPhoto?
  var video = false
  var videoTemplate: HairVideoTemplate?
  var sourceResult: HairWork?
  var inherited = false
  init(style: HairStyle, function: HairFunction = .style) {
    self.style = style
    self.function = function
  }
  var title: String {
    switch function {
    case .bangs: return ["八字刘海", "空气刘海", "侧分刘海", "无刘海"][option]
    case .volume: return ["轻度延长", "深度延长"][option]
    case .color: return HairStore.colors[color] + "发色"
    default: return style.id == 3 ? "轻盈短发" : style.title
    }
  }
  func snapshot() -> CreationDraft {
    let copy = CreationDraft(style: style, function: function)
    copy.restore(from: self)
    return copy
  }
  func restore(from saved: CreationDraft) {
    style = saved.style
    function = saved.function
    option = saved.option
    color = saved.color
    motion = saved.motion
    photo = saved.photo
    video = saved.video
    videoTemplate = saved.videoTemplate
    sourceResult = saved.sourceResult
    inherited = saved.inherited
  }
}
enum DemoOutcome: String, CaseIterable {
  case success = "成功"
  case failure = "明确失败"
  case unknown = "提交结果待核查"
}
struct HairTask: Identifiable {
  let id: UUID
  let draft: CreationDraft
  var status: DemoOutcome?
  var workID: UUID?
  var requestID: String?
  var statusMessage: String?
  var needsMembership = false
}
final class HairStore {
  static let shared = HairStore()
  static let colors = ["保留原色", "自然黑", "栗棕", "深棕", "冷茶棕", "焦糖棕"]
  static let colorAssets = [
    "design_02bbe", "design_e0239", "design_e82be", "design_75b21", "design_041b9", "design_0e73b",
  ]
  static let motions = ["自然微笑", "轻转头", "发丝微动"]
  static let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    .appendingPathComponent("HairPrototype", isDirectory: true)
  private(set) var photos: [InputPhoto] = []
  private(set) var works: [HairWork] = []
  private(set) var tasks: [HairTask] = []
  var drafts: [String: CreationDraft] = [:]
  var nextOutcome: DemoOutcome = .success
  var saveShouldFail = false
  var analysisShouldFail = false
  var entitled = true
  private var cardCache: [UUID: HairCommunicationCard] = [:]
  private var activeRemoteRequests: Set<UUID> = []
  var analysisCache: [String: HairComparisonAnalysis] = [:]
  private struct Archive: Codable {
    var photos: [InputPhoto]
    var works: [HairWork]
  }
  private init() {
    try? FileManager.default.createDirectory(at: Self.directory, withIntermediateDirectories: true)
    if let data = try? Data(contentsOf: Self.directory.appendingPathComponent("archive.json")),
      let archive = try? JSONDecoder().decode(Archive.self, from: data)
    {
      photos = archive.photos
      works = archive.works
    }
    // Start with an honest empty library; the Settings demo fixture is opt-in.
  }
  func changed() {
    if let data = try? JSONEncoder().encode(Archive(photos: photos, works: works)) {
      try? data.write(to: Self.directory.appendingPathComponent("archive.json"), options: .atomic)
    }
    NotificationCenter.default.post(name: .hairDataChanged, object: nil)
  }
  func addPhoto(_ image: UIImage) throws -> InputPhoto {
    let id = UUID().uuidString
    let file = UUID().uuidString + ".jpg"
    guard let data = image.jpegData(compressionQuality: 0.92) else {
      throw CocoaError(.fileWriteUnknown)
    }
    try data.write(to: Self.directory.appendingPathComponent(file), options: .atomic)
    let photo = InputPhoto(id: id, file: file)
    photos.insert(photo, at: 0)
    changed()
    return photo
  }
  func usePhoto(_ photo: InputPhoto) {
    if let index = photos.firstIndex(where: { $0.id == photo.id }) {
      photos[index].used = Date()
      changed()
    }
  }
  func recentValidPhoto() -> InputPhoto? {
    photos.filter { $0.file != nil && $0.image != nil }
      .max { $0.used < $1.used }
  }
  func deletePhoto(_ id: String) {
    let removedFile = photos.first(where: { $0.id == id })?.file
    photos.removeAll { $0.id == id }
    for draft in drafts.values where draft.photo?.id == id { draft.photo = nil }
    // Keep source files referenced by existing works so hold-to-view-original still works.
    if let removedFile,
      !works.contains(where: { $0.original?.file == removedFile }),
      !tasks.contains(where: {
        $0.draft.photo?.file == removedFile || $0.draft.sourceResult?.original?.file == removedFile
      })
    {
      try? FileManager.default.removeItem(at: Self.directory.appendingPathComponent(removedFile))
    }
    changed()
  }
  func clearPhotoHistory() {
    let files = photos.compactMap(\.file)
    photos.removeAll()
    for draft in drafts.values { draft.photo = nil }
    // Submitted tasks and completed works still need their original image.
    let retainedFiles = Set(
      works.compactMap { $0.original?.file }
        + tasks.compactMap { $0.draft.photo?.file }
        + tasks.compactMap { $0.draft.sourceResult?.original?.file })
    for file in files where !retainedFiles.contains(file) {
      try? FileManager.default.removeItem(at: Self.directory.appendingPathComponent(file))
    }
    changed()
  }
  func draft(key: String, style: HairStyle, function: HairFunction = .style) -> CreationDraft {
    if let existing = drafts[key] { return existing }
    let draft = CreationDraft(style: style, function: function)
    drafts[key] = draft
    return draft
  }
  func resultDraft(for work: HairWork, video: Bool) -> CreationDraft {
    let key = "result-\(work.id)-\(video)"
    if let existing = drafts[key] { return existing }
    let style = HairStyle.catalog.first { $0.id == work.styleID } ?? HairStyle.samples[0]
    let draft = draft(key: key, style: style, function: video ? work.function : .color)
    draft.sourceResult = work
    draft.photo = work.original
    draft.option = work.option
    draft.color = work.color
    draft.motion = work.motion
    draft.inherited = true
    draft.video = video
    draft.videoTemplate = work.videoTemplate
    return draft
  }
  @discardableResult func submit(_ draft: CreationDraft, demoDelay: TimeInterval = 1.4) -> UUID {
    if let pending = tasks.first(where: {
      ($0.status == nil || $0.status == .unknown) && $0.workID == nil
        && $0.draft.style.id == draft.style.id
        && $0.draft.function == draft.function
        && $0.draft.option == draft.option
        && $0.draft.color == draft.color
        && $0.draft.motion == draft.motion
        && $0.draft.video == draft.video
        && $0.draft.videoTemplate?.id == draft.videoTemplate?.id
        && $0.draft.photo?.id == draft.photo?.id
        && $0.draft.sourceResult?.id == draft.sourceResult?.id
    }) {
      return pending.id
    }
    let task = HairTask(id: UUID(), draft: draft.snapshot())
    if let photo = draft.photo { usePhoto(photo) }
    tasks.insert(task, at: 0)
    changed()
    if draft.video {
      runVideoTask(task.id)
      return task.id
    }
    if !draft.video, draft.function != .compare, draft.function != .card {
      runRemoteTask(task.id)
      return task.id
    }
    let outcome = nextOutcome
    DispatchQueue.main.asyncAfter(deadline: .now() + demoDelay) { [weak self] in
      self?.finish(task.id, outcome: outcome)
    }
    return task.id
  }

  func resumeRemoteTask(_ id: UUID) {
    guard let task = tasks.first(where: { $0.id == id }), task.requestID != nil,
      task.workID == nil else { return }
    if task.draft.video { runVideoTask(id) }
    else { runRemoteTask(id) }
  }

  private func runVideoTask(_ id: UUID) {
    guard !activeRemoteRequests.contains(id),
      let task = tasks.first(where: { $0.id == id }), task.workID == nil else { return }
    activeRemoteRequests.insert(id)
    if let index = tasks.firstIndex(where: { $0.id == id }) {
      tasks[index].status = nil
      tasks[index].statusMessage = nil
      changed()
    }
    Task { @MainActor [weak self] in
      guard let self else { return }
      defer { self.activeRemoteRequests.remove(id) }
      do {
        let recordID: String
        if let existing = task.requestID {
          recordID = existing
        } else {
          recordID = try await HairCraftAPI.shared.createVideo(draft: task.draft)
          guard let index = self.tasks.firstIndex(where: { $0.id == id }) else { return }
          self.tasks[index].requestID = recordID
          self.changed()
        }
        let resultURL = try await HairCraftAPI.shared.waitForVideo(recordID: recordID)
        let (temporary, response) = try await URLSession.shared.download(from: resultURL)
        defer { try? FileManager.default.removeItem(at: temporary) }
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode),
          (try temporary.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0) > 0 else {
          throw HairCraftAPIError.invalidResponse
        }
        let filename = "generated-video-\(id.uuidString).mp4"
        try await HairVideoFile.storeDownload(at: temporary,
          to: Self.directory.appendingPathComponent(filename))
        guard let index = self.tasks.firstIndex(where: { $0.id == id }) else { return }
        let draft = task.draft
        let cover = draft.sourceResult?.imageName ?? draft.photo?.file ?? ""
        var work = HairWork(title: (draft.sourceResult?.title ?? draft.title) + " · " + (draft.videoTemplate?.name ?? "视频"),
          function: draft.function, format: .video, styleID: draft.style.id,
          imageName: cover, original: draft.sourceResult?.original ?? draft.photo,
          rootPhotoID: draft.sourceResult?.rootPhotoID ?? draft.photo?.id,
          option: draft.option, color: draft.color, motion: draft.motion)
        work.isDemo = false
        work.videoFile = filename
        work.videoTemplate = draft.videoTemplate
        self.works.insert(work, at: 0)
        self.tasks[index].status = .success
        self.tasks[index].workID = work.id
        self.changed()
      } catch {
        guard let index = self.tasks.firstIndex(where: { $0.id == id }) else { return }
        if case HairCraftAPIError.generationRejected = error {
          self.tasks[index].status = .failure
        } else {
          self.tasks[index].status = self.tasks[index].requestID == nil ? .failure : .unknown
        }
        self.tasks[index].statusMessage = error.localizedDescription
        self.changed()
      }
    }
  }

  private func runRemoteTask(_ id: UUID) {
    guard !activeRemoteRequests.contains(id),
      let task = tasks.first(where: { $0.id == id }),
      let photo = task.draft.photo else { return }
    activeRemoteRequests.insert(id)
    if let index = tasks.firstIndex(where: { $0.id == id }) {
      tasks[index].status = nil
      tasks[index].statusMessage = nil
      tasks[index].needsMembership = false
      changed()
    }
    Task { @MainActor [weak self] in
      guard let self else { return }
      defer { self.activeRemoteRequests.remove(id) }
      do {
        let requestID: String
        if let existing = self.tasks.first(where: { $0.id == id })?.requestID {
          requestID = existing
        } else {
          requestID = try await HairCraftAPI.shared.createImage(draft: task.draft, photo: photo)
            .requestID
          guard let index = self.tasks.firstIndex(where: { $0.id == id }) else { return }
          self.tasks[index].requestID = requestID
          self.changed()
        }
        let resultURL = try await HairCraftAPI.shared.waitForImage(requestID: requestID)
        let (data, response) = try await URLSession.shared.data(from: resultURL)
        guard let response = response as? HTTPURLResponse,
          (200..<300).contains(response.statusCode),
          let jpeg = UIImage(data: data)?.jpegData(compressionQuality: 0.94) else {
          throw HairCraftAPIError.invalidResponse
        }
        let filename = "generated-\(id.uuidString).jpg"
        try jpeg.write(to: Self.directory.appendingPathComponent(filename), options: .atomic)
        guard let index = self.tasks.firstIndex(where: { $0.id == id }) else { return }
        let draft = self.tasks[index].draft
        var work = HairWork(title: draft.title, function: draft.function, format: .image,
          styleID: draft.style.id, imageName: filename, original: draft.photo,
          rootPhotoID: draft.photo?.id, option: draft.option, color: draft.color,
          motion: draft.motion)
        work.isDemo = false
        self.works.insert(work, at: 0)
        self.tasks[index].status = .success
        self.tasks[index].workID = work.id
        self.changed()
      } catch {
        guard let index = self.tasks.firstIndex(where: { $0.id == id }) else { return }
        if case HairCraftAPIError.membershipRequired = error {
          self.tasks[index].status = .failure
          self.tasks[index].needsMembership = true
        } else if case HairCraftAPIError.generationRejected = error {
          self.tasks[index].status = .failure
        } else {
          self.tasks[index].status = self.tasks[index].requestID == nil ? .failure : .unknown
        }
        self.tasks[index].statusMessage = error.localizedDescription
        self.changed()
      }
    }
  }
  func finish(_ id: UUID, outcome: DemoOutcome) {
    guard let i = tasks.firstIndex(where: { $0.id == id }), tasks[i].workID == nil else { return }
    tasks[i].status = outcome
    if outcome == .success {
      let d = tasks[i].draft
      let image =
        d.sourceResult?.imageName ?? (d.function == .volume ? "design_7dbac" : d.style.imageName)
      let work = HairWork(
        title: d.title + (d.video ? " · " + Self.motions[d.motion] : ""), function: d.function,
        format: d.video ? .video : .image, styleID: d.style.id, imageName: image,
        original: d.sourceResult?.original ?? d.photo,
        rootPhotoID: d.sourceResult?.rootPhotoID ?? d.photo?.id, option: d.option, color: d.color,
        motion: d.motion)
      works.insert(work, at: 0)
      tasks[i].workID = work.id
    }
    changed()
  }
  func work(_ id: UUID) -> HairWork? { works.first { $0.id == id } }
  func deleteWorks(_ ids: Set<UUID>) {
    works.removeAll { ids.contains($0.id) }
    changed()
  }
  func addWork(_ work: HairWork) {
    works.insert(work, at: 0)
    changed()
  }
  func card(for work: HairWork) -> HairCommunicationCard {
    if let card = cardCache[work.id] ?? work.card { return card }
    let long = work.function == .volume
    let text =
      long
      ? ["刘海按个人习惯保留，不为留长额外剪短。", "两侧继续留长，修整时保留现有长度。", "发尾作为留长目标；只修整需处理的部分。"]
      : ["刘海保留侧分走向，边缘轻一些。", "两侧保留到下颌附近，轮廓自然衔接。", "发尾轻微内扣，避免剪得过齐过厚。"]
    return HairCommunicationCard(
      name: long ? "长头发 · 留长沟通" : work.title, imageName: work.imageName,
      points: long ? "保留现有长度，逐步留长，期间只做必要修整。" : "保留自然轮廓，重点沟通刘海、两侧与发尾。",
      notes: long ? "效果图是留长目标，不能通过剪发直接增加长度；修整前先确认可接受的修剪范围。" : "先确认可接受的最短长度；具体剪法结合发质、发量和日常打理习惯商量。",
      color: Self.colors[work.color],
      marks: zip(
        [CGPoint(x: 0.18, y: 0.22), CGPoint(x: 0.78, y: 0.5), CGPoint(x: 0.22, y: 0.72)], text
      ).map { HairMark(x: $0.0.x, y: $0.0.y, text: $0.1) })
  }
  func hasCachedCard(_ id: UUID) -> Bool {
    cardCache[id] != nil || works.first(where: { $0.id == id })?.card != nil
  }
  func cacheCard(_ card: HairCommunicationCard, for work: HairWork) {
    cardCache[work.id] = card
    if let index = works.firstIndex(where: { $0.id == work.id }) {
      works[index].card = card
      changed()
    }
  }
  func saveCard(_ card: HairCommunicationCard, source: HairWork) {
    cardCache[source.id] = card
    if let i = works.firstIndex(where: { $0.format == .card && $0.comparisonIDs == [source.id] }) {
      works[i].card = card
      works[i].title = card.name
    } else {
      var result = source
      result.id = UUID()
      result.format = .card
      result.function = .card
      result.card = card
      result.title = card.name
      result.comparisonIDs = [source.id]
      works.insert(result, at: 0)
    }
    changed()
  }
  func seedDemo() {
    let photo = InputPhoto(id: "demo-original", asset: "detailimgRectangle15")
    // Keep the fixture identities so annotations and saved cards survive a debug relaunch.
    let existing = works.filter { $0.rootPhotoID == photo.id && $0.format == .image }
    let kept = works.filter { $0.rootPhotoID != photo.id || $0.format == .card }
    // Order tall → short → tall → short so the shorter-column fill reads as a zigzag.
    let fixtures: [(style: HairStyle, function: HairFunction, title: String)] = [
      (HairStyle.catalog[0], .style, "锁骨层次"),
      (HairStyle.catalog[1], .style, "自然微卷"),
      (HairStyle.catalog[3], .bangs, "轻盈短发"),
      (HairStyle.catalog[2], .style, "自然微卷"),
      (HairStyle.catalog[4], .volume, "锁骨层次"),
      (HairStyle.catalog[5], .bangs, "自然微卷"),
    ]
    let demos = fixtures.enumerated().map { offset, item in
      var demo = offset < existing.count ? existing[offset] : HairWork(
        title: item.title, function: item.function, format: .image,
        styleID: item.style.id, imageName: item.style.imageName, original: photo,
        rootPhotoID: photo.id, created: Date().addingTimeInterval(TimeInterval(-offset)))
      demo.title = item.title
      demo.function = item.function
      demo.styleID = item.style.id
      demo.imageName = item.style.imageName
      demo.original = photo
      demo.rootPhotoID = photo.id
      return demo
    }
    works = demos + kept
    changed()
  }
}
extension Notification.Name { static let hairDataChanged = Notification.Name("hairDataChanged") }
