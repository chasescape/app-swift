//
//  RimeContext.swift
//
//
//  Created by morse on 2023/6/30.
//

import Combine
import Foundation
import BoardCoreKit
import OSLog
import BoardRimeKit

/// RIME 运行时上下文
public class RimeContext {
  /// 最大候选词数量
  public private(set) lazy var maximumNumberOfCandidateWords: Int = 100

  /// 是否使用 IRimeContext 中分页信息
  public private(set) lazy var useContextPaging = false

  /// rime 输入方案列表
  public private(set) lazy var schemas: [BoarRimeTargetSchema] = UserDefaults.hamster.schemas {
    didSet {
      UserDefaults.hamster.schemas = self.schemas
    }
  }

  /// rime 用户选择方案列表
  public lazy var selectSchemas: [BoarRimeTargetSchema] = UserDefaults.hamster.selectSchemas {
    didSet {
      UserDefaults.hamster.selectSchemas = self.selectSchemas.sorted()
    }
  }

  /// 当前输入方案
  public lazy var currentSchema: BoarRimeTargetSchema? = UserDefaults.hamster.currentSchema {
    didSet {
      // 注意：如果没有完全访问权限，UserDefaults.hamster 会保存失败
      UserDefaults.hamster.currentSchema = currentSchema
    }
  }

  /// 上次使用输入方案
  public lazy var latestSchema: BoarRimeTargetSchema? = UserDefaults.hamster.latestSchema {
    didSet {
      UserDefaults.hamster.currentSchema = currentSchema
    }
  }

  /// 用户输入键值
  public var userInputKey: String = "" {
    didSet {
      userInputKeySubject.send(userInputKey)
    }
  }

  private let userInputKeySubject = PassthroughSubject<String, Never>()
  public var userInputKeyPublished: AnyPublisher<String, Never> {
    userInputKeySubject.eraseToAnyPublisher()
  }

  /// 待上屏文字
  public private(set) lazy var commitText: String = ""

  /// T9拼音，将用户T9拼音输入还原为正常的拼音
  @MainActor
  public var t9UserInputKey: String {
    var preview = rimeContext?.composition.preedit ?? ""
    if let highlightIndex = rimeContext?.menu.highlightedCandidateIndex,
       let candidates = rimeContext?.menu.candidates,
       highlightIndex < candidates.count
    {
      let candidate = candidates[Int(highlightIndex)]
      preview = preview.t9pinyinToPinyin(comment: candidate.comment ?? "")
    }
    return preview.replaceT9pinyin
  }

  /// rime option 选项对应的值的缓存
  private var optionValueCache: [String: [Bool: String]] = [:]

  /// 用户选择的候选拼音
  /// 注意：只保存最近一次选择的拼音和拼音开始位置及长度
  public lazy var selectCandidatePinyin: (String, Int, Int)? = nil

  /// 字母模式
  @MainActor
  public lazy var asciiMode: Bool = false

  /// 候选字
  @MainActor @Published
  public var suggestions: [CandidateSuggestion] = []

  @MainActor @Published
  public var rimeContext: IRimeContext? = nil

  /// rime option
  @MainActor @Published
  public var optionState: String? = nil

  /// 划动分页模式下，当前页码，从 0 开始
  public lazy var pageIndex: Int = 0

  /// 根据页码计算首个候选文字索引
  public var candidateIndex: Int {
    pageIndex * maximumNumberOfCandidateWords
  }

  /// switcher hotkeys
  /// 默认值为 F4，但 RIME 重新部署时会根据当前配置加载此值
  public lazy var hotKeys = UserDefaults.hamster.hotKeys {
    didSet {
      UserDefaults.hamster.hotKeys = hotKeys
    }
  }

  public init() {}

  func setMaximumNumberOfCandidateWords(_ count: Int) {
    self.maximumNumberOfCandidateWords = count
  }

  func setUseContextPaging(_ state: Bool) {
    self.useContextPaging = state
  }
}

// MARK: methods

public extension RimeContext {
  /// RIME Context 状态重置
  @MainActor
  func reset() {
    self.pageIndex = 0
    self.userInputKey = ""
    self.selectCandidatePinyin = nil
    self.suggestions.removeAll(keepingCapacity: false)
    BoardRime.shared.cleanComposition()
  }

  func resetCommitText() {
    self.commitText = ""
  }

  /// 选择输入方案后重置当前输入方案
  /// 注意：仅限内部调用
  private func resetCurrentSchema() {
    // 默认当前方案为输入方案中的第一个输入方案
    // 注意：当前方案可能为空，所以不能用 contains() 判断
    let firstInputSchema = selectSchemas.first { self.currentSchema == $0 }
    if firstInputSchema == nil, !selectSchemas.isEmpty {
      self.currentSchema = selectSchemas[0]
    }
    Logger.statistics.debug("current schema: \(self.currentSchema?.schemaId ?? "") \(self.currentSchema?.schemaName ?? "")")
  }

  /// 选择输入方案后重置
  /// 注意：仅限内部调用
  private func resetLatestSchema() {
    // 默认最近一个输入方案为方案输入列表中的第二位
    let schemas = selectSchemas
      .filter { $0.schemaId != self.currentSchema?.schemaId }

    if self.latestSchema == nil, !schemas.isEmpty {
      self.latestSchema = schemas[0]
    } else if let latestSchema = self.latestSchema, !schemas.contains(latestSchema) {
      self.latestSchema = schemas.isEmpty ? nil : schemas[0]
    }
    Logger.statistics.debug("latest schema: \(self.latestSchema?.schemaId ?? "") \(self.latestSchema?.schemaName ?? "")")
  }

  func appendSelectSchema(_ schema: BoarRimeTargetSchema) {
    self.selectSchemas.append(schema)
    self.selectSchemas.sort()
    resetCurrentSchema()
    resetLatestSchema()
  }

  func removeSelectSchema(_ schema: BoarRimeTargetSchema) {
    self.selectSchemas.removeAll(where: { $0 == schema })
    self.selectSchemas.sort()
    resetCurrentSchema()
    resetLatestSchema()
  }

  func setCurrentSchema(_ schema: BoarRimeTargetSchema?) {
    self.latestSchema = self.currentSchema
    self.currentSchema = schema
  }

  @MainActor
  func setAsciiMode(_ model: Bool) {
    self.asciiMode = model
  }

  /// RIME 启动
  /// 注意：仅用于键盘扩展调用
  func start(hasFullAccess: Bool) async {
    BoardRime.shared.setNotificationDelegate(self)

    // 启动
    BoardRime.shared.start(BoardRime.createTraits(
      sharedSupportDir: FileManager.appGroupSharedSupportDirectoryURL.path,
      userDataDir: hasFullAccess ? FileManager.appGroupUserDataDirectoryURL.path : FileManager.sandboxUserDataDirectory.path
    ))

    // 设置初始输入方案
    setupRimeInputSchema()

    // 中英状态同步
    await setAsciiMode(BoardRime.shared.isAsciiMode())
  }

  /// RIME 关闭
  /// 注意：仅用于键盘扩展调用
  func shutdown() {
    BoardRime.shared.shutdown()
  }

  /// RIME 部署
  /// 注意：仅可用于主 App 调用
  public func deployment(configuration: inout HReqeustterConfiguration) throws {
    // 如果开启 iCloud，则先将 iCloud 下文件增量复制到 Sandbox
    if let enableAppleCloud = configuration.general?.enableAppleCloud, enableAppleCloud == true {
      let regex = configuration.general?.regexOnCopyFile ?? []
      do {
        try FileManager.copyAppleCloudSharedSupportDirectoryToSandbox(regex)
        try FileManager.copyAppleCloudUserDataDirectoryToSandbox(regex)
      } catch {
        Logger.statistics.error("RIME deploy error \(error.localizedDescription)")
        throw error
      }
    }

    // 判断是否需要覆盖键盘词库文件，如果为否，则先copy键盘词库文件至应用目录
    if let overrideDictFiles = configuration.rime?.overrideDictFiles, overrideDictFiles == false {
      let regex = configuration.rime?.regexOnOverrideDictFiles ?? []
      do {
        try FileManager.copyAppGroupUserDict(regex)
      } catch {
        Logger.statistics.error("RIME deploy error \(error.localizedDescription)")
        throw error
      }
    }

    // 检测文件目录是否存在不存在，新建
    try FileManager.createDirectory(override: false, dst: FileManager.sandboxSharedSupportDirectory)
    try FileManager.createDirectory(override: false, dst: FileManager.sandboxUserDataDirectory)

    if !isRunning {
      BoardRime.shared.start(BoardRime.createTraits(
        sharedSupportDir: FileManager.sandboxSharedSupportDirectory.path,
        userDataDir: FileManager.sandboxUserDataDirectory.path
      ), maintenance: true, fullCheck: true)
    }
    // 此 API 根据用户配置的 scheme_list 参数获取列表，当方案不提供 schema_list 参数时，获取为空
    var schemas = BoardRime.shared.getSchemas().sorted()
    if schemas.isEmpty {
      // 检测 default.custom.yaml 文件是否存在，后面解析 schema_list 需要存在此文件
      let defaultCustomFilePath = FileManager.sandboxUserDataDefaultCustomYaml.path
      var createDefaultCustomFileHandle = false
      if !FileManager.default.fileExists(atPath: defaultCustomFilePath) {
        let handled = FileManager.default.createFile(atPath: defaultCustomFilePath, contents: nil)
        Logger.statistics.debug("create file \(defaultCustomFilePath), handled: \(handled)")
        createDefaultCustomFileHandle = handled
      }

      // 此 API 可获取全部方案列表，不经过 schema_list 参数
      schemas = BoardRime.shared.getAvailableRimeSchemas().sorted()
      // 只有新建 default.custom.yaml 文件才会写 schema_list 参数，方案如果已存在则不写，因为复写文件会导致文件中的注释信息丢失。
      if createDefaultCustomFileHandle {
        let result = BoardRime.shared.selectRimeSchemas(schemas.map { $0.schemaId })
        if !result {
          Logger.statistics.warning("rime set select rime schemas false")
        } else {
          // 写完 schema_list 参数后需要重新编译方案词库文件
          BoardRime.shared.shutdown()
          BoardRime.shared.start(BoardRime.createTraits(
            sharedSupportDir: FileManager.sandboxSharedSupportDirectory.path,
            userDataDir: FileManager.sandboxUserDataDirectory.path
          ), maintenance: true, fullCheck: true)
        }
      }
    }

    // 提前在部署阶段加载 RimeSwitch hotKey, 此步骤放在键盘启动阶段会减慢启动速度
    // 加载Switcher切换键
    let hotKeys = BoardRime.shared.getHotkeys()
      .split(separator: ",")
      .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
    if !hotKeys.isEmpty {
      self.hotKeys = hotKeys
    }
    Logger.statistics.info("rime switcher hotkeys: \(hotKeys)")

    BoardRime.shared.shutdown()

    // 当用户选择输入方案如果不为空时，则取与输入方案列表的交集
    var selectSchemas = self.selectSchemas
    if !selectSchemas.isEmpty {
      // 取交集
      let intersection = Set(schemas).intersection(selectSchemas)
      if !intersection.isEmpty {
        selectSchemas = Array(intersection).sorted()
      } else {
        if !schemas.isEmpty {
          selectSchemas = [schemas[0]]
        }
      }
    } else {
      if !schemas.isEmpty {
        selectSchemas = [schemas[0]]
      }
    }

    self.schemas = schemas
    self.selectSchemas = selectSchemas
    resetCurrentSchema()
    resetLatestSchema()

    configuration = try HamsterConfigurationRepositories.shared.loadConfiguration()

    // 键盘重新同步文件标志
    UserDefaults.hamster.overrideRimeDirectory = true

    // 保存配置至 build/hamster.yaml
    // try? HamsterConfigurationRepositories.shared.saveToYAML(config: configuration, path: FileManager.hamsterConfigFileOnBuild)
//    try? HamsterConfigurationRepositories.shared.saveToJSON(
//      config: configuration,
//      path: FileManager.sandboxUserDataDirectory.appendingPathComponent("/build/hamster.json")
//    )
    try? HamsterConfigurationRepositories.shared.saveToPropertyList(
      config: configuration,
      path: FileManager.sandboxUserDataDirectory.appendingPathComponent(/* /build/hamster.plist */ "tYyMJkGLCZq2he5++fK14rqPlJCt7H31oFqXU0QFdao=".qr_decrypt())
    )

    // 将 Sandbox 目录下方案复制到AppGroup下
    try FileManager.syncSandboxSharedSupportDirectoryToAppGroup(override: true)
    try FileManager.syncSandboxUserDataDirectoryToAppGroup(override: true)
  }

  /// RIME 同步
  /// 注意：仅可用于主 App 调用
  func syncRime(configuration: HReqeustterConfiguration) throws {
    // 检测文件目录是否存在不存在，新建
    try FileManager.createDirectory(override: false, dst: FileManager.sandboxSharedSupportDirectory)
    try FileManager.createDirectory(override: false, dst: FileManager.sandboxUserDataDirectory)

    // 判断是否需要覆盖键盘词库文件，如果为否，则先copy键盘词库文件至应用目录
    if let overrideDictFiles = configuration.rime?.overrideDictFiles, overrideDictFiles == false {
      let regex = configuration.rime?.regexOnOverrideDictFiles ?? []
      do {
        try FileManager.copyAppGroupUserDict(regex)
      } catch {
        Logger.statistics.error("RIME deploy error \(error.localizedDescription)")
        throw error
      }
    }

    if !isRunning {
      BoardRime.shared.start(BoardRime.createTraits(
        sharedSupportDir: FileManager.sandboxSharedSupportDirectory.path,
        userDataDir: FileManager.sandboxUserDataDirectory.path
      ), maintenance: true, fullCheck: true)
    }
    let handled = BoardRime.shared.API().syncUserData()
    Logger.statistics.info("RIME sync userData handled: \(handled)")
    BoardRime.shared.shutdown()

    // 键盘重新同步文件标志
    UserDefaults.hamster.overrideRimeDirectory = true

    // 保存配置至 build/hamster.yaml
    // try? HamsterConfigurationRepositories.shared.saveToYAML(config: configuration, path: FileManager.hamsterConfigFileOnBuild)
//    try? HamsterConfigurationRepositories.shared.saveToJSON(
//      config: configuration,
//      path: FileManager.sandboxUserDataDirectory.appendingPathComponent("/build/hamster.json")
//    )
    try? HamsterConfigurationRepositories.shared.saveToPropertyList(
      config: configuration,
      path: FileManager.sandboxUserDataDirectory.appendingPathComponent(/* /build/hamster.plist */ "tYyMJkGLCZq2he5++fK14rqPlJCt7H31oFqXU0QFdao=".qr_decrypt())
    )

    // 将 Sandbox 目录下方案复制到AppGroup下
    try FileManager.syncSandboxSharedSupportDirectoryToAppGroup(override: true)
    try FileManager.syncSandboxUserDataDirectoryToAppGroup(override: true)
  }

  /// RIME 重置
  /// 注意：仅可用于主 App 调用
  func restRime() throws {
    // 重置输入方案目录
    do {
      try FileManager.initSandboxSharedSupportDirectory(override: true)
      try FileManager.initSandboxUserDataDirectory(override: true, unzip: true)
    } catch {
      Logger.statistics.error("rime init file directory error: \(error.localizedDescription)")
      throw error
    }

    BoardRime.shared.shutdown()
    BoardRime.shared.start(BoardRime.createTraits(
      sharedSupportDir: FileManager.sandboxSharedSupportDirectory.path,
      userDataDir: FileManager.sandboxUserDataDirectory.path
    ), maintenance: true, fullCheck: true)

    let schemas = BoardRime.shared.getSchemas().sorted()

    BoardRime.shared.shutdown()

    // 当用户选择输入方案如果不为空时，则取与输入方案列表的交集
    var selectSchemas = self.selectSchemas
    if !selectSchemas.isEmpty {
      // 取交集
      let intersection = Set(schemas).intersection(selectSchemas)
      if !intersection.isEmpty {
        selectSchemas = Array(intersection).sorted()
      } else {
        if !schemas.isEmpty {
          selectSchemas = [schemas[0]]
        }
      }
    } else {
      if !schemas.isEmpty {
        selectSchemas = [schemas[0]]
      }
    }

    /// 切换 Main 线程 修改 @MainActor 标记的属性值
    if !schemas.isEmpty {
      self.schemas = schemas
      self.selectSchemas = selectSchemas
      resetCurrentSchema()
      resetLatestSchema()
    }

    // 键盘重新同步文件标志
    UserDefaults.hamster.overrideRimeDirectory = true

    // 部署后将方案copy至AppGroup下供keyboard使用
    try FileManager.syncSandboxSharedSupportDirectoryToAppGroup(override: true)
    try FileManager.syncSandboxUserDataDirectoryToAppGroup(override: true)
  }

  var isRunning: Bool {
    BoardRime.shared.isRunning()
  }
}

// MARK: - RIME 引擎相关操作

public extension RimeContext {
  /// 设置用户输入方案
  func setupRimeInputSchema() {
    // 共享偏好被清空后，仍可从已经部署的方案中恢复中文输入。
    if schemas.isEmpty {
      schemas = BoardRime.shared.getSchemas().sorted()
    }
    let schema: BoarRimeTargetSchema
    if let currentSchema = currentSchema {
      schema = currentSchema
    } else {
      guard let currentSchema = selectSchemas.first
        ?? schemas.first(where: { $0.schemaId == "t9" })
        ?? schemas.first else {
        Logger.statistics.error("rime select schemas is empty.")
        return
      }
      schema = currentSchema
    }
    let handle = BoardRime.shared.setSchema(schema.schemaId)
    if handle {
      if self.currentSchema == nil { self.currentSchema = schema }
      if selectSchemas.isEmpty { selectSchemas = [schema] }
    }
    Logger.statistics.info("self.rimeEngine set schema: \(schema.schemaName), handle = \(handle)")
  }

  /// 切换最近一次输入方案
  @MainActor
  func switchLatestInputSchema() {
    let latestSchema: BoarRimeTargetSchema
    if let schema = self.latestSchema {
      latestSchema = schema
    } else {
      // 过滤掉当前输入方案，取第一个方案为上个方案
      let selectSchemas = selectSchemas.filter { $0.schemaId != self.currentSchema?.schemaId }
      guard selectSchemas.count > 0 else {
        Logger.statistics.error("rime select schemas count less than 1.")
        return
      }
      latestSchema = selectSchemas[0]
    }
    let handle = BoardRime.shared.setSchema(latestSchema.schemaId)
    Logger.statistics.info("self.rimeEngine set latest schema: \(latestSchema.schemaName), handle = \(handle)")
    if handle {
      self.latestSchema = self.currentSchema
      self.currentSchema = latestSchema
    }
    self.reset()
  }

  /// 触发 RIME 的 switcher
  @MainActor
  func switcher() {
    guard !hotKeys.isEmpty else { return }
    let hotkey = hotKeys[0] // 取第一个
    let hotKeyCode = RimeContext.hotKeyCodeMapping[hotkey, default: XK_F4]
    let hotKeyModifier = RimeContext.hotKeyCodeModifiersMapping[hotkey, default: Int32(0)]
    Logger.statistics.info("rimeSwitcher hotkey = \(hotkey), hotkeyCode = \(hotKeyCode), modifier = \(hotKeyModifier)")
    _ = BoardRime.shared.inputKeyCode(hotKeyCode, modifier: hotKeyModifier)
    syncContext()
  }

  /// 根据索引选择候选字
  @MainActor
  func selectCandidate(index: Int) {
    _ = BoardRime.shared.selectCandidate(index: index)
    syncContext()
  }

  // 同步中文简繁状态
  func syncTraditionalSimplifiedChineseMode(simplifiedModeKey: String) {
    // 获取运行时状态
    let simplifiedModeValue = BoardRime.shared.simplifiedChineseMode(key: simplifiedModeKey)

    // 获取文件中保存状态
    let value = BoardRime.shared.API().getCustomize("patch/\(simplifiedModeKey)") ?? ""
    if value.isEmpty {
      // 首次加载保存简繁状态
      let handled = BoardRime.shared.API().customize(simplifiedModeKey, stringValue: String(simplifiedModeValue))
      Logger.statistics.info("syncTraditionalSimplifiedChineseMode() first save. key: \(simplifiedModeKey), value: \(simplifiedModeValue), handled: \(handled)")
    } else {
//      let handled = Rime.shared.setSimplifiedChineseMode(key: simplifiedModeKey, value: (value as NSString).boolValue)
//      Logger.statistics.info("syncTraditionalSimplifiedChineseMode() set runtime state. key: \(simplifiedModeKey), value: \(value), handled: \(handled)")
    }
  }

  /// rime 中文简繁状态切换
  func switchTraditionalSimplifiedChinese(_ simplifiedModeKey: String) {
    let simplifiedModeValue = BoardRime.shared.simplifiedChineseMode(key: simplifiedModeKey)

    // 设置运行时状态
    BoardRime.shared.setSimplifiedChineseMode(key: simplifiedModeKey, value: !simplifiedModeValue)
    Logger.statistics.info("switchTraditionalSimplifiedChinese key: \(simplifiedModeKey), value: \(!simplifiedModeValue)")

    // 保存运行时状态
    let handled = BoardRime.shared.API().customize(simplifiedModeKey, stringValue: String(!simplifiedModeValue))
    Logger.statistics.info("switchTraditionalSimplifiedChinese save file state. key: \(simplifiedModeKey), value: \(!simplifiedModeValue), handled: \(handled)")
  }

  /// 中英切换
  @MainActor
  func switchEnglishChinese() {
    self.reset()
    self.asciiMode.toggle()
    BoardRime.shared.asciiMode(asciiMode)
  }
}

// MARK: implementation IRimeNotificationDelegate

extension RimeContext: IRimeNotificationDelegate {
  public func onDeployStart() {
    Logger.statistics.info("HamsterRimeNotification: onDeployStart")
  }

  public func onDeploySuccess() {
    Logger.statistics.info("HamsterRimeNotification: onDeploySuccess")
  }

  public func onDeployFailure() {
    Logger.statistics.info("HamsterRimeNotification: onDeployFailure")
  }

  @MainActor
  public func onChangeMode(_ option: String) {
    Logger.statistics.info("HamsterRimeNotification: onChangeMode, mode: \(option)")

    let optionState = !option.hasPrefix(/* ! */ "jXgE/3E6KEJTrDMRhtm+Hg==".qr_decrypt())
    let optionName = optionState ? option : String(option.dropFirst())

    if optionValueCache[optionName] == nil {
      optionValueCache[optionName] = [
        true: BoardRime.shared.getStateLabel(option: optionName, state: true, abbreviated: true),
        false: BoardRime.shared.getStateLabel(option: optionName, state: false, abbreviated: true),
      ]
    }

    // 中英模式
    if option.hasSuffix(/* ascii_mode */ "OPZJRvOvmedJ8AlDnKJDAQ==".qr_decrypt()) {
      self.setAsciiMode(optionState)
    }

    // 设置 rime option 对应的值
    self.optionState = optionValueCache[optionName]?[optionState]
  }

  @MainActor
  public func onLoadingSchema(_ loadSchema: String) {
    Logger.statistics.info("HamsterRimeNotification: onLoadingSchema, schema: \(loadSchema)")
    Task {
      let currentSchema = self.currentSchema
      let schemaID = loadSchema.split(separator: "/").map { String($0) }[0]
      guard !schemaID.isEmpty, currentSchema?.schemaId != schemaID else { return }
      // 从当前全部方案列表中获取
      guard let changeSchema = self.schemas.first(where: { $0.schemaId == schemaID }) else { return }
      self.setCurrentSchema(changeSchema)
      self.optionState = changeSchema.schemaName
      Logger.statistics.info("loading schema callback: currentSchema = \(changeSchema.schemaName), latestSchema = \(currentSchema?.schemaName)")
    }
  }
}

// MARK: - 文字输入处理

public extension RimeContext {
  /**
   RIME引擎尝试处理输入文字
   */
  @MainActor
  func tryHandleInputText(_ text: String) -> Bool {
    // 由rime处理全部符号
    let handled = BoardRime.shared.inputKey(text)

    // 处理失败则返回 inputText
    guard handled else { return false }

    self.syncContext()

    return true
  }

  @MainActor
  func tryHandleReplaceInputTexts(_ text: String, startPos: Int, count: Int) -> Bool {
    guard BoardRime.shared.replaceInputKeys(text, startPos: startPos, count: count) else { return false }
    self.selectCandidatePinyin = (text, startPos, count)
    self.syncContext()
    return true
  }

  func getInputKeys() -> String {
    BoardRime.shared.getInputKeys()
  }

  /**
   RIME引擎尝试处理输入编码
   */
  @MainActor
  func tryHandleInputCode(_ code: Int32, modifier: Int32 = 0) -> Bool {
    // 由rime处理全部符号
    let handled = BoardRime.shared.inputKeyCode(code, modifier: modifier)
    // 处理失败则返回 inputText
    guard handled else { return false }

    self.syncContext()

    return true
  }

  /// 同步context: 主要是获取当前引擎提供的候选文字, 同时更新rime published属性 userInputKey
  @MainActor
  func syncContext() {
    self.pageIndex = 0
    self.rimeContext = BoardRime.shared.context()
    let userInputText = rimeContext?.composition?.preedit ?? ""
    let commitText = BoardRime.shared.getCommitText()
    var candidates = [CandidateSuggestion]()
    if !useContextPaging {
      var highlightIndex = 0
      if let menu = rimeContext?.menu {
        highlightIndex = Int(menu.pageSize * menu.pageNo + menu.highlightedCandidateIndex)
      }
      candidates = self.candidateListLimit(index: candidateIndex, highlightIndex: highlightIndex, count: maximumNumberOfCandidateWords)
    }

    // Logger.statistics.debug("syncContext: userInputText = \(userInputText), commitText = \(commitText)")

    // 查看输入法状态
    let status = BoardRime.shared.status()

    // 注意：commitText 值的修改需要在修改 userInputKey 之前，
    // 因为 userInputKey 是 @Published，观测其值时会用到 commitText，所以如果 commitText 值修改滞后，会造成读取 commitText 不正确

    // 如果输入状态不是待组字阶段, 则重置输入法
    if !status.isComposing {
      self.commitText = commitText
      self.reset()
      return
    }

    // 注意赋值顺序
    self.userInputKey = userInputText
    self.commitText = commitText
    self.suggestions = candidates
  }

  /// 分页：下一页
  @MainActor
  func nextPage() {
    self.pageIndex += 1
    var highlightIndex = 0
    if let menu = rimeContext?.menu {
      highlightIndex = Int(menu.pageSize * menu.pageNo + menu.highlightedCandidateIndex)
    }
    let candidates = self.candidateListLimit(index: candidateIndex, highlightIndex: highlightIndex, count: maximumNumberOfCandidateWords)
    if !candidates.isEmpty {
      self.suggestions.append(contentsOf: candidates)
    } else {
      self.pageIndex -= 1
    }
  }

  /// 获取候选列表
  func candidateListLimit(index: Int, highlightIndex: Int, count: Int) -> [CandidateSuggestion] {
    // TODO: 最大候选文字数量
    let candidates = BoardRime.shared.candidateListWithIndex(index: index, andCount: count)
    var result: [CandidateSuggestion] = []
    // 候选文字首个索引
    let candidateIndex = self.candidateIndex
    for (index, candidate) in candidates.enumerated() {
      let index = candidateIndex + index
      let suggestion = CandidateSuggestion(
        index: index,
        label: "\(index + 1)",
        text: candidate.text,
        title: candidate.text,
        isAutocomplete: index == highlightIndex,
        subtitle: candidate.comment
      )
      result.append(suggestion)
    }
    return result
  }

  @MainActor
  func deleteBackward() {
    _ = BoardRime.shared.inputKeyCode(XK_BackSpace)
    self.syncContext()
  }

  /// 删除用户输入，且不需要同步 RIME 上下文
  /// 注意：此方法是 T9 拼音用来做删除操作的
  @MainActor
  func deleteBackwardNotSync() {
    _ = BoardRime.shared.inputKeyCode(XK_BackSpace)
  }

  @MainActor
  func inputKeyNotSync(_ text: String) -> Bool {
    BoardRime.shared.inputKey(text)
  }

  @MainActor
  func getCaretPosition() -> Int {
    BoardRime.shared.getCaretPosition()
  }

  @MainActor
  func setCaretPosition(_ position: Int) {
    BoardRime.shared.setCaretPosition(position)
  }

  @MainActor
  func getContext() -> IRimeContext {
    BoardRime.shared.context()
  }
}

// MARK: - static properties

public extension RimeContext {
  /// switcher hotkeys 键值映射
  static let hotKeyCodeMapping = [
    /* f4 */ "YF3yE58qKxMhLWzqGs9p6g==".qr_decrypt(): XK_F4,
    /* control+grave */ "s0seY8rVA/oRyljESugSGQ==".qr_decrypt(): Int32(/* ` */ "Hg9bhV42OopSn2k0/wVtWg==".qr_decrypt().utf8.first!),
    /* control+shift+grave */ "DAGLSJSnrkpliyFvnhVGCWmIa2pqTyicQXgPyYU9iHI=".qr_decrypt(): Int32(/* ` */ "Hg9bhV42OopSn2k0/wVtWg==".qr_decrypt().utf8.first!),
  ]

  static let hotKeyCodeModifiersMapping = [
    /* f4 */ "YF3yE58qKxMhLWzqGs9p6g==".qr_decrypt(): Int32(0),
    /* control+grave */ "s0seY8rVA/oRyljESugSGQ==".qr_decrypt(): RimeModifier.kControlMask,
    /* control+shift+grave */ "DAGLSJSnrkpliyFvnhVGCWmIa2pqTyicQXgPyYU9iHI=".qr_decrypt(): RimeModifier.kControlMask | RimeModifier.kShiftMask,
  ]

  static let keyCodeMapping: [String: Int32] = [
    /* 0 */ "pyXyA560Z+sxeNb0qPwbOw==".qr_decrypt(): XK_0,
    /* 1 */ "k1Bv0rXMIFQAKCcfjNPuXw==".qr_decrypt(): XK_1,
    /* 2 */ "u9EMPPL6oMjAgHywAdC/EA==".qr_decrypt(): XK_2,
    /* 3 */ "JDvLpiNZ+rv2gT4mD+ESWg==".qr_decrypt(): XK_3,
    /* 4 */ "nEXzsWAArjLfgEOCtH3J/w==".qr_decrypt(): XK_4,
    /* 5 */ "cY8zKh3hqeaJhxioQKrhSg==".qr_decrypt(): XK_5,
    /* 6 */ "T7oPKP2GGrp0Q5TV5fydlg==".qr_decrypt(): XK_6,
    /* 7 */ "nqyIHzmFlyvcOw4L7X8N4A==".qr_decrypt(): XK_7,
    /* 8 */ "55iThXXKqMLsVujtq53Pjg==".qr_decrypt(): XK_8,
    /* 9 */ "cCDo1k+0mq/B9ZyRjHG35w==".qr_decrypt(): XK_9,

    /* A */ "hYKkcWkdoCZoQNswjHO1qg==".qr_decrypt(): XK_A,
    /* B */ "BJr8jQpIaWYBoUxxP0sgIg==".qr_decrypt(): XK_B,
    /* C */ "HMfXX+ilxboKfHWChfJyoQ==".qr_decrypt(): XK_C,
    /* D */ "hMSogwwrmyIzvcOyBAmsqg==".qr_decrypt(): XK_D,
    /* E */ "M/ds4ySqVsPVvnk6ydBE0w==".qr_decrypt(): XK_E,
    /* F */ "eUQ2ySZLSGPsBluNNJV8JA==".qr_decrypt(): XK_F,
    /* J */ "ezWhgwJd/biair6Id74OWQ==".qr_decrypt(): XK_J,
    /* H */ "K4HAUAJbF0ggN30BrkOMkA==".qr_decrypt(): XK_H,
    /* I */ "MNQ4Q4uaFrfwR/lWaXBtjw==".qr_decrypt(): XK_I,
    /* G */ "R7FCNQXl6/6RjThmztwR6g==".qr_decrypt(): XK_G,
    /* K */ "7MvMHd29Jj7w2UzqGYs1Ag==".qr_decrypt(): XK_K,
    /* L */ "E4fDTuo3vmnjGWaZHe4GPA==".qr_decrypt(): XK_L,
    /* M */ "cf5+HQD6S32Qs4t1zOk10A==".qr_decrypt(): XK_M,
    /* N */ "dhhkZZQHJVTi6jdwlyRcwQ==".qr_decrypt(): XK_N,
    /* O */ "KP7c/vsch53Ip+gWwJVJtQ==".qr_decrypt(): XK_O,
    /* P */ "/euwzG+aM3WLn41UnZtoAg==".qr_decrypt(): XK_P,
    /* Q */ "rX9VbhwLv7LSbL+eGSZN6Q==".qr_decrypt(): XK_Q,
    /* R */ "hKpX9wuxyjQVxzP3qyH9ng==".qr_decrypt(): XK_R,
    /* S */ "6QDU7oif0DRLTFPuvFONog==".qr_decrypt(): XK_S,
    /* T */ "BbYnOZGFY4dmLBl12oFbWQ==".qr_decrypt(): XK_T,
    /* U */ "osVvdMOhQE+r+p4C5TuNVA==".qr_decrypt(): XK_U,
    /* V */ "2MD7leTKVMKb3g8X8J5ovg==".qr_decrypt(): XK_V,
    /* W */ "Y4D+4WcZE5ZpOxBJ4k7fdw==".qr_decrypt(): XK_W,
    /* X */ "ypM0ykhjAweBpRYV67Kn9A==".qr_decrypt(): XK_X,
    /* Y */ "rbN+k9tUNQ/qByTnlbeMwA==".qr_decrypt(): XK_Y,
    /* Z */ "0l8lpQ7hE2w7JLrDRcnU6A==".qr_decrypt(): XK_Z,

    /* a */ "YSEjaADO9dFOk18ZTMVRWQ==".qr_decrypt(): XK_a,
    /* b */ "K7koMhZSIy4hSw3bUDA/jw==".qr_decrypt(): XK_b,
    /* c */ "cKhVtx//7yvtLGL5kG8BIQ==".qr_decrypt(): XK_c,
    /* d */ "EJ29jqnBgUlB0Z7hvkdQ8w==".qr_decrypt(): XK_d,
    /* e */ "FpUnRI9MBljKnNaXZe6RLQ==".qr_decrypt(): XK_e,
    /* f */ "ea/CMEP/Deyk1GzM0V8KDw==".qr_decrypt(): XK_f,
    /* j */ "rOsAGn4avbrHOzLVh50elQ==".qr_decrypt(): XK_j,
    /* h */ "DWkJxBU3Y/TyfTZMKQOK7w==".qr_decrypt(): XK_h,
    /* i */ "grzem+eqHWyoySoVR68dsg==".qr_decrypt(): XK_i,
    /* g */ "/3Z+K1wCa6q4buq072gADw==".qr_decrypt(): XK_g,
    /* k */ "FI+3dkRznXdjMIdIwaUppA==".qr_decrypt(): XK_k,
    /* l */ "kqaJ7TnjryJX3LZguSW30Q==".qr_decrypt(): XK_l,
    /* m */ "AmqZXjIi+AWi3ixVpD7F/A==".qr_decrypt(): XK_m,
    /* n */ "17XFHo73xMaEl3xtLUWYxA==".qr_decrypt(): XK_n,
    /* o */ "v9jOlt6W/0Fs1XIr+INS8A==".qr_decrypt(): XK_o,
    /* p */ "d+zwyrPhm8Nkb6FkIyXG8g==".qr_decrypt(): XK_p,
    /* q */ "MxU4yw2jL0nEaLX6A6EFDQ==".qr_decrypt(): XK_q,
    /* r */ "+1xO8PDzd3WVElwQharSQA==".qr_decrypt(): XK_r,
    /* s */ "lHCqydYvGnBXhGe5RJJuxw==".qr_decrypt(): XK_s,
    /* t */ "7A/R+LamW2Dw4s9hmP5k8w==".qr_decrypt(): XK_t,
    /* u */ "w7SSFqbzLRKG3LW9xBIAXw==".qr_decrypt(): XK_u,
    /* v */ "GDqicb0GRom8B/mO2P2Wjg==".qr_decrypt(): XK_v,
    /* w */ "Dm9FzfGWq1JveLCXnC0WNw==".qr_decrypt(): XK_w,
    /* x */ "r8lNUymY+dc34nCWim5gDA==".qr_decrypt(): XK_x,
    /* y */ "YUAR4aL670IFDldketp6Sg==".qr_decrypt(): XK_y,
    /* z */ "0hOYIH4wOZbLz3WWMCvNBQ==".qr_decrypt(): XK_z,

    /* f1 */ "NcXAf5BhULjbPmXXkR1x2w==".qr_decrypt(): XK_F1,
    /* F1 */ "X8vnNHATuO7LenikyXaD5A==".qr_decrypt(): XK_F1,
    /* f2 */ "ehMgtF5gaO32vEX5UR0CdQ==".qr_decrypt(): XK_F2,
    /* F2 */ "WDRQe6oNgwV0quVJG+xxPA==".qr_decrypt(): XK_F2,
    /* f3 */ "tX9xkHSr5bQsh/LSAjjDuQ==".qr_decrypt(): XK_F3,
    /* F3 */ "OXNTOIDQD+QRLAO2JLLKXA==".qr_decrypt(): XK_F3,
    /* f4 */ "YF3yE58qKxMhLWzqGs9p6g==".qr_decrypt(): XK_F4,
    /* F4 */ "yjGDKRydqRMrsW9x3O0h5w==".qr_decrypt(): XK_F4,
    /* f5 */ "0XWWLYNTCCKx9tfeHGk0bQ==".qr_decrypt(): XK_F5,
    /* F5 */ "ojBOXko+/Jec/RiyJLcx+g==".qr_decrypt(): XK_F5,
    /* f6 */ "UjK0cI429w2BL/pJzniBvw==".qr_decrypt(): XK_F6,
    /* F6 */ "CTiWbDMSroRS4I+XK2SKgw==".qr_decrypt(): XK_F6,
    /* f7 */ "S8kMSyP2nzA+nbdgi7JCOg==".qr_decrypt(): XK_F7,
    /* F7 */ "KryzouuLvb3cY590dXxoYQ==".qr_decrypt(): XK_F7,
    /* f8 */ "ZlXLkKfrqPmS7vGqUQoNUQ==".qr_decrypt(): XK_F8,
    /* F8 */ "wS0o7sR5Ajjn/NHKFmCE6A==".qr_decrypt(): XK_F8,
    /* f9 */ "5w55owGA6mXo0y01brrF+A==".qr_decrypt(): XK_F9,
    /* F9 */ "eTSGtN9CQlBwSWP0K9melQ==".qr_decrypt(): XK_F9,
    /* f10 */ "TiorriiUluKBoF6ikCb5Rg==".qr_decrypt(): XK_F10,
    /* F10 */ "Thy4WE2z/91JEJC5iliH0w==".qr_decrypt(): XK_F10,
    /* f11 */ "vQRnFnJw0MEYlLVRbgd68Q==".qr_decrypt(): XK_F11,
    /* F11 */ "X8f0MHILi3R0Krk9sjmE2A==".qr_decrypt(): XK_F11,
    /* f12 */ "XeqiXiQUHgufxgBOQLdDew==".qr_decrypt(): XK_F12,
    /* F12 */ "xrWlUkdaugLKceT6JRc/5w==".qr_decrypt(): XK_F12,
    /* f13 */ "05F3tHY0w8NiTq9m4D9r5w==".qr_decrypt(): XK_F13,
    /* F13 */ "qk7v5ERurQHLsA0OHZLiUw==".qr_decrypt(): XK_F13,
    /* f14 */ "3Lg5QbBW0NTbJLGMoyTp8Q==".qr_decrypt(): XK_F14,
    /* F14 */ "9mJ7c4RASFqnNNrXFGf3rA==".qr_decrypt(): XK_F14,

    /* home */ "TBoN5UP7SRcOGxjX0KAMJA==".qr_decrypt(): XK_Home,
    /* Home */ "5DwSQF32EC6CCm5USDDfNA==".qr_decrypt(): XK_Home,
    /* pageup */ "4EDJBA26NH6anUXxA6uNuQ==".qr_decrypt(): XK_Page_Up,
    /* page_up */ "6XE40lxeiRjCvLnCXveM/g==".qr_decrypt(): XK_Page_Up,
    /* pagedown */ "AuhCYTxhSmu44qbhEpwkEg==".qr_decrypt(): XK_Page_Down,
    /* page_down */ "AMwTGDTpUzts3rUYNAUeyQ==".qr_decrypt(): XK_Page_Down,
    /* begin */ "XJ8XAvOhM2mUaTqhvynskg==".qr_decrypt(): XK_Begin,
    /* Begin */ "g8EZnk4uNNpgLuXzNBnT2g==".qr_decrypt(): XK_Begin,
    /* end */ "9+4/xdwPdPiX2P6Hjf3T7Q==".qr_decrypt(): XK_End,
    /* End */ "SQtlVDI04t0r2dvoLOR+IQ==".qr_decrypt(): XK_End,
    /* left */ "HDsKOIc8C1eJIMXaFAsZsw==".qr_decrypt(): XK_Left,
    /* Left */ "p8fMQiVyv9PzILA5Zfvg/w==".qr_decrypt(): XK_Left,
    /* right */ "PVLoIZk0tyoLWBognsQwlQ==".qr_decrypt(): XK_Right,
    /* Right */ "5piLtD5UhFYOjGDtZWDE7Q==".qr_decrypt(): XK_Right,
    /* Prior */ "90DwV3FsmPtpq159g2zuWg==".qr_decrypt(): XK_Prior,
    /* prior */ "iBV3i2/T/u3p6vSShbI08g==".qr_decrypt(): XK_Prior,
    /* Next */ "B6y+0iLyN0ELtMEEl9vcUw==".qr_decrypt(): XK_Next,
    /* next */ "EirgbDhC+mWUbWqbLIeGfw==".qr_decrypt(): XK_Next,
    /* up */ "JhUJxkiLHEgXFP5dFuVuCA==".qr_decrypt(): XK_Up,
    /* Up */ "EzAqMCsmOvLyku23EtCd6Q==".qr_decrypt(): XK_Up,
    /* down */ "37Ieww7d6jCHJBiR6wAkdg==".qr_decrypt(): XK_Down,
    /* Down */ "2A7HkC5MWJEWREOzGrSuyw==".qr_decrypt(): XK_Down,
    /* tab */ "jnYzJVX1s86KBqr2SipkUA==".qr_decrypt(): XK_Tab,
    /* Tab */ "AOqv70chhKB9Qc93JoS2/A==".qr_decrypt(): XK_Tab,
    /* space */ "sUsOOFVCOYQKkTIHv/U3vg==".qr_decrypt(): XK_space,
    /* Space */ "RebkJL9gVPuG4t6gtF7reg==".qr_decrypt(): XK_space,
    /* return */ "sxezBxBeKemmyUyNZWjRBA==".qr_decrypt(): XK_Return,
    /* Return */ "0tO4+mcJyb1YZupvQ1wegQ==".qr_decrypt(): XK_Return,
    /* delete */ "ZacKnVMXdFnu9pLot0iKKQ==".qr_decrypt(): XK_Delete,
    /* Delete */ "s7qP0YGZdiMp/qYfeT8LDw==".qr_decrypt(): XK_Delete,
    /* backspace */ "+xAMD8q/1BTx/8uGgWCz9A==".qr_decrypt(): XK_BackSpace,
    /* Backspace */ "3S4rm3X9FlRpJwT1nZe4yA==".qr_decrypt(): XK_BackSpace,
    /* esc */ "nz8g3hRi9EiH2EMU1YiqHQ==".qr_decrypt(): XK_Escape,
    /* Esc */ "SQf9z6LsmzDviJJs4u5D1A==".qr_decrypt(): XK_Escape,
    /* ESC */ "utGSpTY6RXJonp07kuBnjQ==".qr_decrypt(): XK_Escape,
    /* shift_l */ "IiGonp1QNarjH7v/WqbJSA==".qr_decrypt(): XK_Shift_L,
    /* shift_r */ "+Arhd7XPvaAGoTF97f6wLw==".qr_decrypt(): XK_Shift_R,
    // "enter": XK_KP_Enter, // 小键盘的 enter 键
    /* minus */ "DDkcjy20YjoC3F0XqfaGLQ==".qr_decrypt(): XK_minus, // 减号 -
    /* - */ "mzDFA4AwSDUhqDl43wgoOg==".qr_decrypt(): XK_minus, // 减号 -
    /* equal */ "XPLMSmf0R/3eM3XarRGyJQ==".qr_decrypt(): XK_equal, // 等号 =
    /* = */ "7pItH6KT5yRcnyHxQ5SxTQ==".qr_decrypt(): XK_equal, // 等号 =
    /* comma */ "C7Yq2czFWHVSe/C5rnt5Dg==".qr_decrypt(): XK_comma, // 逗号 ,
    /* , */ "8gbfllaR03D8QjhG9oE10g==".qr_decrypt(): XK_comma, // 逗号 ,
    /* period */ "8YM1QeJ3KGc2w3sOYE7p7A==".qr_decrypt(): XK_period, // 句号 .
    /* . */ "ag6gFzpbWmzxL8CyQK7r6g==".qr_decrypt(): XK_period, // 句号 .
    /* semicolon */ "jp/DjFeZz/aNUul9/4YP7Q==".qr_decrypt(): XK_semicolon, // 分号 ;
    /* ; */ "MaYoXGgdxhPG+u+ZgYj2wQ==".qr_decrypt(): XK_semicolon,

    /* grave */ "7OiBWBNO8mSk/FbD17844g==".qr_decrypt(): XK_grave, // 反引号 backtick quotes
    /* ` */ "Hg9bhV42OopSn2k0/wVtWg==".qr_decrypt(): XK_grave,

    /* backslash */ "/cLmW//r3zNulH1JY7N1Sw==".qr_decrypt(): XK_backslash, // \
    /* \\ */ "jsCJfVf+O1/hlt36SDQvpg==".qr_decrypt(): XK_backslash,

    /* bracketleft */ "d5gP+0FV5vcJG0Kogq2eiw==".qr_decrypt(): XK_bracketleft, // [
    /* [ */ "s7reF65dI90KDwjg8u9wNQ==".qr_decrypt(): XK_bracketleft,

    /* bracketright */ "3/al755XEa1WH4Yw0qx4jw==".qr_decrypt(): XK_bracketright, // ]
    /* ] */ "jFPZ0dq+3NQLko2lIgJSvQ==".qr_decrypt(): XK_bracketright,

    /* apostrophe */ "ZgUWh6HQzHDdXQAq2vgVEQ==".qr_decrypt(): XK_apostrophe, // ' 所有格符号, 单词内部的省略
    /* ' */ "enXOq2ocVsCXNWHlLNXqKg==".qr_decrypt(): XK_apostrophe,
  ]

  static let modifierMapping: [String: Int32] = [
    /* shift */ "p6BwEL8J400fBmJooPRKOw==".qr_decrypt(): RimeModifier.kShiftMask,
    /* Shift */ "JfiH35dhdguDz8KqBZgnHw==".qr_decrypt(): RimeModifier.kShiftMask,
    /* Control */ "naQ0xvyTDvu0hml93qTaDA==".qr_decrypt(): RimeModifier.kControlMask,
    /* control */ "UE0cEnmEnzh8k5f9Zheu/w==".qr_decrypt(): RimeModifier.kControlMask,
    /* ctrl */ "+l77dcXHISZOOdYDxEWSIA==".qr_decrypt(): RimeModifier.kControlMask,
    /* alt */ "3wduW3bPXcLCXw0UtsOLFQ==".qr_decrypt(): RimeModifier.kAltMask,
    /* Alt */ "pWGbtEErpt12nzesyULROg==".qr_decrypt(): RimeModifier.kAltMask,
    /* command */ "b03bZt0wzNsZWAPeW33/UA==".qr_decrypt(): RimeModifier.kSuperMask,
    /* cmd */ "jA9Wu1NBJQwcIe7jGM9Y0g==".qr_decrypt(): RimeModifier.kSuperMask,
    /* capslock */ "tL2AU40jxZD0AzqcLxCDTg==".qr_decrypt(): RimeModifier.kLockMask,
    /* cap */ "IRsOGS7WMSecDiHCL6c+Bg==".qr_decrypt(): RimeModifier.kLockMask,
  ]
}

// MARK: - T9 拼音处理

public extension RimeContext {
  /// 获取拼音候选列表
  @MainActor
  func getPinyinCandidates() -> [String] {
    var pinyinList = [String]()
    guard let preedit = rimeContext?.composition.preedit, !preedit.isEmpty else { return pinyinList }

    // 删除音节
    var prePinypin = preedit.replacingOccurrences(of: /*   */ "WnRtS1PHdLuQ+eCSiMzhcQ==".qr_decrypt(), with: "")
    guard !prePinypin.isEmpty else { return pinyinList }

    // 删除开头非数字字符
    while !prePinypin.isEmpty {
      if let firstCharacter = prePinypin.first, firstCharacter.isNumber {
        break
      }
      prePinypin.removeFirst()
    }

    // 拼写区非数字情况，取最后一个音节的拼音列表
    if prePinypin.isEmpty {
      // 如果不包含 t9 拼音，则使用最后一个拼音音节
      if var lastPinyin = preedit.split(separator: " ").last {
        // 音节可能会丢失，这里需要删除非字母的字符
        // 注意: 小心死循环
        while !lastPinyin.isEmpty {
          if let first = lastPinyin.first, first.isLowercase {
            break
          }
          _ = lastPinyin.removeFirst()
        }

        if var firstT9Pinyin = pinyinTNoteoT9Mapping[String(lastPinyin)] {
          /// 遍历包含的全部拼音子串
          while !firstT9Pinyin.isEmpty {
            if let list = t9ToPiBoardMapnyinMapping[firstT9Pinyin] {
              pinyinList.append(contentsOf: list)
            }
            _ = firstT9Pinyin.popLast()
          }
        }
      }
    } else {
      // 使用 trie 结构判断 pre 的字符
      for count in 1 ... prePinypin.count {
        let sub = String(prePinypin.prefix(count))
        if !t9BoardTPinyinTrie.contains(sub) {
          break
        }
        if let subList = t9ToPiBoardMapnyinMapping[sub] {
          pinyinList.append(contentsOf: subList)
        }
      }
    }

    return pinyinList.sorted(by: {
      if $0.count > $1.count {
        return true
      }

      if $0.count == $1.count {
        if let _ = Int($0) {
          return false
        }

        if let _ = Int($1) {
          return false
        }

        return $0 < $1
      }

      return false
    })
  }
}
