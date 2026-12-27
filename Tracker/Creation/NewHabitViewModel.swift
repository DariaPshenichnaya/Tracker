import UIKit

final class NewHabitViewModel {
    static let maxNameLength = 38

    let categoriesViewModel: CategoriesViewModel
    var onFormChange: (() -> Void)?

    let originalTracker: Tracker?
    let completionCount: Int
    private let onCreate: (Tracker, String) throws -> Void
    private var name = ""
    private var emoji: String?
    private var color: UIColor?
    private var schedule: Set<Weekday> = []

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isNameTooLong: Bool { name.count > Self.maxNameLength }
    var categoryTitle: String? { categoriesViewModel.selectedTitle }
    var scheduleTitle: String? { schedule.isEmpty ? nil : Weekday.summary(for: schedule) }
    var canCreate: Bool {
        !isNameTooLong && !trimmedName.isEmpty && !schedule.isEmpty
            && categoryTitle != nil && emoji != nil && color != nil
    }

    init(
        categoryStore: TrackerCategoryStore,
        tracker: Tracker? = nil,
        categoryTitle: String? = nil,
        completionCount: Int = 0,
        onCreate: @escaping (Tracker, String) throws -> Void
    ) {
        originalTracker = tracker
        self.completionCount = completionCount
        if let tracker {
            name = tracker.name
            emoji = tracker.emoji
            color = tracker.color
            schedule = tracker.schedule
        }
        categoriesViewModel = CategoriesViewModel(store: categoryStore, selectedTitle: categoryTitle)
        self.onCreate = onCreate
        categoriesViewModel.onSelectionChange = { [weak self] _ in self?.onFormChange?() }
    }

    func updateName(_ text: String) {
        name = text
        onFormChange?()
    }

    func updateStyle(emoji: String?, color: UIColor?) {
        self.emoji = emoji
        self.color = color
        onFormChange?()
    }

    func makeScheduleViewModel() -> ScheduleViewModel {
        ScheduleViewModel(selectedDays: schedule) { [weak self] days in
            self?.schedule = days
            self?.onFormChange?()
        }
    }

    func create() throws -> Bool {
        guard canCreate, let categoryTitle, let emoji, let color else { return false }
        let tracker = Tracker(
            id: originalTracker?.id ?? UUID(), name: trimmedName, color: color,
            emoji: emoji, schedule: schedule, isPinned: originalTracker?.isPinned ?? false
        )
        try onCreate(tracker, categoryTitle)
        return true
    }
}
