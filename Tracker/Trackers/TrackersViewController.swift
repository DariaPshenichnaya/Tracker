//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Daria Pshenichnaya on 24.12.2026.
//

import UIKit

final class TrackersViewController: UIViewController {

    // MARK: - Properties

    private let database: TrackerDatabase
    private(set) var categories: [TrackerCategory] = []
    private(set) var completedTrackers: [TrackerRecord] = []
    private(set) var visibleCategories: [TrackerCategory] = []
    private(set) var completedTrackerIDs: Set<UUID> = []
    private var completionCounts: [UUID: Int] = [:]
    private let calendar = Calendar.autoupdatingCurrent
    private(set) var currentDate = Date()

    // MARK: - UI Elements

    private let datePicker = UIDatePicker()
    private let searchField = UISearchTextField()
    private let emptyImage = UIImageView()
    private let emptyLabel = UILabel()
    private let emptyView = UIStackView()
    private let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())

    // MARK: - Lifecycle

    init(database: TrackerDatabase = .shared) {
        self.database = database
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .trackerBackground
        configureNavigation()
        configureList()
        do {
            try database.fetchData()
        } catch {
            emptyLabel.text = "Не удалось загрузить трекеры"
            navigationItem.leftBarButtonItem?.isEnabled = false
            searchField.isEnabled = false
            datePicker.isEnabled = false
            return
        }

        database.trackerStore.onChange = { [weak self] in
            guard let self else { return }
            self.categories = self.database.trackerStore.categories
            self.refreshList()
        }
        database.recordStore.onChange = { [weak self] in self?.reloadRecords() }
        categories = database.trackerStore.categories
        currentDate = datePicker.date
        reloadRecords()
        NotificationCenter.default.addObserver(
            self, selector: #selector(refreshList), name: UIApplication.significantTimeChangeNotification, object: nil
        )
    }

    // MARK: - Setup

    private func configureNavigation() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(resource: .addTracker), style: .plain, target: self, action: #selector(createHabit)
        )
        navigationItem.leftBarButtonItem?.tintColor = .trackerText
        navigationItem.leftBarButtonItem?.accessibilityLabel = "Добавить трекер"
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        datePicker.locale = Locale(identifier: "ru_RU")
        datePicker.accessibilityIdentifier = "trackerDate"
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: datePicker)
    }

    private func configureList() {
        let heading = UILabel()
        heading.text = String(localized: "tabBar.trackers")
        heading.font = .systemFont(ofSize: 34, weight: .bold)
        heading.textColor = .trackerText
        heading.accessibilityTraits = .header

        searchField.placeholder = "Поиск"
        searchField.delegate = self
        searchField.autocorrectionType = .no
        searchField.addTarget(self, action: #selector(refreshList), for: .editingChanged)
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

        for item in [heading, searchField, collectionView, emptyView] {
            item.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(item)
        }
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            heading.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            heading.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 1),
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

    @objc private func createHabit() {
        searchField.resignFirstResponder()
        let newHabitViewController = NewHabitViewController(categoryStore: database.categoryStore)
        newHabitViewController.onCreate = { [weak self] tracker, categoryTitle in
            try self?.addHabit(tracker, categoryTitle: categoryTitle)
        }
        present(newHabitViewController, animated: true)
    }

    func addHabit(_ tracker: Tracker, categoryTitle: String) throws {
        try database.trackerStore.add(tracker, categoryTitle: categoryTitle)
        if searchField.hasText {
            searchField.text = nil
            refreshList()
        }
    }

    @objc private func dateChanged() {
        selectDate(datePicker.date)
    }

    func selectDate(_ date: Date) {
        currentDate = calendar.startOfDay(for: date)
        completedTrackerIDs = Set(completedTrackers.lazy.filter { [currentDate] in
            $0.date == currentDate
        }.map(\.trackerID))
        refreshList()
    }

    @objc private func refreshList() {
        guard let day = Weekday(rawValue: calendar.component(.weekday, from: currentDate)) else { return }
        let search = searchField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        visibleCategories = categories.compactMap { $0.filtered(for: day, search: search) }
        emptyView.isHidden = !visibleCategories.isEmpty
        emptyImage.image = search.isEmpty ? UIImage(resource: .emptyList) : UIImage(resource: .noResults)
        emptyLabel.text = search.isEmpty ? "Что будем отслеживать?" : "Ничего не найдено"
        collectionView.reloadData()
    }

    // MARK: - Completion

    private var canComplete: Bool {
        currentDate <= calendar.startOfDay(for: Date())
    }

    private func reloadRecords() {
        completedTrackers = database.recordStore.records
        completionCounts = completedTrackers.reduce(into: [:]) { counts, record in
            counts[record.trackerID, default: 0] += 1
        }
        selectDate(currentDate)
    }

    func toggleCompletion(for id: UUID) {
        guard canComplete else { return }
        do {
            try database.recordStore.toggle(TrackerRecord(trackerID: id, date: currentDate))
        } catch {
            showStorageError("Не удалось изменить отметку")
        }
    }

    func completionCount(for id: UUID) -> Int {
        completionCounts[id, default: 0]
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
        visibleCategories.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        visibleCategories[section].trackers.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCell.reuseIdentifier,
            for: indexPath
        ) as? TrackerCell else { return UICollectionViewCell() }

        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        cell.configure(
            tracker: tracker,
            count: completionCount(for: tracker.id),
            isCompleted: completedTrackerIDs.contains(tracker.id),
            canComplete: canComplete
        )
        cell.onCompletionToggle = { [weak self] in
            self?.toggleCompletion(for: tracker.id)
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
        ) as? CategoryHeaderView else { return UICollectionReusableView() }
        header.titleLabel.text = visibleCategories[indexPath.section].title
        return header
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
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
