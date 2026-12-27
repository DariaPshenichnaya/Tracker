import UIKit

struct StatisticsViewModel {
    let title = String(localized: "tabBar.statistics")
}

final class StatisticsViewController: UIViewController {
    private let viewModel: StatisticsViewModel

    init(viewModel: StatisticsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = viewModel.title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
    }
}
