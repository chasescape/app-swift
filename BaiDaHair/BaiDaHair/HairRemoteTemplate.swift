import Foundation

struct HairRemoteTemplate: Codable, Equatable {
  let mainID: Int
  let templateID: String
  let name: String
  let categoryID: Int
  let sourceType: String
  let templateURL: URL?
  let tags: String
  let extJSON: String

  var styleID: Int { -abs(mainID) - 1 }
}
