import CoreData

final class TrackerCategoryStore {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    var onRename: (() throws -> Void)?

    func titles() throws -> [String] {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
        return try context.fetch(request).compactMap(\.title)
    }

    func save(title: String, replacing oldTitle: String?) throws {
        let category = try oldTitle.map { try existingCategory(title: $0) }
            ?? TrackerCategoryCoreData(context: context)
        category.title = title
        try context.saveChanges()
        // Изменение связанного объекта не обновляет секции трекеров автоматически.
        if oldTitle != nil { try onRename?() }
    }

    func delete(title: String) throws {
        context.delete(try existingCategory(title: title))
        try context.saveChanges()
    }

    private func existingCategory(title: String) throws -> TrackerCategoryCoreData {
        guard let category = try findCategory(title: title) else {
            throw CocoaError(.managedObjectReferentialIntegrity)
        }
        return category
    }

    private func findCategory(title: String) throws -> TrackerCategoryCoreData? {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "title == %@", title)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func findOrCreateCategory(title: String) throws -> TrackerCategoryCoreData {
        if let category = try findCategory(title: title) { return category }
        let category = TrackerCategoryCoreData(context: context)
        category.title = title
        return category
    }
}
