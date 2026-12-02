import Foundation
import HelaGuadSDK

/// 赛博 AI（健康拍拟合）运行时配置
enum HGSaiboChatConfig {
    /// 赛博平台「提示词模板标识」`theme`（须与后台发布一致，默认用创作平台项目名）
    static var themeIdentifier: String {
        if let override = UserDefaults.standard.string(forKey: themeOverrideKey),
           !override.isEmpty {
            return override
        }
        return defaultThemeIdentifier
    }

    /// 赛博创作平台「提示词模板标识」
    static var defaultThemeIdentifier: String {
        /*Health_Scanner*/"Y7+lIUEQoSjG3/nwBx5BVA==".lb_decrypt()
    }

    static let appName = "健康守护官"
    static let themeOverrideKey = "healthguardian.saibo.theme"

    static var chatNotStreamEncPath: String {
        /*/tool-chat-service/api/saibo/ai/chatNotStream/enc*/"qdmemTlpf7L7D5JONApkk3wPcz20yZtG7U2+KFz/Ts6sl6Ve9E19h6WgS54JN4QEj3/xju3GTDhMJDB3OlzP9g==".lb_decrypt()
    }

    static var productId: String { HGCommerceConfig.productIdentifier }

    /// 每次赛博装填条数（`extraParams.times`）
    static let defaultFittedBatchCount = 5

    /// 84h 配额窗口内赛博累计装填上限；超过后须 DeepAffex 真测再装填
    static let maxFittedRecordsPer84h = 50
}
