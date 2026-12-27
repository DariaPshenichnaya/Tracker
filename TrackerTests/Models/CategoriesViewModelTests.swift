import XCTest
@testable import Tracker

@MainActor
final class CategoriesViewModelTests: XCTestCase {
    private let database = TrackerDatabase(inMemory: true)
    private lazy var viewModel = CategoriesViewModel(store: database.categoryStore)

    func testLoadPublishesEmptyList() throws {
        var rows: [CategoriesViewModel.Row]?
        viewModel.onRowsChange = { rows = $0 }
        try viewModel.load()
        XCTAssertTrue(try XCTUnwrap(rows).isEmpty)
    }

    func testRejectsWhitespaceOnlyTitle() {
        XCTAssertFalse(viewModel.canSave("  ", replacing: nil))
    }

    func testTitleLengthLimitIs38Characters() {
        XCTAssertTrue(viewModel.canSave(String(repeating: "а", count: 38), replacing: nil))
        XCTAssertFalse(viewModel.canSave(String(repeating: "а", count: 39), replacing: nil))
    }

    func testRejectsDuplicateAfterTrimmingTitle() throws {
        try viewModel.save(" Спорт ", replacing: nil)
        XCTAssertFalse(viewModel.canSave("Спорт", replacing: nil))
    }

    func testSavingCategoryDoesNotSelectIt() throws {
        var rows: [CategoriesViewModel.Row] = []
        viewModel.onRowsChange = { rows = $0 }
        try viewModel.save("Спорт", replacing: nil)
        XCTAssertEqual(rows.map(\.title), ["Спорт"])
        XCTAssertFalse(try XCTUnwrap(rows.first).isSelected)
    }

    func testAddingCategoryPreservesExplicitSelection() throws {
        var rows: [CategoriesViewModel.Row] = []
        viewModel.onRowsChange = { rows = $0 }
        try viewModel.save("Спорт", replacing: nil)
        viewModel.select(at: 0)
        try viewModel.save("Дом", replacing: nil)
        XCTAssertEqual(rows.filter(\.isSelected).map(\.title), ["Спорт"])
    }

    func testStaleIndexDoesNotChangeSelection() throws {
        try viewModel.save("Дом", replacing: nil)
        try viewModel.save("Спорт", replacing: nil)
        viewModel.select(at: 0)
        try viewModel.delete("Спорт")
        XCTAssertFalse(viewModel.select(at: 1))
        XCTAssertEqual(viewModel.selectedTitle, "Дом")
    }

    func testRenameAndDeleteUpdateSelectionAndTrackers() throws {
        let trackersViewModel = try makeSUT(database: database)
        try addHabit(to: trackersViewModel)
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
