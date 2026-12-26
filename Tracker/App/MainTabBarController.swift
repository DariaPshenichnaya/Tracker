//
//  MainTabBarController.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class MainTabBarController: UITabBarController {

    private let viewModel = MainTabBarViewModel()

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
        viewControllers = viewModel.tabs.enumerated().map { index, tab in
            let tabViewController: UIViewController
            let image: UIImage
            switch tab {
            case .trackers:
                let trackersViewController = TrackersViewController()
                let trackersNavigationController = UINavigationController(rootViewController: trackersViewController)
                trackersNavigationController.title = trackersViewController.viewModel.title
                tabViewController = trackersNavigationController
                image = UIImage(resource: .tabTrackers)
            case .statistics(let statisticsViewModel):
                tabViewController = StatisticsViewController(viewModel: statisticsViewModel)
                image = UIImage(resource: .tabStatistics)
            }
            tabViewController.tabBarItem = UITabBarItem(title: tabViewController.title, image: image, tag: index)
            return tabViewController
        }
    }
}
