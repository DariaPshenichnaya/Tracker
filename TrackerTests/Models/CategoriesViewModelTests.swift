import XCTest
@testable import Tracker

@MainActor
final class CategoriesViewModelTests: XCTestCase {
    func testValidationAndExplicitSelection() throws {
        let database = TrackerDatabase(inMemory: true)
        let viewModel = CategoriesViewModel(store: database.categoryStore)
        var rows: [CategoriesViewModel.Row] = []
        viewModel.onRowsChange = { rows = $0 }
        try viewModel.load()
        XCTAssertTrue(rows.isEmpty)
        XCTAssertFalse(viewModel.canSave("  ", replacing: nil))
        XCTAssertTrue(viewModel.canSave(String(repeating: "а", count: 38), replacing: nil))
        XCTAssertFalse(viewModel.canSave(String(repeating: "а", count: 39), replacing: nil))
        try viewModel.save(" Спорт ", replacing: nil)
        XCTAssertFalse(viewModel.canSave("Спорт", replacing: nil))
        XCTAssertEqual(rows.map(\.title), ["Спорт"])
        XCTAssertFalse(try XCTUnwrap(rows.first).isSelected)
        viewModel.select(at: 0)
        try viewModel.save("Дом", replacing: nil)
        XCTAssertEqual(rows.filter(\.isSelected).map(\.title), ["Спорт"])
    }

    func testRenameAndDeleteUpdateSelectionAndTrackers() throws {
        let database = TrackerDatabase(inMemory: true)
        let trackersViewModel = try makeSUT(database: database)
        try addHabit(to: trackersViewModel)
        let viewModel = CategoriesViewModel(store: database.categoryStore)
        var selections: [String?] = []
        viewModel.onSelectionChange = { selections.append($0) }
        try viewModel.load()
        viewModel.select(at: 0)
        try viewModel.save("Здоровье", replacing: "Важное")
        XCTAssertEqual(trackersViewModel.categories.first?.title, "Здоровье")
        try viewModel.delete("Здоровье")
        XCTAssertTrue(trackersViewModel.categories.isEmpty)
        XCTAssertTrue(try database.categoryStore.titles().isEmpty)
        XCTAssertEqual(selections, ["Важное", "Здоровье", nil])
    }
}
