//
//  ScheduleViewController.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class ScheduleViewController: UIViewController {

    private let viewModel: ScheduleViewModel
    private let tableView = UITableView()
    private let rowHeight: CGFloat = 75

    // MARK: - Initialization

    init(viewModel: ScheduleViewModel) {
        self.viewModel = viewModel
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

        viewModel.onRowChange = { [weak self] index, row in
            let indexPath = IndexPath(row: index, section: 0)
            let daySwitch = self?.tableView.cellForRow(at: indexPath)?.accessoryView as? UISwitch
            daySwitch?.isOn = row.isSelected
        }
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
        let fullHeight = tableView.heightAnchor.constraint(equalToConstant: rowHeight * CGFloat(viewModel.numberOfDays))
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
        viewModel.finish()
        dismiss(animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ScheduleViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfDays
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Weekday", for: indexPath)
        let row = viewModel.row(at: indexPath.row)
        var content = cell.defaultContentConfiguration()
        content.text = row.title
        content.textProperties.color = .trackerText
        cell.contentConfiguration = content
        cell.backgroundColor = .clear
        cell.separatorInset = indexPath.row == viewModel.numberOfDays - 1
            ? UIEdgeInsets(top: 0, left: tableView.bounds.width, bottom: 0, right: 0)
            : tableView.separatorInset

        let toggle = UISwitch()
        toggle.isOn = row.isSelected
        toggle.onTintColor = .trackerBlue
        toggle.accessibilityLabel = row.title
        toggle.addAction(UIAction { [weak self] action in
            guard let control = action.sender as? UISwitch else { return }
            self?.viewModel.setSelected(control.isOn, at: indexPath.row)
        }, for: .valueChanged)
        cell.accessoryView = toggle
        return cell
    }
}
