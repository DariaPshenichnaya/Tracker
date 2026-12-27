import Foundation

final class TrackersViewModel {
    let title = String(localized: "tabBar.trackers")
    var onListChange: (() -> Void)?
    var onError: ((String) -> Void)?

    private let database: TrackerDatabase
    private(set) var categories: [TrackerCategory] = []
    private(set) var completedTrackers: [TrackerRecord] = []
    private(set) var visibleCategories: [TrackerCategory] = []
    private(set) var completedTrackerIDs: Set<UUID> = []
    private var completionCounts: [UUID: Int] = [:]
    private let calendar = Calendar.autoupdatingCurrent
    private(set) var currentDate = Date()
    private(set) var searchText = ""
    private var trimmedSearchText: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isSearching: Bool { !trimmedSearchText.isEmpty }
    var emptyMessage: String { isSearching ? "Ничего не найдено" : "Что будем отслеживать?" }

    init(database: TrackerDatabase = .shared) {
        self.database = database
    }

    func load() throws {
        try database.fetchData()
        database.trackerStore.onChange = { [weak self] in
            guard let self else { return }
            self.categories = self.database.trackerStore.categories
            self.refreshList()
        }
        database.recordStore.onChange = { [weak self] in self?.reloadRecords() }
        categories = database.trackerStore.categories
        reloadRecords()
    }

    func makeNewHabitViewModel() -> NewHabitViewModel {
        NewHabitViewModel(categoryStore: database.categoryStore) { [weak self] tracker, title in
            try self?.addHabit(tracker, categoryTitle: title)
        }
    }

    func addHabit(_ tracker: Tracker, categoryTitle: String) throws {
        try database.trackerStore.add(tracker, categoryTitle: categoryTitle)
        if !searchText.isEmpty { search("") }
    }

    func search(_ text: String) {
        searchText = text
        refreshList()
    }

    func selectDate(_ date: Date) {
        currentDate = calendar.startOfDay(for: date)
        completedTrackerIDs = Set(completedTrackers.lazy.filter { [currentDate] in
            $0.date == currentDate
        }.map(\.trackerID))
        refreshList()
    }

    func refreshList() {
        guard let day = Weekday(rawValue: calendar.component(.weekday, from: currentDate)) else { return }
        let search = trimmedSearchText
        visibleCategories = categories.compactMap { $0.filtered(for: day, search: search) }
        onListChange?()
    }

    // MARK: - Completion

    var canComplete: Bool {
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
            onError?("Не удалось изменить отметку")
        }
    }

    func completionCount(for id: UUID) -> Int {
        completionCounts[id, default: 0]
    }
}
