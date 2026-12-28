//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class TrackersViewController: UIViewController {

    // MARK: - Properties

    private let viewModel: TrackersViewModel

    // MARK: - UI Elements

    private let filtersButton = UIButton(type: .custom)
    private let datePicker = UIDatePicker()
    private let searchField = UISearchTextField()
    private let emptyImage = UIImageView()
    private let emptyLabel = UILabel()
    private let emptyView = UIStackView()
    private let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())

    // MARK: - Lifecycle

    init(viewModel: TrackersViewModel = TrackersViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = viewModel.title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
        configureNavigation()
        configureList()
        viewModel.onListChange = { [weak self] in self?.renderList() }
        viewModel.onError = { [weak self] message in self?.showStorageError(message) }
        do {
            try viewModel.load()
            datePicker.date = viewModel.currentDate
        } catch {
            emptyLabel.text = String(localized: "error.load")
            navigationItem.leftBarButtonItem?.isEnabled = false
            searchField.isEnabled = false
            datePicker.isEnabled = false
            return
        }

        NotificationCenter.default.addObserver(
            self, selector: #selector(timeChanged), name: UIApplication.significantTimeChangeNotification, object: nil
        )
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AnalyticsService.report(.open)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        AnalyticsService.report(.close)
    }

    // MARK: - Setup

    private func configureNavigation() {
        // Заголовок экрана уже отображается над полем поиска.
        navigationItem.title = ""
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(resource: .addTracker), style: .plain, target: self, action: #selector(createHabit)
        )
        navigationItem.leftBarButtonItem?.tintColor = .trackerText
        navigationItem.leftBarButtonItem?.accessibilityLabel = String(localized: "trackers.add")
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.locale = .autoupdatingCurrent
        updateDatePickerAppearance()
        registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (controller: TrackersViewController, _) in
            controller.updateDatePickerAppearance()
        }
        datePicker.accessibilityIdentifier = "trackerDate"
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
    }

    private func updateDatePickerAppearance() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        datePicker.overrideUserInterfaceStyle = isDark ? .light : .unspecified
        datePicker.backgroundColor = isDark ? .white : nil
        datePicker.layer.cornerRadius = isDark ? 8 : 0
        datePicker.clipsToBounds = isDark
    }

    private func configureList() {
        let heading = UILabel()
        heading.text = viewModel.title
        heading.font = .systemFont(ofSize: 34, weight: .bold)
        heading.textColor = .trackerText
        heading.accessibilityTraits = .header

        searchField.placeholder = String(localized: "trackers.search")
        searchField.delegate = self
        searchField.autocorrectionType = .no
        searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)
        searchField.accessibilityIdentifier = "trackerSearch"

        collectionView.backgroundColor = .trackerBackground
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.alwaysBounceVertical = true
        collectionView.keyboardDismissMode = .onDrag
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: TrackerCell.reuseIdentifier)
        collectionView.register(
            CategoryHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: CategoryHeaderView.reuseIdentifier
        )
        emptyLabel.textColor = .trackerText
        emptyLabel.font = .systemFont(ofSize: 12, weight: .medium)
        emptyView.axis = .vertical
        emptyView.alignment = .center
        emptyView.spacing = 8
        emptyView.isUserInteractionEnabled = false
        emptyView.addArrangedSubview(emptyImage)
        emptyView.addArrangedSubview(emptyLabel)

        filtersButton.setTitle(String(localized: "filters.title"), for: .normal)
        filtersButton.titleLabel?.font = .systemFont(ofSize: 17)
        filtersButton.layer.cornerRadius = 16
        filtersButton.backgroundColor = .trackerBlue
        filtersButton.accessibilityIdentifier = "filters"
        filtersButton.addTarget(self, action: #selector(showFilters), for: .touchUpInside)

        for item in [heading, datePicker, searchField, collectionView, emptyView, filtersButton] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            heading.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            heading.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 1),
            heading.trailingAnchor.constraint(lessThanOrEqualTo: datePicker.leadingAnchor, constant: -4),
            datePicker.widthAnchor.constraint(lessThanOrEqualToConstant: 132),
            datePicker.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            datePicker.centerYAnchor.constraint(equalTo: heading.centerYAnchor),
            filtersButton.heightAnchor.constraint(equalToConstant: 50),
            filtersButton.widthAnchor.constraint(equalToConstant: 114),
            filtersButton.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            filtersButton.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -16),
            searchField.leadingAnchor.constraint(equalTo: heading.leadingAnchor),
            searchField.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),
            searchField.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 7),
            searchField.heightAnchor.constraint(equalToConstant: 36),
            collectionView.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 10),
            collectionView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            emptyView.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            emptyView.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor)
        ])
    }

    // MARK: - Habits and Filtering

    @objc private func showFilters() {
        AnalyticsService.report(.click(.filter))
        searchField.resignFirstResponder()
        present(FiltersViewController(viewModel: viewModel), animated: true)
    }

    private func editTracker(_ tracker: Tracker) {
        AnalyticsService.report(.click(.edit))
        guard let habitViewModel = viewModel.makeEditHabitViewModel(for: tracker) else { return }
        present(NewHabitViewController(viewModel: habitViewModel), animated: true)
    }

    private func confirmDeletion(of tracker: Tracker, at indexPath: IndexPath) {
        AnalyticsService.report(.click(.delete))
        let alert = UIAlertController(
            title: String(localized: "trackers.confirmDelete"), message: nil, preferredStyle: .actionSheet
        )
        alert.addAction(UIAlertAction(title: String(localized: "trackers.delete"), style: .destructive) { [weak self] _ in
            self?.viewModel.deleteTracker(id: tracker.id)
        })
        alert.addAction(UIAlertAction(title: String(localized: "cancel"), style: .cancel))
        alert.popoverPresentationController?.sourceView = collectionView.cellForItem(at: indexPath) ?? collectionView
        present(alert, animated: true)
    }

    @objc private func createHabit() {
        AnalyticsService.report(.click(.addTrack))
        searchField.resignFirstResponder()
        let newHabitViewController = NewHabitViewController(viewModel: viewModel.makeNewHabitViewModel())
        present(newHabitViewController, animated: true)
    }

    @objc private func dateChanged() {
        viewModel.selectDate(datePicker.date)
    }

    @objc private func searchChanged() {
        viewModel.search(searchField.text ?? "")
    }

    @objc private func timeChanged() {
        viewModel.refreshList()
    }

    private func renderList() {
        if searchField.text != viewModel.searchText { searchField.text = viewModel.searchText }
        datePicker.date = viewModel.currentDate
        filtersButton.isHidden = !viewModel.hasScheduledTrackers
        filtersButton.setTitleColor(viewModel.isFilterActive ? .trackerRed : .white, for: .normal)
        collectionView.contentInset.bottom = filtersButton.isHidden ? 0 : 82
        emptyView.isHidden = !viewModel.visibleCategories.isEmpty
        emptyImage.image = viewModel.showsNoResults ? UIImage(resource: .noResults) : UIImage(resource: .emptyList)
        emptyLabel.text = viewModel.emptyMessage
        collectionView.reloadData()
    }
}

// MARK: - UITextFieldDelegate

extension TrackersViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
    }
}

// MARK: - UICollectionViewDataSource

extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        viewModel.visibleCategories.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.visibleCategories[section].trackers.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCell.reuseIdentifier,
            for: indexPath
        ) as? TrackerCell else {
            assertionFailure("Ожидалась TrackerCell. Проверьте регистрацию ячейки трекера.")
            return UICollectionViewCell()
        }

        let tracker = viewModel.visibleCategories[indexPath.section].trackers[indexPath.item]
        cell.configure(
            tracker: tracker,
            count: viewModel.completionCount(for: tracker.id),
            isCompleted: viewModel.completedTrackerIDs.contains(tracker.id),
            canComplete: viewModel.canComplete
        )
        cell.onCompletionToggle = { [weak self] in
            AnalyticsService.report(.click(.track))
            self?.viewModel.toggleCompletion(for: tracker.id)
        }
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: CategoryHeaderView.reuseIdentifier,
            for: indexPath
        ) as? CategoryHeaderView else {
            assertionFailure("Ожидалась CategoryHeaderView. Проверьте регистрацию заголовка категории.")
            return UICollectionReusableView()
        }
        header.titleLabel.text = viewModel.visibleCategories[indexPath.section].title
        return header
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemsAt indexPaths: [IndexPath],
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        guard let indexPath = indexPaths.first,
              viewModel.visibleCategories.indices.contains(indexPath.section) else { return nil }
        let trackers = viewModel.visibleCategories[indexPath.section].trackers
        guard trackers.indices.contains(indexPath.item) else { return nil }
        let tracker = trackers[indexPath.item]
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            let pinTitle = tracker.isPinned ? String(localized: "trackers.unpin") : String(localized: "trackers.pin")
            let pin = UIAction(title: pinTitle) { [weak self] _ in
                self?.viewModel.togglePin(id: tracker.id)
            }
            let edit = UIAction(title: String(localized: "trackers.edit")) { [weak self] _ in
                self?.editTracker(tracker)
            }
            let delete = UIAction(title: String(localized: "trackers.delete"), attributes: .destructive) { [weak self] _ in
                self?.confirmDeletion(of: tracker, at: indexPath)
            }
            return UIMenu(children: [pin, edit, delete])
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let insets: CGFloat = 16 * 2
        let spacing: CGFloat = 9
        return CGSize(width: floor((collectionView.bounds.width - insets - spacing) / 2), height: 148)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(top: 12, left: 16, bottom: 8, right: 16)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat { 9 }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat { 0 }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 34)
    }
}
