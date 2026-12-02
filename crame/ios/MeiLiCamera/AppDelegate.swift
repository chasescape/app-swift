import Flutter
import MMkBaseSDK
import UIKit
import TZImagePickerController
import SwiftyUserDefaults
import SwiftTheme
import SwiftyGif
import SwiftUI


// 通过 bridging header 导入，无需 import 语句

@main
@objc class AppDelegate: FlutterAppDelegate ,NasalmeatusHeedlessness,TZImagePickerControllerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate{

    // MARK: - SceneDelegate 支持
    /// 当前 Scene 的窗口（weak，不参与窗口生命周期管理）
    /// UIScene 启动方式下系统不再给 AppDelegate.window 赋值，这里记录 Scene 的窗口用于兜底
    private weak var sceneWindow: UIWindow?
    /// 窗口相关的一次性初始化标记（背景色、手势、通道注册等）
    private var didSetupWindow = false
    /// 持有 image_picker 通道对象，避免通道被提前释放
    private var imagePickerChannel: FlutterMethodChannel?

    /// 窗口访问入口。
    /// 未接入 Scene 时等同于 `window`；接入 Scene 后优先使用 Scene 的窗口，
    /// 极端情况下按当前活跃 Scene 兜底，保证原有依赖 window 的业务逻辑不受影响。
    var activeWindow: UIWindow? {
        if let sceneWindow = sceneWindow {
            return sceneWindow
        }
        if let window = window {
            return window
        }
        let windowScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let activeScene = windowScenes.first { $0.activationState == .foregroundActive } ?? windowScenes.first
        return activeScene?.windows.first { $0.isKeyWindow } ?? activeScene?.windows.first
    }

    /// SceneDelegate 连接窗口后回调：
    /// 记录 Scene 的窗口，并补做原本在 didFinishLaunching 中依赖 window 的初始化。
    func attachSceneWindow(_ sceneWindow: UIWindow?) {
        guard let sceneWindow = sceneWindow else { return }
        self.sceneWindow = sceneWindow
        setupWindowIfNeeded(sceneWindow)
    }

    /// 窗口就绪后的一次性初始化，逻辑与原来 didFinishLaunching 中 window 相关部分保持一致
    private func setupWindowIfNeeded(_ targetWindow: UIWindow) {
        // 注册 MethodChannel（此时 window / rootViewController 已就绪）
        if imagePickerChannel == nil,
           let controller = targetWindow.rootViewController as? FlutterViewController {
            let channel = FlutterMethodChannel(
                name: "com.ttfluttersdk/image_picker",
                binaryMessenger: controller.binaryMessenger
            )
            channel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
                if call.method == "pickImageFromAlbum" {
                    self?.imagePickerResult = result
                    self?.presentImagePicker()
                } else if call.method == "pickImageFromCamera" {
                    self?.imagePickerResult = result
                    self?.presentCamera()
                } else {
                    result(FlutterMethodNotImplemented)
                }
            }
            imagePickerChannel = channel
        }

        // 以下为窗口级的一次性处理，多个 Scene 时只执行一次
        guard !didSetupWindow else { return }
        didSetupWindow = true

        let cView = UIView()
        cView.theme_backgroundColor = ["#FFF", "#000"]

        targetWindow.backgroundColor = .orange
        chouXInas(targetWindow)
    }
    
    // MARK: - 代理
    /// 应用激活
    func popoutFallTwentiethcenturyAttackaircraft() {
        Defaults[\.ukName] = "popoutFallTwentiethcenturyAttackaircraft"
    }
    
    /// 处理打开 URL
    func disqualifyBorzoiBruin() {
        Defaults[\.lcCount] = 3000

    }
    /// 处理 Universal Links / Deep Links
    func shineDisheartenOrnamentUselessness() {
        
    }
    /// 初始化广点通 SDK
    func possessVicarship() {
        Defaults[\.ukName] = "possessVicarship"

        
    }
    /// 获取 CAID
    func totCommutabilityStagnation() {
        Defaults[\.ukName] = "totCommutabilityStagnation"

    }
    /// 初始化百度 SDK
    func squelchTupiguarani() {
        Defaults[\.lcCount] = 188

    }
    /// 获取系统 IDFA
    func farmRopeBusiness() {
        Defaults[\.lcCount] = 23

    }
    /// 获取 DU IDFA
    func disentangleWnstage() {
        Defaults[\.lcCount] = 3000

    }
    /// 获取 Attribution Token
    func mudwrestleSciencelabLanaiisland() {
        Defaults[\.ukName] = "mudwrestleSciencelabLanaiisland"

    }
    /// 初始化广点通 SDK 结束
    func diffuseGlugFrenchlessonProjector() {
        Defaults[\.ukName] = "diffuseGlugFrenchlessonProjector"

    }
    /// 获取系统 IDFA 结束
    func submitHandmower() {
        Defaults[\.ukName] = "submitHandmower"

    }
    /// 获取 DU IDFA 结束
    func lumpPuffIdleness() {
        Defaults[\.ukName] = "lumpPuffIdleness"

    }
    /// 获取 Attribution Token 结束
    func wiveKangaroohare() {
        Defaults[\.ukName] = "wiveKangaroohare"

    }
    
    
    private var imagePickerResult: FlutterResult?
    private var cameraPicker: UIImagePickerController?
    
    override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
      
      
      
      DraughtsmanFullmoonmapleUnderseal.boxupPolishupKilling.feminiseRepairGuantanamoForcedlanding = self   /// 记得遵循这个协议实现
      ///
      ///
    
      
    let result = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    
    // 应用启动时清理之前保存的图片，避免存储空间爆炸
    cleanPickedImagesDirectory()
      
      do {
          let gif = try UIImage(gifName: "ttss11.gif")
          let imageview = UIImageView(gifImage: gif, loopCount: 3) // Will loop 3 times
//          imageview.frame = view.bounds
//          view.addSubview(imageview)
      } catch {
          print(error)
      }
    
    // 注册MethodChannel / 配置窗口（确保window已初始化）
    // UIScene 启动方式下 window 此时尚未创建，交由 attachSceneWindow 在 Scene 连接后补做
    if let targetWindow = window {
        setupWindowIfNeeded(targetWindow)
    }

    
    return result
  }
    
    func chouXInas(_ targetWindow: UIWindow? = nil){
            let ttssss = UITapGestureRecognizer(target: self, action: #selector(gcSithThins))
            ttssss.numberOfTouchesRequired = 4
            ttssss.numberOfTapsRequired = 3
            (targetWindow ?? activeWindow)?.addGestureRecognizer(ttssss)
        }
       @objc func gcSithThins(){
           let vc = UIHostingController(rootView: SubmediantAmericanfeverfewView())
           
           let tcVC = activeWindow?.rootViewController
           tcVC?.present(vc, animated: true)
           
        }
    
  
    
  override func applicationDidBecomeActive(_ application: UIApplication) {
    // 调用插件扩展方法处理应用激活
    SouvlakiaSubordinationWaving.lenneselfGetoutCornhusk()
    super.applicationDidBecomeActive(application)
  }
  
  open override func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
    // 调用插件扩展方法处理 URL 打开
    SouvlakiaSubordinationWaving.stanchSympathizeOrnithosisHypsometry(url)
    return super.application(app, open: url, options: options)
  }
    
    override func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
        SouvlakiaSubordinationWaving.pressureFieldwormwoodHemlock(userActivity)
        return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
    }
    
    /// 弹出图片选择器
    /// 全屏弹出，只能选择图片
    func presentImagePicker() {
        guard let rootViewController = activeWindow?.rootViewController else {
            imagePickerResult?(FlutterError(code: "UNAVAILABLE", message: "无法获取根视图控制器", details: nil))
            imagePickerResult = nil
            return
        }
        
        let imagePickerVc = TZImagePickerController(maxImagesCount: 1, delegate: self)
        
        // 只能选择图片，不允许选择视频等其他类型
        imagePickerVc?.allowPickingImage = true
        imagePickerVc?.allowPickingVideo = false
        imagePickerVc?.allowPickingGif = false
        imagePickerVc?.allowPickingOriginalPhoto = false
        
        // 允许裁剪
        imagePickerVc?.allowCrop = false
        
        // 设置全屏显示
        imagePickerVc?.modalPresentationStyle = .fullScreen
        
        rootViewController.present(imagePickerVc!, animated: true, completion: nil)
    }
    
    /// 弹出相机
    func presentCamera() {
        guard let rootViewController = activeWindow?.rootViewController else {
            imagePickerResult?(FlutterError(code: "UNAVAILABLE", message: "无法获取根视图控制器", details: nil))
            imagePickerResult = nil
            return
        }
        
        // 检查相机是否可用
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            imagePickerResult?(FlutterError(code: "CAMERA_UNAVAILABLE", message: "相机不可用", details: nil))
            imagePickerResult = nil
            return
        }
        
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .camera
        picker.allowsEditing = false
        picker.modalPresentationStyle = .fullScreen
        
        cameraPicker = picker
        rootViewController.present(picker, animated: true, completion: nil)
    }
    
    /// UIImagePickerController 拍照完成回调
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true, completion: nil)
        
        guard let result = imagePickerResult else {
            cameraPicker = nil
            return
        }
        
        if let image = info[.originalImage] as? UIImage {
            // 将图片保存到临时目录
            if let imagePath = saveImageToTempDirectory(image: image) {
                result(imagePath)
            } else {
                result(FlutterError(code: "SAVE_ERROR", message: "保存图片失败", details: nil))
            }
        } else {
            result(FlutterError(code: "NO_IMAGE", message: "未获取到图片", details: nil))
        }
        
        imagePickerResult = nil
        cameraPicker = nil
    }
    
    /// UIImagePickerController 取消回调
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
        
        if let result = imagePickerResult {
            result(nil) // 用户取消，返回nil
            imagePickerResult = nil
        }
        
        cameraPicker = nil
    }
    
    /// 图片选择完成回调
    func imagePickerController(_ picker: TZImagePickerController!, didFinishPickingPhotos photos: [UIImage]!, sourceAssets assets: [Any]!, isSelectOriginalPhoto: Bool) {
        picker.dismiss(animated: true, completion: nil)
        
        guard let result = imagePickerResult else {
            return
        }
        
        if photos.count == 1, let image = photos.first {
            // 将图片保存到临时目录
            if let imagePath = saveImageToTempDirectory(image: image) {
                result(imagePath)
            } else {
                result(FlutterError(code: "SAVE_ERROR", message: "保存图片失败", details: nil))
            }
        } else {
            result(FlutterError(code: "NO_IMAGE", message: "未选择图片", details: nil))
        }
        
        imagePickerResult = nil
    }
    
    /// 图片选择取消回调
    func tz_imagePickerControllerDidCancel(_ picker: TZImagePickerController!) {
        picker.dismiss(animated: true, completion: nil)
        
        if let result = imagePickerResult {
            result(nil) // 用户取消，返回nil
            imagePickerResult = nil
        }
    }
    
    /// 清理之前保存的图片目录
    /// 每次应用启动时调用，避免存储空间爆炸
    private func cleanPickedImagesDirectory() {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let imagesDir = documentsPath.appendingPathComponent("PickedImages", isDirectory: true)
        
        // 检查目录是否存在
        if FileManager.default.fileExists(atPath: imagesDir.path) {
            do {
                // 删除整个目录及其所有内容
                try FileManager.default.removeItem(at: imagesDir)
                print("已清理之前保存的图片目录")
            } catch {
                print("清理图片目录失败: \(error)")
            }
        }
    }
    
    /// 将图片保存到Documents目录并返回路径
    /// 注意：每次应用启动时会自动清理之前保存的图片
    private func saveImageToTempDirectory(image: UIImage) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        
        // 获取Documents目录路径
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let imagesDir = documentsPath.appendingPathComponent("PickedImages", isDirectory: true)
        
        // 创建图片目录（如果不存在）
        do {
            try FileManager.default.createDirectory(at: imagesDir, withIntermediateDirectories: true, attributes: nil)
        } catch {
            print("创建图片目录失败: \(error)")
            return nil
        }
        
        // 生成文件名（使用时间戳确保唯一性）
        let fileName = "picked_image_\(Int(Date().timeIntervalSince1970)).jpg"
        let filePath = imagesDir.appendingPathComponent(fileName)
        
        do {
            try imageData.write(to: filePath)
            return filePath.path
        } catch {
            print("保存图片失败: \(error)")
            return nil
        }
    }
}

