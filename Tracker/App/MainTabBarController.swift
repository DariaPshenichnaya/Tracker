//
//  MainTabBarController.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class MainTabBarController: UITabBarController {

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTabBarAppearance()
        setupViewControllers()
    }

    // MARK: - Private Methods

    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .trackerBackground
        appearance.shadowColor = .trackerGray

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.unselectedItemTintColor = .trackerGray
    }

    private func setupViewControllers() {
        let trackersNavigationController = UINavigationController(
            rootViewController: TrackersViewController()
        )
        trackersNavigationController.tabBarItem = UITabBarItem(
            title: String(localized: "tabBar.trackers"),
            image: UIImage(resource: .tabTrackers),
            tag: 0
        )

        let statisticsViewController = UIViewController()
        statisticsViewController.view.backgroundColor = .trackerBackground
        statisticsViewController.tabBarItem = UITabBarItem(
            title: String(localized: "tabBar.statistics"),
            image: UIImage(resource: .tabStatistics),
            tag: 1
        )

        viewControllers = [trackersNavigationController, statisticsViewController]
    }
}
