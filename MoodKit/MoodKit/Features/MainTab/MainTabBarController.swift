//
//  MainTabBarController.swift
//  MoodKit
//

import UIKit

final class MainTabBarController: UITabBarController {
    private let container: DependencyContainer
    private var homeCoordinator: HomeCoordinator?
    private var profileCoordinator: ProfileCoordinator?

    init(container: DependencyContainer) {
        self.container = container
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        setupTabs()
    }

    private func setupAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = AppTheme.Color.tabBar
        let item = UITabBarItemAppearance()
        item.normal.iconColor = UIColor.white.withAlphaComponent(0.45)
        item.normal.titleTextAttributes = [.foregroundColor: UIColor.white.withAlphaComponent(0.45)]
        item.selected.iconColor = AppTheme.Color.primary
        item.selected.titleTextAttributes = [.foregroundColor: AppTheme.Color.primary]
        appearance.stackedLayoutAppearance = item
        appearance.inlineLayoutAppearance = item
        appearance.compactInlineLayoutAppearance = item
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = AppTheme.Color.primary
        tabBar.unselectedItemTintColor = UIColor.white.withAlphaComponent(0.45)
    }

    private func setupTabs() {
        let homeNav = BaseNavigationController()
        let home = HomeCoordinator(navigationController: homeNav)
        home.start()
        homeCoordinator = home
        homeNav.tabBarItem = UITabBarItem(
            title: "首页",
            image: UIImage(systemName: "house.fill"),
            tag: AppConstants.Tab.home.rawValue
        )

        let profileNav = BaseNavigationController()
        let profile = ProfileCoordinator(navigationController: profileNav, container: container)
        profile.start()
        profileCoordinator = profile
        profileNav.tabBarItem = UITabBarItem(
            title: "我的",
            image: UIImage(systemName: "person.fill"),
            tag: AppConstants.Tab.profile.rawValue
        )

        viewControllers = [homeNav, profileNav]
    }
}
