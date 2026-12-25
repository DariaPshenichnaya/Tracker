//
//  ScheduleViewController.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class ScheduleViewController: UIViewController {

    var onDone: ((Set<Weekday>) -> Void)?

    private var selectedDays: Set<Weekday>
    private let tableView = UITableView()
    private let rowHeight: CGFloat = 75

    // MARK: - Initialization

    init(selectedDays: Set<Weekday>) {
        self.selectedDays = selectedDays
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
        let heading = UILabel.formHeading("Расписание")
        let done = UIButton.primary(title: "Готово")
        done.addTarget(self, action: #selector(finish), for: .touchUpInside)

        tableView.dataSource = self
        tableView.rowHeight = rowHeight
        tableView.layer.cornerRadius = 16
        tableView.backgroundColor = .trackerField
        tableView.separatorColor = .trackerGray
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.allowsSelection = false
        tableView.alwaysBounceVertical = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Weekday")

        for item in [heading, tableView, done] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        let safeArea = view.safeAreaLayoutGuide
        let fullHeight = tableView.heightAnchor.constraint(equalToConstant: rowHeight * CGFloat(Weekday.allCases.count))
        fullHeight.priority = .defaultHigh
        NSLayoutConstraint.activate([
            heading.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 26),
            heading.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tableView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            tableView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            tableView.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 38),
            tableView.bottomAnchor.constraint(lessThanOrEqualTo: done.topAnchor, constant: -16),
            fullHeight,
            done.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            done.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),
            done.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -16)
        ])
    }

    @objc private func finish() {
        onDone?(selectedDays)
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ScheduleViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Weekday.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Weekday", for: indexPath)
        let day = Weekday.allCases[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = day.title
        content.textProperties.color = .trackerText
        cell.contentConfiguration = content
        cell.backgroundColor = .clear
        cell.separatorInset = day == .sunday
            ? UIEdgeInsets(top: 0, left: tableView.bounds.width, bottom: 0, right: 0)
            : tableView.separatorInset

        let toggle = UISwitch()
        toggle.isOn = selectedDays.contains(day)
        toggle.onTintColor = .trackerBlue
        toggle.accessibilityLabel = day.title
        toggle.addAction(UIAction { [weak self] action in
            guard let control = action.sender as? UISwitch else { return }
            if control.isOn {
                self?.selectedDays.insert(day)
            } else {
                self?.selectedDays.remove(day)
            }
        }, for: .valueChanged)
        cell.accessoryView = toggle
        return cell
    }
}
