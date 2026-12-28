import SnapshotTesting
import XCTest
@testable import Tracker

@MainActor
final class TrackersViewControllerSnapshotTests: XCTestCase {
    func testEmptyList() throws {
        try checkScreen(populated: false)
    }

    func testScheduledTrackers() throws {
        try checkScreen(populated: true)
    }

    private func checkScreen(populated: Bool, testName: String = #function) throws {
        let database = TrackerDatabase(inMemory: true)
        let viewModel = TrackersViewModel(database: database)
        let trackersViewController = TrackersViewController(viewModel: viewModel)
        let trackersNavigationController = UINavigationController(rootViewController: trackersViewController)
        trackersViewController.loadViewIfNeeded()
        let datePicker = try XCTUnwrap(trackersViewController.view.subviews.compactMap { $0 as? UIDatePicker }.first)
        datePicker.date = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2024, month: 5, day: 20)))
        datePicker.sendActions(for: .valueChanged)
        if populated {
            let trackerID = try addHabit(to: viewModel, name: "Прогулка")
            try addHabit(to: viewModel, name: "Чтение")
            viewModel.toggleCompletion(for: trackerID)
            viewModel.togglePin(id: trackerID)
        }
        for style in [UIUserInterfaceStyle.light, .dark] {
            assertSnapshot(
                of: trackersNavigationController,
                as: .image(on: .iPhone13, traits: .init(userInterfaceStyle: style)),
                named: style == .light ? "light" : "dark",
                record: .never,
                testName: testName
            )
        }
    }
}
