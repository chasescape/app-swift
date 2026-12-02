//
//  PsychHomeViewModel.swift
//  MindLab
//

import Foundation
import Combine
import UIKit

struct HomeCategoryItem: Equatable {
    let id: String
    let name: String
    let emoji: String
    let color: UIColor
}

final class PsychHomeViewModel: BaseViewModel {
    private let userSession: UserSessionServiceProtocol
    private let preference: UserPreferenceServiceProtocol
    private let repository: TestRepositoryProtocol

    @Published private(set) var nickname: String = ""
    @Published private(set) var headline: String = ""
    @Published private(set) var banners: [BannerItem] = []
    @Published private(set) var categories: [HomeCategoryItem] = []
    @Published private(set) var recommended: [TestItem] = []
    @Published private(set) var selectedCategoryId: String = "all"

    init(userSession: UserSessionServiceProtocol, preference: UserPreferenceServiceProtocol, repository: TestRepositoryProtocol) {
        self.userSession = userSession
        self.preference = preference
        self.repository = repository
        super.init()
        nickname = userSession.profile.nickname
        headline = "今天想探索哪一面的自己？"
    }

    @MainActor
    func load() async {
        let fallbackBanners = DemoContent.banners.filter {
            if case .testDetail = $0.destination { return true }
            return $0.id == "b3"
        }
        banners = fallbackBanners
        categories = DemoContent.psychCategories.map {
            HomeCategoryItem(id: $0.id, name: $0.name, emoji: $0.emoji, color: $0.color)
        }
        async let remoteBannersRequest: [BannerItem]? = try? repository.fetchBanners()
        async let remoteCategoriesRequest: [TestCategory]? = try? repository.fetchCategories()
        async let remoteTestsRequest: [TestItem]? = try? repository.fetchTests(categoryId: nil)
        let (remoteBanners, remoteCategories, remoteTests) = await (
            remoteBannersRequest, remoteCategoriesRequest, remoteTestsRequest
        )
        if let remoteBanners, !remoteBanners.isEmpty {
            banners = remoteBanners
        }
        if let remoteCategories, !remoteCategories.isEmpty {
            let styles = DemoContent.psychCategories
            categories = remoteCategories.enumerated().map { index, category in
                let style = styles[min(index, styles.count - 1)]
                return HomeCategoryItem(
                    id: category.id,
                    name: category.name,
                    emoji: style.emoji,
                    color: style.color
                )
            }
            selectedCategoryId = remoteCategories.first {
                $0.name.trimmingCharacters(in: .whitespacesAndNewlines) == "自我探索"
            }?.id ?? remoteCategories[0].id
        }
        if let tests = remoteTests {
            let withHomeImage = tests.filter { $0.homePageImageURL != nil }.shuffled()
            let withoutHomeImage = tests.filter { $0.homePageImageURL == nil }.shuffled()
            recommended = Array((withHomeImage + withoutHomeImage).prefix(4))
            viewState = recommended.isEmpty ? .empty : .loaded
            // 列表接口可能省略首页图；仅为首页展示的卡片补取详情中的 homePageImage。
            for (index, test) in recommended.enumerated() where test.homePageImageURL == nil {
                if let detail = try? await repository.fetchTestDetail(id: test.id),
                   detail.homePageImageURL != nil {
                    recommended[index] = detail
                }
            }
        } else {
            recommended = []
            viewState = .failed("内容加载失败")
        }
    }

    @MainActor
    func selectCategory(_ id: String) {
        selectedCategoryId = id
    }
}
