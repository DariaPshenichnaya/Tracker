import UIKit

final class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()

        let trackers = UINavigationController(rootViewController: TrackersViewController())
        trackers.tabBarItem = UITabBarItem(title: "Трекеры", image: UIImage(resource: .tabTrackers), tag: 0)

        let statistics = UIViewController()
        statistics.view.backgroundColor = .trackerBackground
        statistics.tabBarItem = UITabBarItem(title: "Статистика", image: UIImage(resource: .tabStatistics), tag: 1)

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .trackerBackground
        appearance.shadowColor = .trackerGray
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.unselectedItemTintColor = .trackerGray
        viewControllers = [trackers, statistics]
    }
}
