import XCTest
@testable import Tracker

@MainActor
final class TrackerActionsTests: XCTestCase {
    func testCompletionFiltersSurviveDateChangesAndCombineWithSearch() throws {
        let viewModel = try makeSUT()
        let today = viewModel.currentDate
        let yesterday = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -1, to: today))
        let first = try addHabit(to: viewModel, name: "Бег")
        let second = try addHabit(to: viewModel, name: "Чтение")
        viewModel.toggleCompletion(for: first)
        viewModel.applyFilter(.completed)
        XCTAssertEqual(viewModel.visibleCategories.first?.trackers.map(\.id), [first])
        viewModel.selectDate(yesterday)
        XCTAssertTrue(viewModel.visibleCategories.isEmpty)
        XCTAssertTrue(viewModel.hasScheduledTrackers)
        XCTAssertTrue(viewModel.showsNoResults)
        viewModel.applyFilter(.incomplete)
        viewModel.selectDate(today)
        XCTAssertEqual(viewModel.visibleCategories.first?.trackers.map(\.id), [second])
        viewModel.search(" бег ")
        XCTAssertTrue(viewModel.visibleCategories.isEmpty)
        viewModel.applyFilter(.all)
        XCTAssertFalse(viewModel.isFilterActive)
        XCTAssertEqual(viewModel.visibleCategories.first?.trackers.map(\.id), [first])
    }

    func testTodayResetsFilterAndDate() throws {
        let viewModel = try makeSUT()
        let today = viewModel.currentDate
        let weekday = try XCTUnwrap(Weekday(rawValue: Calendar.current.component(.weekday, from: today)))
        try addHabit(to: viewModel, schedule: [weekday])
        viewModel.applyFilter(.completed)
        viewModel.selectDate(try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -1, to: today)))
        XCTAssertFalse(viewModel.hasScheduledTrackers)
        viewModel.applyFilter(.today)
        XCTAssertEqual(viewModel.currentDate, today)
        XCTAssertEqual(viewModel.filter, .all)
        XCTAssertTrue(viewModel.hasScheduledTrackers)
        XCTAssertEqual(viewModel.visibleCategories.count, 1)
    }

    func testPinningPreservesCategoryAcrossReload() throws {
        let database = TrackerDatabase(inMemory: true)
        let viewModel = try makeSUT(database: database)
        let id = try addHabit(to: viewModel)
        try addHabit(to: viewModel, name: "Книга")
        viewModel.togglePin(id: id)
        let restored = try makeSUT(database: database)
        XCTAssertEqual(restored.visibleCategories.map(\.title), [String(localized: "trackers.pinned"), "Важное"])
        XCTAssertEqual(restored.visibleCategories.first?.trackers.map(\.id), [id])
        XCTAssertEqual(try database.categoryStore.titles(), ["Важное"])
        restored.togglePin(id: id)
        XCTAssertEqual(restored.visibleCategories.map(\.title), ["Важное"])
        XCTAssertEqual(restored.visibleCategories.first?.trackers.count, 2)
    }

    func testEditingKeepsRecordsAndDeletingClearsStatistics() throws {
        let database = TrackerDatabase(inMemory: true)
        let viewModel = try makeSUT(database: database)
        let statistics = StatisticsViewModel(recordStore: database.recordStore)
        let id = try addHabit(to: viewModel)
        XCTAssertEqual(statistics.completedCount, 0)
        viewModel.toggleCompletion(for: id)
        let tracker = try XCTUnwrap(viewModel.categories.first?.trackers.first)
        let form = try XCTUnwrap(viewModel.makeEditHabitViewModel(for: tracker))
        XCTAssertEqual(form.completionCount, 1)
        XCTAssertEqual(form.categoryTitle, "Важное")
        form.updateName("Плавание")
        try form.categoriesViewModel.save("Спорт", replacing: nil)
        form.categoriesViewModel.select(at: 1)
        XCTAssertTrue(try form.create())
        XCTAssertEqual(viewModel.categories.first?.title, "Спорт")
        XCTAssertEqual(viewModel.categories.first?.trackers.first?.name, "Плавание")
        XCTAssertEqual(viewModel.completedTrackerIDs, [id])
        XCTAssertEqual(statistics.completedCount, 1)
        viewModel.deleteTracker(id: id)
        XCTAssertTrue(viewModel.categories.isEmpty)
        XCTAssertEqual(statistics.completedCount, 0)
    }

    func testAnalyticsFields() {
        XCTAssertEqual(MainEvent.open.parameters, ["screen": "Main", "event": "open"])
        XCTAssertEqual(MainEvent.close.parameters, ["screen": "Main", "event": "close"])
        XCTAssertEqual(MainEvent.Item.allCases.map(\.rawValue), ["add_track", "track", "filter", "edit", "delete"])
        for item in MainEvent.Item.allCases {
            XCTAssertEqual(MainEvent.click(item).parameters, ["screen": "Main", "event": "click", "item": item.rawValue])
        }
    }
}
