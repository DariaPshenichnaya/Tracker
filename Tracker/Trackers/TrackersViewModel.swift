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
    private(set) var filter: TrackerFilter = .all
    private(set) var hasScheduledTrackers = false
    var isFilterActive: Bool { filter == .completed || filter == .incomplete }
    var showsNoResults: Bool { isSearching || (isFilterActive && hasScheduledTrackers) }
    var emptyMessage: String {
        showsNoResults ? String(localized: "trackers.noResults") : String(localized: "trackers.empty")
    }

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

    func makeEditHabitViewModel(for tracker: Tracker) -> NewHabitViewModel? {
        guard let category = categories.first(where: { $0.trackers.contains { $0.id == tracker.id } }) else {
            return nil
        }
        let store = database.trackerStore
        return NewHabitViewModel(
            categoryStore: database.categoryStore,
            tracker: tracker,
            categoryTitle: category.title,
            completionCount: completionCount(for: tracker.id)
        ) { updatedTracker, title in
            try store.update(updatedTracker, categoryTitle: title)
        }
    }

    func deleteTracker(id: UUID) {
        do {
            try database.trackerStore.delete(id: id)
        } catch {
            onError?(String(localized: "error.delete"))
        }
    }

    func togglePin(id: UUID) {
        do {
            try database.trackerStore.togglePin(id: id)
        } catch {
            onError?(String(localized: "error.pin"))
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

    func applyFilter(_ choice: TrackerFilter) {
        filter = choice == .today ? .all : choice
        if choice == .today {
            selectDate(Date())
        } else {
            refreshList()
        }
    }

    func refreshList() {
        guard let day = Weekday(rawValue: calendar.component(.weekday, from: currentDate)) else { return }
        let search = trimmedSearchText
        hasScheduledTrackers = categories.contains { $0.trackers.contains { $0.schedule.contains(day) } }
        var pinned: [Tracker] = []
        visibleCategories = categories.compactMap { category in
            guard let matches = category.filtered(for: day, search: search) else { return nil }
            let regular = matches.trackers.filter { tracker in
                let completed = completedTrackerIDs.contains(tracker.id)
                if filter == .completed && !completed { return false }
                if filter == .incomplete && completed { return false }
                if tracker.isPinned {
                    pinned.append(tracker)
                    return false
                }
                return true
            }
            return regular.isEmpty ? nil : TrackerCategory(title: category.title, trackers: regular)
        }
        if !pinned.isEmpty {
            let section = TrackerCategory(title: String(localized: "trackers.pinned"), trackers: pinned)
            visibleCategories.insert(section, at: 0)
        }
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
            onError?(String(localized: "error.toggle"))
        }
    }

    func completionCount(for id: UUID) -> Int {
        completionCounts[id, default: 0]
    }
}
