import Foundation

final class CategoriesViewModel {
    private static let maxTitleLength = 38

    struct Row {
        let title: String
        let isSelected: Bool
    }

    var onRowsChange: (([Row]) -> Void)?
    var onSelectionChange: ((String?) -> Void)?

    private let store: TrackerCategoryStore
    private var titles: [String] = []
    private(set) var selectedTitle: String? {
        didSet { onSelectionChange?(selectedTitle) }
    }

    init(store: TrackerCategoryStore, selectedTitle: String? = nil) {
        self.selectedTitle = selectedTitle
        self.store = store
    }

    func load() throws {
        titles = try store.titles()
        publishRows()
    }

    @discardableResult
    func select(at index: Int) -> Bool {
        guard titles.indices.contains(index) else { return false }
        selectedTitle = titles[index]
        publishRows()
        return true
    }

    func canSave(_ input: String, replacing oldTitle: String?) -> Bool {
        let title = input.trimmingCharacters(in: .whitespacesAndNewlines)
        return !title.isEmpty
            && input.count <= Self.maxTitleLength
            && (title == oldTitle || !titles.contains(title))
    }

    func save(_ input: String, replacing oldTitle: String?) throws {
        guard canSave(input, replacing: oldTitle) else { return }
        let title = input.trimmingCharacters(in: .whitespacesAndNewlines)
        try store.save(title: title, replacing: oldTitle)
        if let oldTitle, oldTitle == selectedTitle { selectedTitle = title }
        try load()
    }

    func delete(_ title: String) throws {
        try store.delete(title: title)
        if selectedTitle == title { selectedTitle = nil }
        try load()
    }

    private func publishRows() {
        onRowsChange?(titles.map { Row(title: $0, isSelected: $0 == selectedTitle) })
    }
}
