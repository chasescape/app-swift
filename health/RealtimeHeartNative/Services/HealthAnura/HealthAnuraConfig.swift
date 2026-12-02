import Foundation
import HelaGuadSDK

/// DeepAffex / Anura 配置（与桌面 demo `Config.swift` 同源；密钥 `lb_decrypt`）
enum HealthAnuraConfig {
    static var licenseKey: String {
        /*88d44c3d-b084-4b4c-811b-09a50eae0089*/"8Zu+NWB4sAGqMSVSuF52+7cuHW2fGjKtUAyporE6j7Sm2RCyNkpb5bCqbAdS284w".lb_decrypt()
    }

    static var studyID: String {
        /*4cbdcaf9-a5e3-4413-be9b-5835e501833f*/"i59femWOZgwpBjhaTg/4FRpi5dtGOF/nIvUQW3xmGELB0M2jBPZcQXFzs4Y6mm3n".lb_decrypt()
    }

    static var apiHostname: String {
        /*api.deepaffex.cn*/"rSj5uulzGgQRytnd8cVEH459XGZ6IIa23ORU59EiGzE=".lb_decrypt()
    }

    /// 关闭时回退本地摄像头预览 + `HealthMeasuringSession` 模拟
    static let useAnuraPipeline = true

    /// `true`：与 Sample 一致全屏 present 官方 Anura 页；`false`：自研 Figma 测量壳
    static let useDemoStyleAnuraPresentation = true
}
