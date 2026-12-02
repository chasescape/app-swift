//
//  KeyboardDictationBridge.swift
//  BoardCoreKit
//

import Foundation

/// App Group based bridge between the custom keyboard and its containing app.
///
/// iOS does not allow a custom keyboard extension to access the microphone, so
/// live audio capture must happen in the containing app. The request and result
/// payloads below let both processes coordinate without trying to share an
/// `AVAudioEngine` instance.
public enum KeyboardDictationBridge {
  public struct Request: Codable, Equatable {
    public let id: String
    public let localeIdentifier: String
    public let createdAt: Date

    public init(id: String, localeIdentifier: String, createdAt: Date) {
      self.id = id
      self.localeIdentifier = localeIdentifier
      self.createdAt = createdAt
    }
  }

  public enum ResultStatus: String, Codable {
    case completed
    case cancelled
  }

  public struct Result: Codable, Equatable {
    public let requestID: String
    public let text: String
    public let status: ResultStatus

    public init(requestID: String, text: String, status: ResultStatus) {
      self.requestID = requestID
      self.text = text
      self.status = status
    }
  }

  private static let requestKey = "keyboard_dictation_request_v1"
  private static let resultKey = "keyboard_dictation_result_v1"
  private static let deepLinkScheme = "goodBoard"
  private static let deepLinkHost = "dictation"
  private static let encoder = JSONEncoder()
  private static let decoder = JSONDecoder()

  @discardableResult
  public static func begin(localeIdentifier: String) -> Request {
    let request = Request(
      id: UUID().uuidString,
      localeIdentifier: localeIdentifier,
      createdAt: Date()
    )
    store(request, forKey: requestKey)
    UserDefaults.hamster.removeObject(forKey: resultKey)
    UserDefaults.hamster.synchronize()
    return request
  }

  public static var pendingRequest: Request? {
    value(Request.self, forKey: requestKey)
  }

  public static func deepLink(for request: Request) -> URL? {
    var components = URLComponents()
    components.scheme = deepLinkScheme
    components.host = deepLinkHost
    components.path = "/start"
    components.queryItems = [
      URLQueryItem(name: "requestID", value: request.id),
      URLQueryItem(name: "locale", value: request.localeIdentifier),
    ]
    return components.url
  }

  public static func request(from url: URL) -> Request? {
    guard url.scheme?.lowercased() == deepLinkScheme.lowercased(),
          url.host?.lowercased() == deepLinkHost,
          let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
          let requestID = components.queryItems?.first(where: { $0.name == "requestID" })?.value,
          let locale = components.queryItems?.first(where: { $0.name == "locale" })?.value else {
      return nil
    }

    if let stored = pendingRequest, stored.id == requestID {
      return stored
    }
    return Request(id: requestID, localeIdentifier: locale, createdAt: Date())
  }

  public static func complete(requestID: String, text: String) {
    store(
      Result(requestID: requestID, text: text, status: .completed),
      forKey: resultKey
    )
  }

  public static func cancel(requestID: String) {
    store(
      Result(requestID: requestID, text: "", status: .cancelled),
      forKey: resultKey
    )
  }

  /// Returns and removes the matching result so text is inserted only once.
  public static func consumeResult(for requestID: String) -> Result? {
    guard let result = value(Result.self, forKey: resultKey),
          result.requestID == requestID else {
      return nil
    }
    UserDefaults.hamster.removeObject(forKey: requestKey)
    UserDefaults.hamster.removeObject(forKey: resultKey)
    UserDefaults.hamster.synchronize()
    return result
  }

  public static func clear(requestID: String) {
    if pendingRequest?.id == requestID {
      UserDefaults.hamster.removeObject(forKey: requestKey)
    }
    if let result = value(Result.self, forKey: resultKey), result.requestID == requestID {
      UserDefaults.hamster.removeObject(forKey: resultKey)
    }
    UserDefaults.hamster.synchronize()
  }

  private static func store<T: Encodable>(_ value: T, forKey key: String) {
    guard let data = try? encoder.encode(value) else { return }
    UserDefaults.hamster.set(data, forKey: key)
    UserDefaults.hamster.synchronize()
  }

  private static func value<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
    guard let data = UserDefaults.hamster.data(forKey: key) else { return nil }
    return try? decoder.decode(type, from: data)
  }
}
