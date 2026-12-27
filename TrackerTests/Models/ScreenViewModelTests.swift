import XCTest
@testable import Tracker

@MainActor
final class ScreenViewModelTests: XCTestCase {
    func testScheduleChangesOnlyAfterConfirmation() {
        let database = TrackerDatabase(inMemory: true)
        let habit = NewHabitViewModel(categoryStore: database.categoryStore) { _, _ in }
        let schedule = habit.makeScheduleViewModel()
        var changedRow: ScheduleViewModel.Row?
        schedule.onRowChange = { _, row in changedRow = row }
        schedule.setSelected(true, at: 0)
        XCTAssertEqual(changedRow?.isSelected, true)
        XCTAssertNil(habit.scheduleTitle)
        schedule.finish()
        XCTAssertEqual(habit.scheduleTitle, "Пн")
        let draft = habit.makeScheduleViewModel()
        XCTAssertTrue(draft.row(at: 0).isSelected)
        draft.setSelected(false, at: 0)
        XCTAssertEqual(habit.scheduleTitle, "Пн")
    }

    func testCreatingHabitRequiresAllFieldsAndResetsSearch() throws {
        let trackers = try makeSUT()
        trackers.search("Книги")
        let habit = trackers.makeNewHabitViewModel()
        var isEnabled = false
        habit.onFormChange = { [weak habit] in isEnabled = habit?.canCreate ?? false }
        habit.updateName(" Бег ")
        habit.updateStyle(emoji: "🙂", color: .trackerRed)
        let schedule = habit.makeScheduleViewModel()
        for index in 0..<schedule.numberOfDays { schedule.setSelected(true, at: index) }
        schedule.finish()
        XCTAssertEqual(habit.scheduleTitle, "Каждый день")
        let form = CategoryFormViewModel(categories: habit.categoriesViewModel, originalTitle: nil)
        var canSave = false
        form.onValidationChange = { canSave = $0 }
        form.updateName("  ")
        XCTAssertFalse(canSave)
        form.updateName("Спорт")
        XCTAssertTrue(canSave)
        XCTAssertTrue(try form.save())
        XCTAssertFalse(try habit.create())
        habit.categoriesViewModel.select(at: 0)
        XCTAssertTrue(isEnabled)
        habit.updateName(String(repeating: "а", count: 39))
        XCTAssertFalse(isEnabled)
        habit.updateName(" Бег ")
        XCTAssertTrue(try habit.create())
        XCTAssertEqual(trackers.searchText, "")
        XCTAssertEqual(trackers.visibleCategories.first?.title, "Спорт")
        XCTAssertEqual(trackers.visibleCategories.first?.trackers.first?.name, "Бег")
        trackers.search(" КНИГИ ")
        XCTAssertTrue(trackers.visibleCategories.isEmpty)
        trackers.search(" бег ")
        XCTAssertEqual(trackers.visibleCategories.count, 1)
    }

    func testOnboardingPublishesValidPagesAndPersistsCompletion() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let onboarding = OnboardingViewModel(defaults: defaults)
        var pages: [Int] = []
        onboarding.onPageChange = { pages.append($0) }
        onboarding.selectPage(1)
        onboarding.selectPage(2)
        onboarding.selectPage(0)
        XCTAssertEqual(pages, [1, 0])
        XCTAssertFalse(onboarding.isCompleted)
        onboarding.finish()
        XCTAssertTrue(OnboardingViewModel(defaults: defaults).isCompleted)
    }
}
