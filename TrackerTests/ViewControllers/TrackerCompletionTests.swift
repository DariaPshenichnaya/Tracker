//
//  TrackerCompletionTests.swift
//  TrackerTests
//
//  Created by Daria Pshenichnaya on 25.12.2026.
//

import XCTest
@testable import Tracker

@MainActor
final class TrackerCompletionTests: XCTestCase {

    private let calendar = Calendar.current

    func testHabitsWithSameNameHaveIndependentRecords() throws {
        // Given
        let sut = try makeSUT()
        let first = try addHabit(to: sut)
        let second = try addHabit(to: sut)

        // When
        sut.toggleCompletion(for: first)
        sut.toggleCompletion(for: second)
        sut.toggleCompletion(for: first)

        // Then
        XCTAssertEqual(sut.completedTrackerIDs, [second])
        XCTAssertEqual(sut.completionCount(for: first), 0)
        XCTAssertEqual(sut.completionCount(for: second), 1)
    }

    func testCompletionUsesStartOfDay() throws {
        // Given
        let sut = try makeSUT()
        let trackerID = try addHabit(to: sut)
        let today = calendar.startOfDay(for: Date())
        sut.selectDate(today.addingTimeInterval(3600))

        // When
        sut.toggleCompletion(for: trackerID)

        // Then
        XCTAssertEqual(sut.completedTrackers, [TrackerRecord(trackerID: trackerID, date: today)])
    }

    func testChangingTimeWithinSameDayPreservesCompletion() throws {
        // Given
        let sut = try makeSUT()
        let trackerID = try addHabit(to: sut)
        let today = sut.currentDate
        sut.selectDate(today.addingTimeInterval(3600))
        sut.toggleCompletion(for: trackerID)

        // When
        sut.selectDate(today.addingTimeInterval(7200))

        // Then
        XCTAssertTrue(sut.completedTrackerIDs.contains(trackerID))
    }

    func testYesterdayCompletionDoesNotMarkToday() throws {
        // Given
        let sut = try makeSUT()
        let today = sut.currentDate
        let trackerID = try addHabitCompletedYesterday(to: sut)

        // When
        sut.selectDate(today)

        // Then
        XCTAssertFalse(sut.completedTrackerIDs.contains(trackerID))
    }

    func testCountIncludesCompletionsAcrossDates() throws {
        // Given
        let sut = try makeSUT()
        let today = sut.currentDate
        let trackerID = try addHabitCompletedYesterday(to: sut)

        // When
        sut.selectDate(today)
        sut.toggleCompletion(for: trackerID)

        // Then
        XCTAssertEqual(sut.completionCount(for: trackerID), 2)
    }

    func testRemovingYesterdayCompletionPreservesToday() throws {
        // Given
        let sut = try makeSUT()
        let today = sut.currentDate
        let trackerID = try addHabitCompletedYesterday(to: sut)
        let yesterday = sut.currentDate
        sut.selectDate(today)
        sut.toggleCompletion(for: trackerID)

        // When
        sut.selectDate(yesterday)
        sut.toggleCompletion(for: trackerID)

        // Then
        XCTAssertFalse(sut.completedTrackerIDs.contains(trackerID))
        XCTAssertEqual(sut.completionCount(for: trackerID), 1)
        XCTAssertEqual(sut.completedTrackers, [TrackerRecord(trackerID: trackerID, date: today)])
    }

    func testReturningToCompletedDayRestoresCheckmark() throws {
        // Given
        let sut = try makeSUT()
        let today = sut.currentDate
        let trackerID = try addHabitCompletedYesterday(to: sut)
        let yesterday = sut.currentDate
        sut.selectDate(today)

        // When
        sut.selectDate(yesterday)

        // Then
        XCTAssertTrue(sut.completedTrackerIDs.contains(trackerID))
    }

    func testCannotCompleteInFuture() throws {
        // Given
        let sut = try makeSUT()
        let trackerID = try addHabit(to: sut)
        let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: sut.currentDate))

        // When
        sut.selectDate(tomorrow)
        sut.toggleCompletion(for: trackerID)

        // Then
        XCTAssertTrue(sut.completedTrackerIDs.isEmpty)
        XCTAssertTrue(sut.completedTrackers.isEmpty)
        XCTAssertEqual(sut.completionCount(for: trackerID), 0)
    }

    // MARK: - Helpers

    private func addHabitCompletedYesterday(to sut: TrackersViewModel) throws -> UUID {
        let trackerID = try addHabit(to: sut)
        let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: sut.currentDate))
        sut.selectDate(yesterday)
        sut.toggleCompletion(for: trackerID)
        return trackerID
    }
}
