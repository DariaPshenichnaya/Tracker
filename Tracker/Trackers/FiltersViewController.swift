import UIKit

enum TrackerFilter: CaseIterable {
    case all, today, completed, incomplete

    var title: String {
        switch self {
        case .all: String(localized: "filters.all")
        case .today: String(localized: "filters.today")
        case .completed: String(localized: "filters.completed")
        case .incomplete: String(localized: "filters.incomplete")
        }
    }
}

final class FiltersViewController: UIViewController {
    private let viewModel: TrackersViewModel
    private let titleLabel = UILabel.formHeading(String(localized: "filters.title"))
    private let filtersTableView = UITableView()

    init(viewModel: TrackersViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
        setupTableView()
        setupConstraints()
    }

    private func setupTableView() {
        filtersTableView.rowHeight = 75
        filtersTableView.backgroundColor = .trackerField
        filtersTableView.layer.cornerRadius = 16
        filtersTableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        filtersTableView.separatorColor = .trackerGray
        filtersTableView.alwaysBounceVertical = false
        filtersTableView.dataSource = self
        filtersTableView.delegate = self
        filtersTableView.register(UITableViewCell.self, forCellReuseIdentifier: "Filter")
    }

    private func setupConstraints() {
        for item in [titleLabel, filtersTableView] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        let safeArea = view.safeAreaLayoutGuide
        let height = filtersTableView.heightAnchor.constraint(
            equalToConstant: filtersTableView.rowHeight * CGFloat(TrackerFilter.allCases.count)
        )
        height.priority = .defaultHigh
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            filtersTableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            filtersTableView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            filtersTableView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            filtersTableView.bottomAnchor.constraint(lessThanOrEqualTo: safeArea.bottomAnchor),
            height
        ])
    }
}

extension FiltersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        TrackerFilter.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Filter", for: indexPath)
        let filter = TrackerFilter.allCases[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = filter.title
        content.textProperties.color = .trackerText
        cell.contentConfiguration = content
        cell.backgroundColor = .clear
        cell.tintColor = .trackerBlue
        cell.accessoryType = viewModel.isFilterActive && filter == viewModel.filter ? .checkmark : .none
        cell.selectionStyle = .none
        return cell
    }
}

extension FiltersViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel.applyFilter(TrackerFilter.allCases[indexPath.row])
        dismiss(animated: true)
    }
}
