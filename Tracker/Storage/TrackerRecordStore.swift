import CoreData

final class TrackerRecordStore: NSObject, NSFetchedResultsControllerDelegate {

    private enum StoreError: Error {
        case trackerNotFound
    }

    var onChange: (() -> Void)?
    private let controller: NSFetchedResultsController<TrackerRecordCoreData>

    init(context: NSManagedObjectContext) {
        let request = TrackerRecordCoreData.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
        request.relationshipKeyPathsForPrefetching = ["tracker"]
        controller = NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        super.init()
        controller.delegate = self
    }

    var completedCount: Int { controller.fetchedObjects?.count ?? 0 }

    var records: [TrackerRecord] {
        controller.fetchedObjects?.compactMap { object in
            guard let id = object.tracker?.id, let date = object.date else { return nil }
            return TrackerRecord(trackerID: id, date: date)
        } ?? []
    }

    func fetchRecords() throws {
        try controller.performFetch()
    }

    func toggle(_ record: TrackerRecord) throws {
        let context = controller.managedObjectContext
        let records = TrackerRecordCoreData.fetchRequest()
        records.predicate = NSPredicate(
            format: "tracker.id == %@ AND date == %@", record.trackerID as NSUUID, record.date as NSDate
        )
        records.fetchLimit = 1
        if let existing = try context.fetch(records).first {
            context.delete(existing)
        } else {
            let request = TrackerCoreData.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", record.trackerID as NSUUID)
            request.fetchLimit = 1
            guard let tracker = try context.fetch(request).first else { throw StoreError.trackerNotFound }
            let object = TrackerRecordCoreData(context: context)
            object.tracker = tracker
            object.date = record.date
        }
        try context.saveChanges()
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        onChange?()
    }
}
