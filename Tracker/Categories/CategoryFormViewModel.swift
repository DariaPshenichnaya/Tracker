final class CategoryFormViewModel {
    private let categories: CategoriesViewModel
    private let originalTitle: String?
    private(set) var name: String
    var onValidationChange: ((Bool) -> Void)?

    var heading: String { originalTitle == nil ? "Новая категория" : "Редактирование категории" }
    var canSave: Bool { categories.canSave(name, replacing: originalTitle) }

    init(categories: CategoriesViewModel, originalTitle: String?) {
        self.categories = categories
        self.originalTitle = originalTitle
        name = originalTitle ?? ""
    }

    func updateName(_ text: String) {
        name = text
        onValidationChange?(canSave)
    }

    func save() throws -> Bool {
        guard canSave else { return false }
        try categories.save(name, replacing: originalTitle)
        return true
    }
}
