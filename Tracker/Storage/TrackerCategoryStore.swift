import CoreData

final class TrackerCategoryStore {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    // Новая категория сохраняется вместе с первой привычкой.
    func findOrCreateCategory(title: String) throws -> TrackerCategoryCoreData {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "title == %@", title)
        request.fetchLimit = 1
        if let category = try context.fetch(request).first { return category }

        let category = TrackerCategoryCoreData(context: context)
        category.title = title
        return category
    }
}
