//
//  HairSDKConfiguration.swift
//  BaiDaHair
//

import Foundation

struct HairSDKConfiguration {
  let productID: String
  let apiBaseURL: String
  let buglyAppID: String
  let productGroup: String
  let privacyURL: URL?
  let termsURL: URL?
  let helpURL: URL?

  enum ConfigurationError: LocalizedError {
    case missing(String)
    var errorDescription: String? {
      switch self { case .missing(let field): return "请配置会员服务：\(field)" }
    }
  }

  static func load(bundle: Bundle = .main) throws -> Self {
    guard let url = bundle.url(forResource: "SDKConfiguration", withExtension: "plist"),
      let values = NSDictionary(contentsOf: url) as? [String: Any]
    else { throw ConfigurationError.missing("SDKConfiguration.plist") }
    #if DEBUG
      let environment = "Debug"
    #else
      let environment = "Release"
    #endif
    guard let fields = values[environment] as? [String: Any], fields["Enabled"] as? Bool == true
    else { throw ConfigurationError.missing("\(environment).Enabled") }
    func required(_ name: String) throws -> String {
      guard let value = fields[name] as? String,
        !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      else { throw ConfigurationError.missing("\(environment).\(name)") }
      return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    let expectedBundle = try required("BundleIdentifier")
    guard expectedBundle == bundle.bundleIdentifier else {
      throw ConfigurationError.missing("BundleIdentifier 与当前应用不一致")
    }
    let productID = try required("ProductID")
    let apiBaseURL = try required("APIBaseURL")
    guard let endpoint = URL(string: apiBaseURL), endpoint.scheme == "https", endpoint.host != nil,
      endpoint.user == nil, endpoint.password == nil, endpoint.query == nil, endpoint.fragment == nil
    else { throw ConfigurationError.missing("APIBaseURL 必须是有效的 HTTPS 地址") }
    #if DEBUG
      // This SDK version asserts this key before starting any request.
      let ats = bundle.object(forInfoDictionaryKey: "NSAppTransportSecurity") as? [String: Any]
      guard ats?["NSAllowsArbitraryLoads"] as? Bool == true else {
        throw ConfigurationError.missing("当前 SDK 的 Debug 初始化要求 NSAllowsArbitraryLoads；请先确认网络配置")
      }
      let buglyAppID = fields["BuglyAppID"] as? String ?? ""
    #else
      let buglyAppID = try required("BuglyAppID")
    #endif
    func link(_ key: String) -> URL? {
      guard let value = fields[key] as? String, let url = URL(string: value),
        url.scheme == "https", url.host != nil else { return nil }
      return url
    }
    return Self(productID: productID, apiBaseURL: apiBaseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/")),
      buglyAppID: buglyAppID, productGroup: fields["ProductGroup"] as? String ?? "defaultGroup",
      privacyURL: link("PrivacyURL"), termsURL: link("TermsURL"), helpURL: link("HelpURL"))
  }
}
