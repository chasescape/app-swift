//
//  BannerItem.swift
//  MindLab
//

import Foundation

enum BannerDestination: Equatable {
    case testDetail(id: String)
    case gameDetail(id: String)
    case localGame(id: String)
    case contentDetail(id: String)
    case web(url: URL)
    case none
}

enum BannerDisplayGroup {
    case psychologicalTest
    case brainGame

    init?(redirectType: String) {
        let value = redirectType.trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
            .replacingOccurrences(of: "_", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: " ", with: "")
        switch value {
        case "TEST", "PSYCH", "PSYCHTEST", "PSYCHOLOGICALTEST", "心理测试": self = .psychologicalTest
        case "GAME", "BRAINGAME", "MINDGAME", "思维游戏": self = .brainGame
        default: return nil
        }
    }
}

struct BannerItem: Equatable, Identifiable {
    let id: String
    let imageURL: URL?
    let title: String?
    let destination: BannerDestination
}

struct BannerDTO: Decodable {
    let id: Int
    let imageUrl: String
    let name: String
    let redirectId: String
    let redirectTargetId: String
    let redirectType: String
    let redirectPath: String?
    let jumpType: String?
    let resourceType: String?
    let routeLink: String?
    let routeUrl: String?
    let redirectUrl: String?
    let jumpUrl: String?
    let linkUrl: String?
    let clientLocalPath: String?
    let otherRouteValues: [String]
    let sortOrder: Int

    private enum CodingKeys: String, CodingKey {
        case id, imageUrl, name, redirectId, redirectTargetId, redirectType, redirectPath
        case jumpType, resourceType, routeLink, routeUrl, redirectUrl, jumpUrl, linkUrl
        case clientLocalPath, sortOrder
    }

    private struct AnyCodingKey: CodingKey {
        let stringValue: String
        var intValue: Int? { Int(stringValue) }
        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { self.stringValue = String(intValue) }
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let allFields = try decoder.container(keyedBy: AnyCodingKey.self)
        otherRouteValues = allFields.allKeys.flatMap { key -> [String] in
            if let value = try? allFields.decode(String.self, forKey: key) { return [value] }
            if let values = try? allFields.decode([String: String].self, forKey: key) {
                return Array(values.values)
            }
            return []
        }
        id = Self.intValue(in: container, forKey: .id) ?? 0
        imageUrl = (try? container.decode(String.self, forKey: .imageUrl)) ?? ""
        name = (try? container.decode(String.self, forKey: .name)) ?? ""
        redirectId = Self.stringValue(in: container, forKey: .redirectId) ?? ""
        redirectTargetId = Self.stringValue(in: container, forKey: .redirectTargetId) ?? ""
        redirectType = (try? container.decode(String.self, forKey: .redirectType)) ?? ""
        redirectPath = try? container.decode(String.self, forKey: .redirectPath)
        jumpType = try? container.decode(String.self, forKey: .jumpType)
        resourceType = try? container.decode(String.self, forKey: .resourceType)
        routeLink = try? container.decode(String.self, forKey: .routeLink)
        routeUrl = try? container.decode(String.self, forKey: .routeUrl)
        redirectUrl = try? container.decode(String.self, forKey: .redirectUrl)
        jumpUrl = try? container.decode(String.self, forKey: .jumpUrl)
        linkUrl = try? container.decode(String.self, forKey: .linkUrl)
        clientLocalPath = try? container.decode(String.self, forKey: .clientLocalPath)
        sortOrder = Self.intValue(in: container, forKey: .sortOrder) ?? 0
    }

    var item: BannerItem {
        BannerItem(
            id: String(id),
            imageURL: URL(string: imageUrl),
            title: name,
            destination: destination
        )
    }

    var displayGroup: BannerDisplayGroup? { BannerDisplayGroup(redirectType: redirectType) }

    private var destination: BannerDestination {
        let normalizedJumpType = jumpType?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        let isRouteJump = ["ROUTE_LINK", "ROUTE", "CLIENT_ROUTE", "ROUTER_LINK"].contains(normalizedJumpType ?? "")
        let routeFields = [redirectPath, routeLink, routeUrl, redirectUrl, jumpUrl, linkUrl]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let values = routeFields + [redirectTargetId, redirectId, clientLocalPath ?? ""] + otherRouteValues
        let routeDestination = values.lazy.compactMap(Self.destination(forRouteLink:)).first
        if isRouteJump || !routeFields.isEmpty || routeDestination != nil {
            return routeDestination ?? .none
        }
        // 旧版“客户端本地路径”不再做 g4 / 名称映射。
        if normalizedJumpType == "CLIENT_LOCAL" { return .none }

        let targetId = redirectTargetId.isEmpty ? redirectId : redirectTargetId
        guard !targetId.isEmpty else { return .none }
        let normalizedResourceType = resourceType?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if let normalizedResourceType, !normalizedResourceType.isEmpty {
            switch normalizedResourceType {
            case "PSYCH_TEST", "PSYCHOLOGICAL_TEST", "心理测试": return .testDetail(id: targetId)
            case "BRAIN_GAME", "MIND_GAME", "思维游戏": return .gameDetail(id: targetId)
            default: return .none
            }
        }
        return .none
    }

    nonisolated private static func destination(forRouteLink rawValue: String) -> BannerDestination? {
        let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URLComponents(string: value),
              url.scheme?.lowercased() == "com.dodgpcozy.restrict",
              url.user == nil, url.password == nil,
              url.query == nil, url.fragment == nil,
              let host = url.host?.lowercased() else { return nil }
        let path = url.path.split(separator: "/", omittingEmptySubsequences: true)
        guard path.count == 1 else { return nil }
        let id = String(path[0])
        guard id.range(of: "^[A-Za-z0-9_-]+$", options: .regularExpression) != nil else { return nil }
        switch host {
        case "game":
            // g1...g5 是 App 内置且有完整关卡的游戏，路由直接进入客户端详情。
            if ["g1", "g2", "g3", "g4", "g5"].contains(id.lowercased()) {
                return .localGame(id: id.lowercased())
            }
            return .gameDetail(id: id)
        case "test": return .testDetail(id: id)
        default: return nil
        }
    }

    private static func stringValue(
        in container: KeyedDecodingContainer<CodingKeys>,
        forKey key: CodingKeys
    ) -> String? {
        if let value = try? container.decode(String.self, forKey: key) { return value }
        if let value = try? container.decode(Int.self, forKey: key) { return String(value) }
        return nil
    }

    private static func intValue(
        in container: KeyedDecodingContainer<CodingKeys>,
        forKey key: CodingKeys
    ) -> Int? {
        if let value = try? container.decode(Int.self, forKey: key) { return value }
        if let value = try? container.decode(Double.self, forKey: key) { return Int(value) }
        if let value = try? container.decode(String.self, forKey: key) { return Int(value) }
        return nil
    }
}
