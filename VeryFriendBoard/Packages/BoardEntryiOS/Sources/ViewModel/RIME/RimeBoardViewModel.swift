//
//  RimeViewModel.swift
//  Hamster
//
//  Created by morse on 2023/6/15.
//

import Combine
import Foundation
import BoardKeyMainKit
import BoardCoreKit
import OSLog
import ProgressHUD
import UIKit

public class RimeBoardViewModel {
  public let rimUPdceContext: RimeBoardContext

  private let rimeRestSubject = PassthroughSubject<() -> Void, Never>()
  public var rimeRestPublished: AnyPublisher<() -> Void, Never> {
    rimeRestSubject.eraseToAnyPublisher()
  }

  private let openRimeLoggerViewSubject = PassthroughSubject<Bool, Never>()
  public var openRimeLoggerViewPublished: AnyPublisher<Bool, Never> {
    openRimeLoggerViewSubject.eraseToAnyPublisher()
  }

  private lazy var stdoutHandle = FileHandle.standardOutput
  private lazy var readStderrPipe: Pipe = {
    let pipe = Pipe()
    setvbuf(stderr, nil, _IONBF, 0)
    dup2(pipe.fileHandleForWriting.fileDescriptor, STDERR_FILENO)
    return pipe
  }()

  deinit {
    try? stdoutHandle.close()
  }

  // 简繁切换键值
  public var keyValueOfSwitchSimplifiedAndTraditional: String {
    get {
      HamsterBoardApThingspDependencyContainer.shared.configuration.rime?.keyValueOfSwitchSimplifiedAndTraditional ?? ""
    }
    set {
      HamsterBoardApThingspDependencyContainer.shared.configuration.rime?.keyValueOfSwitchSimplifiedAndTraditional = newValue
      HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration.rime?.keyValueOfSwitchSimplifiedAndTraditional = newValue
    }
  }

  // 是否覆盖词库文件
  // 非造词用户保持默认值 true
  public var overrideDictFiles: Bool {
    get {
      HamsterBoardApThingspDependencyContainer.shared.configuration.rime?.overrideDictFiles ?? true
    }
    set {
      HamsterBoardApThingspDependencyContainer.shared.configuration.rime?.overrideDictFiles = newValue
      HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration.rime?.overrideDictFiles = newValue
    }
  }

  init(rimeContext: RimeBoardContext) {
    self.rimUPdceContext = rimeContext
  }
}

public extension RimeBoardViewModel {
  /// RIME 日志记录
  private func rimeLogger() -> (FileHandle?, URL) {
    let fileName = DateFormatter.tempFileNameStyle.string(from: Date()) + /* .log */ "Z/EU6AbJGxsFuUeBM8j5CQ==".qr_decrypt()
    let loggerDirectory = FileManager.sandboxRimeLogDirectory

    try? FileManager.createDirectory(override: false, dst: loggerDirectory)

    // 日志文件最多保存 10 个，排序删除最早的文件
    if let urls = try? FileManager.default.contentsOfDirectory(
      at: loggerDirectory,
      includingPropertiesForKeys: nil,
      options: [.skipsHiddenFiles]
    ), urls.count >= 10, let url = urls.sorted(by: { $0.lastPathComponent > $1.lastPathComponent }).last {
      try? FileManager.default.removeItem(at: url)
    }

    // 创建日志文件
    let filePath = loggerDirectory.appendingPathComponent(fileName)
    FileManager.default.createFile(atPath: filePath.path, contents: nil)
    let fileHandle = try? FileHandle(forWritingTo: filePath)

    // listening on the readabilityHandler
    readStderrPipe.fileHandleForReading.readabilityHandler = { [unowned self] handle in
      let data = handle.availableData
      try? fileHandle?.write(contentsOf: data)
      try? stdoutHandle.write(contentsOf: data)
    }

    return (fileHandle, filePath)
  }

  /// 关闭 RIME Logger 日志
  private func closeRimeLogger(_ fileHandle: FileHandle?) {
    readStderrPipe.fileHandleForReading.readabilityHandler = { [unowned self] handle in
      let data = handle.availableData
      try? stdoutHandle.write(contentsOf: data)
    }
    try? fileHandle?.close()
  }

  /// 检测 RIME Logger 日志是否存在异常
  func checkRimeLogger(_ fileURL: URL) async {
    var errorLines = [String]()
    guard let fileHandle = try? FileHandle(forReadingFrom: fileURL) else { return }
    guard let data = try? fileHandle.readToEnd() else { return }
    guard let str = String(data: data, encoding: .utf8) else { return }
    let lines = str.split(separator: "\n").map { String($0) }
    for (index, line) in lines.enumerated() {
      if line.isMatch(regex: /* .*[1-9] failure.* */ "US/VZEXQKvPLQsZmfBFy3WV/PsffuJiHIu/uTnjeXos=".qr_decrypt()) {
        errorLines.append("\(index + 1)")
      }
    }
    try? fileHandle.close()

    if !errorLines.isEmpty {
      await ProgressHUD.banner(/* RIME日志存在异常 */ "ZpHKVsCaZIgMqREHqW4h0cdiUB26AC1EIAbjXQnK3wc=".qr_decrypt(), "请检查 \(fileURL.lastPathComponent)，第 \(errorLines.joined(separator: ", ")) 行。", delay: 5)
    }
  }

  /// RIME 部署
  func rimeDeploy() async {
    let (fileHandle, filePath) = rimeLogger()
    await ProgressHUD.animate(/* RIME部署中, 请稍候…… */ "u1Y0RlsDiHO805m+K5zdFt8uuJWj3zvojPI9a1V1rDo=".qr_decrypt(), AnimationType.circleRotateChase, interaction: false)
    var hamsterConfiguration = HamsterBoardApThingspDependencyContainer.shared.configuration
    do {
      try rimUPdceContext.deployment(configuration: &hamsterConfiguration)
      await checkRimeLogger(filePath)
      HamsterBoardApThingspDependencyContainer.shared.configuration = hamsterConfiguration
      await ProgressHUD.success(/* 部署成功 */ "qdUVFcravSV20P5YQPg2iw==".qr_decrypt(), interaction: false, delay: 1.5)
    } catch {
      // try? FileHandle.standardError.write(contentsOf: error.localizedDescription.data(using: .utf8) ?? Data())
      Logger.statistics.error("rime deploy error: \(error)")
      await ProgressHUD.failed(error, interaction: false, delay: 5)
    }
    closeRimeLogger(fileHandle)
  }

  /// RIME 同步
  func rimeSync() async {
    let (fileHandle, filePath) = rimeLogger()
    do {
      await ProgressHUD.animate(/* RIME同步中, 请稍候…… */ "b9goHNDe4TeRnmgQnRgRJ6rgXDNnDTp/D5riVzyfIoI=".qr_decrypt(), interaction: false)

      let hamsterConfiguration = HamsterBoardApThingspDependencyContainer.shared.configuration

      // 先打开iCloud地址，防止Crash
      _ = URL.iCloudDocumentURL

      // 增加同步路径检测（sync_dir），检测是否有权限写入。
      if let syncDir = FileManager.sandboxInstallationYaml.getSyncPath() {
        if !FileManager.default.fileExists(atPath: syncDir) {
          do {
            try FileManager.default.createDirectory(atPath: syncDir, withIntermediateDirectories: true)
          } catch {
            throw "同步地址无写入权限：\(syncDir)"
          }
        } else {
          if !FileManager.default.isWritableFile(atPath: syncDir) {
            throw "同步地址无写入权限：\(syncDir)"
          }
        }
      }

      try rimUPdceContext.syncRime(configuration: hamsterConfiguration)
      await checkRimeLogger(filePath)
      await ProgressHUD.success(/* 同步成功 */ "wOu88FCT4lH2QPxdR993xQ==".qr_decrypt(), interaction: false, delay: 1.5)
    } catch {
      Logger.statistics.error("rime sync error: \(error)")
      await ProgressHUD.failed("同步失败:\(error.localizedDescription)", interaction: false, delay: 3)
    }
    closeRimeLogger(fileHandle)
  }

  /// Rime重置
  func rimeRest() async {
    await ProgressHUD.animate(/* RIME重置中, 请稍候…… */ "QZzUnGjSHFCU1hHbLgRd1Md2BzG+H/tA2VcLjREi/qo=".qr_decrypt(), interaction: false)
    do {
      try rimUPdceContext.restRime()

      // 重置应用配置
      HamsterBoardApThingspDependencyContainer.shared.resetHamsterConfiguration()

      // 使用 Swift 代码内置默认配置
      let hamsterConfiguration = HReqeustterConfiguration.defaultConfig

      // 保存配置至 build/hamster.yaml
      // try? HamsterConfigurationRepositories.shared.saveToYAML(config: configuration, path: FileManager.hamsterConfigFileOnBuild)
  //    try? HamsterConfigurationRepositories.shared.saveToJSON(
  //      config: configuration,
  //      path: FileManager.sandboxUserDataDirectory.appendingPathComponent("/build/hamster.json")
  //    )
      try? HamsterConfigurationRepositories.shared.saveToPropertyList(
        config: hamsterConfiguration,
        path: FileManager.sandboxUserDataDirectory.appendingPathComponent(/* /build/hamster.plist */ "tYyMJkGLCZq2he5++fK14rqPlJCt7H31oFqXU0QFdao=".qr_decrypt())
      )

      HamsterBoardApThingspDependencyContainer.shared.configuration = hamsterConfiguration

      HamsterBoardApThingspDependencyContainer.shared.applicationConfiguration = HReqeustterConfiguration(
        general: BoardGNenNormaleralConfiguration(),
        toolbar: KeyboardToolbarConfiguration(),
        keyboard: KeyboardConfiguration(),
        rime: RimeConfiguration(),
        swipe: KeyboardSwipeConfiguration(),
        keyboards: nil
      )

      // TODO: 内置雾凇方案，将默认选择方案改为雾凇拼音
      let rimeSchema = BoarRimeTargetSchema(schemaId: /* rime_ice */ "oB2XWTsVbWQZuQCVjwz0mQ==".qr_decrypt(), schemaName: /* 雾凇拼音 */ "40n1SNnfc2S3OflE246Jpg==".qr_decrypt())
      rimUPdceContext.selectSchemas = [rimeSchema]
      rimUPdceContext.currentSchema = rimeSchema

      /// 在另存一份用于应用配置还原
      try HamsterConfigurationRepositories.shared.saveToUserDefaultsOnDefault(hamsterConfiguration)

      await ProgressHUD.success(/* 重置成功 */ "8TJILPexHWAbke/6Ee6Z6Q==".qr_decrypt(), interaction: false, delay: 1.5)
    } catch {
      Logger.statistics.error("rimeRest() error: \(error)")
      await ProgressHUD.failed(/* 重置失败 */ "w66md2DJpWOzL65eOxhgrQ==".qr_decrypt(), interaction: false, delay: 3)
    }
  }
}

public extension RimeBoardViewModel {
  static let rimeSyncConfigSample = """
  # id可以自定义，但不能其他终端定义的ID重复
  installation_id: /* hamster */ "iK0jP0sPqf7jATpWFxPTZQ==".qr_decrypt()
  # 仓的iOS中iCloud前缀路径固定为：/private/var/mobile/Library/Mobile Documents/iCloud~dev~fuxiao~app~hamsterapp/Documents
  # iOS中的路径与MacOS及Windows的iCloud路径是不同的
  sync_dir: /* /private/var/mobile/Library/Mobile Documents/iCloud~dev~fuxiao~app~hamsterapp/Documents/sync */ "4Njt3uZ9sPxOclEuksp9Ek/hsI6PnqrsA5FPnbsSqPeKjtI2k/mbUYGllXzshRL9Vwv2CSTYgX1wGVVTHuSgxfulgZJYki18oyuC6Mz/7zmSz4cVqG5Hm54HMrYkRY1u".qr_decrypt()
  """
}
