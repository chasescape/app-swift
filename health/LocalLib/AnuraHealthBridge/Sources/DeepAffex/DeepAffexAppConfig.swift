import Foundation

/// 由主工程在启动 Anura 前注入（见 `HealthAnuraConfig`）
public enum DeepAffexAppConfig {
    public static var licenseKey = ""
    public static var studyID = ""
    public static var apiHostname = "api.deepaffex.cn"
}
