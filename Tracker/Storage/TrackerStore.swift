import CoreData
import UIKit

final class TrackerStore: NSObject, NSFetchedResultsControllerDelegate {

    var onChange: (() -> Void)?

    private let categoryStore: TrackerCategoryStore
    private let controller: NSFetchedResultsController<TrackerCoreData>

    init(context: NSManagedObjectContext, categoryStore: TrackerCategoryStore) {
        self.categoryStore = categoryStore
        let request = TrackerCoreData.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "category.title", ascending: true),
            NSSortDescriptor(key: "createdAt", ascending: true)
        ]
        controller = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: "category.title",
            cacheName: nil
        )
        super.init()
        controller.delegate = self
        categoryStore.onRename = { [weak self] in
            try self?.fetchTrackers()
            self?.onChange?()
        }
    }

    var categories: [TrackerCategory] {
        controller.sections?.compactMap { section in
            guard let objects = section.objects as? [TrackerCoreData] else { return nil }
            return TrackerCategory(title: section.name, trackers: objects.compactMap(\.tracker))
        } ?? []
    }

    func fetchTrackers() throws {
        try controller.performFetch()
    }

    func add(_ tracker: Tracker, categoryTitle: String) throws {
        let context = controller.managedObjectContext
        let category = try categoryStore.findOrCreateCategory(title: categoryTitle)
        let object = TrackerCoreData(context: context)
        object.id = tracker.id
        object.createdAt = Date()
        object.update(from: tracker, category: category)
        try context.saveChanges()
    }

    func update(_ tracker: Tracker, categoryTitle: String) throws {
        let object = try existingTracker(id: tracker.id)
        let category = try categoryStore.findOrCreateCategory(title: categoryTitle)
        object.update(from: tracker, category: category)
        try controller.managedObjectContext.saveChanges()
    }

    func togglePin(id: UUID) throws {
        let object = try existingTracker(id: id)
        object.isPinned.toggle()
        try controller.managedObjectContext.saveChanges()
    }

    func delete(id: UUID) throws {
        let context = controller.managedObjectContext
        context.delete(try existingTracker(id: id))
        try context.saveChanges()
    }

    private func existingTracker(id: UUID) throws -> TrackerCoreData {
        let request = TrackerCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as NSUUID)
        request.fetchLimit = 1
        guard let object = try controller.managedObjectContext.fetch(request).first else {
            throw CocoaError(.managedObjectReferentialIntegrity)
        }
        return object
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        onChange?()
    }
}

private extension TrackerCoreData {
    func update(from tracker: Tracker, category: TrackerCategoryCoreData) {
        name = tracker.name
        emoji = tracker.emoji
        colorRGB = tracker.color.rgb
        schedule = tracker.schedule.reduce(0) { $0 | $1.scheduleBit }
        self.category = category
    }

    var tracker: Tracker? {
        guard let id, let name, let emoji else { return nil }
        let days = Weekday.allCases.filter { schedule & $0.scheduleBit != 0 }
        return Tracker(id: id, name: name, color: UIColor(rgb: colorRGB), emoji: emoji, schedule: Set(days), isPinned: isPinned)
    }
}

private extension Weekday {
    var scheduleBit: Int16 { 1 << (rawValue - 1) }
}
