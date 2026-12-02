//
//  GameRepository.swift
//  MindLab
//

import Foundation

protocol GameRepositoryProtocol {
    func fetchBanners() async throws -> [BannerItem]
    func fetchCategories() async throws -> [GameCategory]
    func fetchGames(categoryId: String?) async throws -> [GameItem]
    func fetchGameDetail(id: String) async throws -> GameItem
    func fetchGameLevels(game: GameItem) async throws -> [GameLevelDTO]
}

final class GameRepository: GameRepositoryProtocol {
    private let network: NetworkServiceProtocol

    init(network: NetworkServiceProtocol) {
        self.network = network
    }

    func fetchBanners() async throws -> [BannerItem] {
        let banners: [BannerDTO] = try await network.request(.banners)
        return banners
            .sorted { $0.sortOrder < $1.sortOrder }
            .filter { banner in
                if let group = banner.displayGroup { return group == .brainGame }
                switch banner.item.destination {
                case .gameDetail, .localGame: return true
                default: return false
                }
            }
            .map(\.item)
    }

    func fetchCategories() async throws -> [GameCategory] {
        (try? await network.request(.categories(kind: .game)))
            ?? DemoContent.gameCategories
            .filter { $0.id != "all" }
            .map { GameCategory(id: $0.id, name: $0.name) }
    }

    func fetchGames(categoryId: String?) async throws -> [GameItem] {
        if let remote: [GameDetailDTO] = try? await network.request(.games(categoryId: categoryId)),
           !remote.isEmpty {
            let remoteItems = remote
                .sorted { ($0.sortOrder ?? 0) < ($1.sortOrder ?? 0) }
                .map { $0.item(requestedId: String($0.id)) }
            return mergeRequiredLocalGames(into: remoteItems)
        }
        let requiredLocalGames = DemoContent.games.filter { game in
            guard let type = MindGameType.resolve(gameId: game.id, title: game.title) else { return false }
            return requiredLocalGameTypes.contains(type)
        }
        guard let categoryId, categoryId != "all" else { return requiredLocalGames }
        return requiredLocalGames.filter { $0.categoryIds.contains(categoryId) }
    }

    func fetchGameDetail(id: String) async throws -> GameItem {
        if let remote: GameDetailDTO = try? await network.request(.gameDetail(id: id)) {
            return remote.item(requestedId: id)
        }
        guard let item = DemoContent.games.first(where: { $0.id == id }) else {
            throw NetworkError.invalidResponse
        }
        return item
    }

    func fetchGameLevels(game: GameItem) async throws -> [GameLevelDTO] {
        if let detail: GameDetailDTO = try? await network.request(.gameDetail(id: game.id)) {
            let levels = mapLevels(detail, game: game)
            if !levels.isEmpty { return levels }
        }
        if MindGameType.resolve(gameId: game.id, title: game.title) == .pathMemory {
            throw NetworkError.invalidResponse
        }
        return DemoGameLevelFactory.levels(for: game)
    }

    private func mapLevels(_ detail: GameDetailDTO, game: GameItem) -> [GameLevelDTO] {
        let gameType = normalizedGameType(detail.redirectType, title: detail.title)
        if gameType == .pathMemory {
            return detail.levels.enumerated().flatMap { levelIndex, level in
                level.stages.compactMap { stage in
                    mapPathMemoryStage(
                        stage,
                        level: level,
                        number: levelIndex + 1,
                        tutorialVideo: detail.tutorialVideo
                    )
                }
            }
        }
        let stages = detail.levels.flatMap { level in
            level.stages.map { (level, $0) }
        }
        return stages.enumerated().compactMap { index, value in
            mapStage(
                value.1,
                level: value.0,
                number: index + 1,
                gameType: gameType,
                tutorialVideo: detail.tutorialVideo
            )
        }
    }

    /// 轨迹记忆必须按 CMS 环节映射。图片、问题、作答控件与答案均只取当前环节，
    /// 不能把整关素材合并后再套用最后一个环节的问题。
    private func mapPathMemoryStage(
        _ stage: RemoteGameStageDTO,
        level: RemoteGameLevelDTO,
        number: Int,
        tutorialVideo: String?
    ) -> GameLevelDTO? {
        let imageMedia = stage.mediaList
            .filter { remoteURL(from: $0.url) != nil && !isVideoMedia($0) }
        guard !imageMedia.isEmpty else { return nil }

        // CMS 会为“测试选项”控件保留空的「选项 A / 选项 B」占位行。
        // 这些空行不代表真实作答选项，客户端必须过滤，否则记忆环节会被误判为选择题。
        let options = stage.options.compactMap { option -> GameOption? in
            let text = option.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !text.isEmpty else { return nil }
            return GameOption(id: option.id, text: text, imageURL: nil)
        }
        let imageURLs = imageMedia.compactMap { remoteURL(from: $0.url) }
        let durations = imageMedia.map { TimeInterval($0.seconds ?? 3) }
        let lastMedia = imageMedia.last
        let media = mappedMedia(
            lastMedia,
            resultPage: level.resultPage,
            tutorialVideo: tutorialVideo,
            gameType: .pathMemory
        )
        let title = stage.title.flatMap { $0.isEmpty ? nil : $0 } ?? level.title
        let config = PathMemoryConfig(
            question: stage.question ?? "",
            options: options,
            answerId: stage.correctAnswer ?? "",
            answerType: stage.answerType,
            displaySeconds: durations.first ?? 3,
            mediaImageURLs: imageURLs,
            mediaDurations: durations
        )
        return GameLevelDTO(
            levelId: stage.id.isEmpty ? level.id : stage.id,
            level: number,
            type: .pathMemory,
            title: title,
            intro: level.resultPage?.tips,
            durationSeconds: imageMedia.first?.seconds,
            media: media,
            config: .pathMemory(config)
        )
    }

    private func mapStage(
        _ stage: RemoteGameStageDTO,
        level: RemoteGameLevelDTO,
        number: Int,
        gameType: MindGameType?,
        tutorialVideo: String?
    ) -> GameLevelDTO? {
        let options = stage.options.map {
            GameOption(id: $0.id, text: $0.text, imageURL: nil)
        }
        let answer = stage.correctAnswer ?? ""
        let type = gameType ?? inferredGameType(stage)
        let validMedia = stage.mediaList.filter { remoteURL(from: $0.url) != nil }
        let mediaItem = validMedia.first(where: isVideoMedia) ?? validMedia.first
        let media = mappedMedia(
            mediaItem,
            resultPage: level.resultPage,
            tutorialVideo: tutorialVideo,
            gameType: type
        )
#if DEBUG
        if [.ballTracking, .schulteGrid].contains(type), media == nil {
            debugPrint(
                "[-GameMediaMissing]",
                "type:", type.rawValue,
                "stage:", stage.id,
                "mediaList:", stage.mediaList.map { $0.url ?? "" },
                "resultPage.media:", level.resultPage?.media ?? "",
                "tutorialVideo:", tutorialVideo ?? ""
            )
        }
#endif
        let duration = mediaItem?.seconds
        let title = stage.title.flatMap { $0.isEmpty ? nil : $0 } ?? level.title

        let config: GameConfigDTO
        switch type {
        case .ballTracking:
            config = .ballTracking(ChoiceVideoConfig(
                question: stage.question ?? "",
                options: options,
                answerId: answer
            ))
        case .pathMemory:
            let imageMedia = validMedia.filter { !isVideoMedia($0) }
            guard !imageMedia.isEmpty else { return nil }
            config = .pathMemory(PathMemoryConfig(
                question: stage.question ?? "",
                options: options,
                answerId: answer,
                answerType: stage.answerType,
                displaySeconds: TimeInterval(imageMedia.first?.seconds ?? 3),
                mediaImageURLs: imageMedia.compactMap { remoteURL(from: $0.url) },
                mediaDurations: imageMedia.map { TimeInterval($0.seconds ?? 3) }
            ))
        case .schulteGrid:
            var numbers = options.compactMap { Int($0.text ?? $0.id) }
            var side = Int(Double(numbers.count).squareRoot())
            if side == 0 || side * side != numbers.count {
                // 有些舒尔特关卡只下发演示视频，不下发数字选项；保留远程关卡和视频，
                // 方格按关卡难度在本地生成。
                side = number < 4 ? 3 : (number < 8 ? 4 : 5)
                numbers = Array(1...(side * side)).shuffled()
            }
            config = .schulteGrid(SchulteGridConfig(rows: side, columns: side, numbers: numbers))
        default:
            return nil
        }

        return GameLevelDTO(
            levelId: stage.id.isEmpty ? level.id : stage.id,
            level: number,
            type: type,
            title: title,
            intro: level.resultPage?.tips,
            durationSeconds: duration,
            media: media,
            config: config
        )
    }

    private func mappedMedia(
        _ item: RemoteGameMediaDTO?,
        resultPage: RemoteGameResultPageDTO?,
        tutorialVideo: String?,
        gameType: MindGameType
    ) -> GameMediaDTO? {
        let requiresVideo = [.ballTracking, .schulteGrid].contains(gameType)

        if let item, let url = remoteURL(from: item.url), isVideoMedia(item) {
            return .video(url: url, loop: item.playMode?.lowercased() == "loop")
        }

        // 这两个玩法的核心媒体就是视频。后端各版本曾分别把地址放在
        // mediaList、resultPage.media 和 tutorialVideo，因此按顺序宽松兜底。
        if requiresVideo {
            if let url = remoteURL(from: resultPage?.media) {
                return .video(url: url, loop: resultPage?.mode?.lowercased() == "loop")
            }
            if let url = remoteURL(from: tutorialVideo) {
                return .video(url: url, loop: gameType == .schulteGrid)
            }
            if let item, let url = remoteURL(from: item.url) {
                // 即使后端 type 为空或命名不规范，也交给 AVPlayer 尝试播放。
                return .video(url: url, loop: item.playMode?.lowercased() == "loop")
            }
            return nil
        }

        guard let item, let url = remoteURL(from: item.url) else { return nil }
        return .image(url: url)
    }

    private func isVideoMedia(_ item: RemoteGameMediaDTO) -> Bool {
        let type = item.type?.lowercased() ?? ""
        let pathExtension = remoteURL(from: item.url)?.pathExtension.lowercased() ?? ""
        return type.contains("video")
            || type.contains("mp4")
            || ["mp4", "mov", "m3u8", "m4v", "webm"].contains(pathExtension)
            || item.playMode?.isEmpty == false
    }

    private func remoteURL(from value: String?) -> URL? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !value.isEmpty else { return nil }
        if value.hasPrefix("//") { return URL(string: "https:\(value)") }
        if let url = URL(string: value), url.scheme != nil { return url }
        if let domain = PAClientManager.default().params?.requestDomin,
           let baseURL = URL(string: domain),
           let url = URL(string: value, relativeTo: baseURL)?.absoluteURL {
            return url
        }
        guard let encoded = value.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed),
              let url = URL(string: encoded), url.scheme != nil else { return nil }
        return url
    }

    private func normalizedGameType(_ value: String?, title: String) -> MindGameType? {
        MindGameType.resolve(title: title, redirectType: value)
    }

    private func inferredGameType(_ stage: RemoteGameStageDTO) -> MindGameType {
        let answerType = stage.answerType?.lowercased() ?? ""
        return answerType.contains("input") ? .pathMemory : .ballTracking
    }

    /// 这四种玩法已在客户端完整实现，即使 CMS 暂未配置也必须出现在首页。
    private var requiredLocalGameTypes: Set<MindGameType> {
        [.colorBlockMemory, .stroop, .pathMemory, .spotDifference]
    }

    private func mergeRequiredLocalGames(into remoteItems: [GameItem]) -> [GameItem] {
        let displayOrder: [MindGameType] = [
            .ballTracking,
            .colorBlockMemory,
            .schulteGrid,
            .stroop,
            .pathMemory,
            .spotDifference
        ]
        var remainingRemote = remoteItems
        var merged: [GameItem] = []

        for type in displayOrder {
            if let index = remainingRemote.firstIndex(where: {
                MindGameType.resolve(gameId: $0.id, title: $0.title) == type
            }) {
                merged.append(remainingRemote.remove(at: index))
                continue
            }

            guard requiredLocalGameTypes.contains(type),
                  let local = DemoContent.games.first(where: {
                      MindGameType.resolve(gameId: $0.id, title: $0.title) == type
                  }) else { continue }
            merged.append(local)
        }

        // 保留 CMS 后续新增或同类型扩展的游戏，不因本地六种玩法而丢失。
        merged.append(contentsOf: remainingRemote)
        return merged
    }
}
