import Foundation

struct MainTabBarViewModel {
    enum Tab {
        case trackers
        case statistics(StatisticsViewModel)
    }

    let tabs: [Tab] = [.trackers, .statistics(StatisticsViewModel())]
}
