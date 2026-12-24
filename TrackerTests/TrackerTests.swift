import UIKit
import XCTest
@testable import Tracker

final class TrackerTests: XCTestCase {
    private let calendar = Calendar.current

    func testScheduleUsesCalendarWeekdaysAndMondayFirstOrder() {
        XCTAssertEqual(WeekDay.allCases.map(\.rawValue), [2, 3, 4, 5, 6, 7, 1])
        XCTAssertEqual(WeekDay.summary(for: [.sunday, .friday, .monday]), "Пн, Пт, Вс")
        XCTAssertEqual(WeekDay.summary(for: Set(WeekDay.allCases)), "Каждый день")
        XCTAssertEqual(WeekDay.summary(for: []), "")
    }

    @MainActor
    func testAddingHabitsPreservesExistingCategoryAndFiltersBySelectedDate() throws {
        let screen = TrackersViewController()
        screen.loadViewIfNeeded()
        let today = try XCTUnwrap(WeekDay(rawValue: calendar.component(.weekday, from: Date())))
        let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: Date()))
        screen.addHabit(name: "Бег", schedule: [today])
        let first = try XCTUnwrap(screen.categories.first)
        screen.addHabit(name: "Чтение", schedule: Set(WeekDay.allCases))
        let trackers = try XCTUnwrap(screen.categories.first?.trackers)
        XCTAssertEqual(first.trackers.count, 1)
        XCTAssertEqual(screen.categories.count, 1)
        XCTAssertEqual(Set(trackers.map(\.id)).count, 2)
        XCTAssertEqual(screen.visibleCategories.first?.trackers.map(\.name), ["Бег", "Чтение"])
        let picker = try XCTUnwrap(screen.navigationItem.rightBarButtonItem?.customView as? UIDatePicker)
        XCTAssertEqual(picker.preferredDatePickerStyle, .compact)
        XCTAssertEqual(picker.datePickerMode, .date)
        picker.date = tomorrow
        picker.sendActions(for: .valueChanged)
        XCTAssertTrue(calendar.isDate(screen.currentDate, inSameDayAs: tomorrow))
        XCTAssertEqual(screen.visibleCategories.first?.trackers.map(\.name), ["Чтение"])
    }

    @MainActor
    func testSearchCombinesTitleAndScheduleAndHidesEmptySections() throws {
        let screen = TrackersViewController()
        screen.addHabit(name: "Утренний бег", schedule: [.saturday])
        screen.addHabit(name: "Чтение", schedule: [.monday])
        let category = try XCTUnwrap(screen.categories.first)
        XCTAssertEqual(category.filtered(for: .saturday, search: "БЕГ")?.trackers.count, 1)
        XCTAssertNil(category.filtered(for: .monday, search: "БЕГ"))
        XCTAssertNil(category.filtered(for: .sunday, search: ""))
    }

    @MainActor
    func testCompletionUsesCalendarDayAndPreservesHistoryAcrossDates() throws {
        let screen = TrackersViewController()
        screen.loadViewIfNeeded()
        screen.addHabit(name: "Плавание", schedule: Set(WeekDay.allCases))
        let id = try XCTUnwrap(screen.categories.first?.trackers.first?.id)
        let today = calendar.startOfDay(for: Date())
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: today))
        screen.selectDate(yesterday.addingTimeInterval(3600))
        screen.toggleCompletion(for: id)
        XCTAssertEqual(screen.completedTrackers, [TrackerRecord(trackerID: id, date: yesterday)])
        screen.selectDate(today)
        XCTAssertFalse(screen.completedTrackerIDs.contains(id))
        screen.toggleCompletion(for: id)
        XCTAssertEqual(screen.completionCount(for: id), 2)
        screen.selectDate(yesterday.addingTimeInterval(7200))
        XCTAssertTrue(screen.completedTrackerIDs.contains(id))
        screen.toggleCompletion(for: id)
        XCTAssertEqual(screen.completionCount(for: id), 1)
        XCTAssertEqual(screen.completedTrackers, [TrackerRecord(trackerID: id, date: today)])
        screen.selectDate(today)
        XCTAssertTrue(screen.completedTrackerIDs.contains(id))
    }

    @MainActor
    func testCannotCompleteInFuture() throws {
        let screen = TrackersViewController()
        screen.loadViewIfNeeded()
        screen.addHabit(name: "Прогулка", schedule: Set(WeekDay.allCases))
        let id = try XCTUnwrap(screen.categories.first?.trackers.first?.id)
        let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: Date()))
        screen.selectDate(tomorrow)
        screen.toggleCompletion(for: id)
        XCTAssertTrue(screen.completedTrackerIDs.isEmpty)
        XCTAssertTrue(screen.completedTrackers.isEmpty)
        XCTAssertEqual(screen.completionCount(for: id), 0)
    }

    @MainActor
    func testDayCountDeclension() {
        let counts = [0, 1, 2, 5, 11, 12, 14, 21, 22, 111]
        XCTAssertEqual(counts.map(TrackerCell.dayCountText), [
            "0 дней", "1 день", "2 дня", "5 дней", "11 дней", "12 дней", "14 дней", "21 день", "22 дня", "111 дней"
        ])
    }
}
