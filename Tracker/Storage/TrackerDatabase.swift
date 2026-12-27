import CoreData

final class TrackerDatabase {

    static let shared = TrackerDatabase()

    private static let modelName = "TrackerModel"
    private static let model: NSManagedObjectModel = {
        guard let url = Bundle.main.url(forResource: modelName, withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: url) else {
            preconditionFailure("В приложении отсутствует модель \(modelName)")
        }
        return model
    }()

    let trackerStore: TrackerStore
    let categoryStore: TrackerCategoryStore
    let recordStore: TrackerRecordStore

    private let container: NSPersistentContainer
    private var loadError: Error?

    init(inMemory: Bool = false) {
        let container = NSPersistentContainer(name: Self.modelName, managedObjectModel: Self.model)
        if inMemory {
            container.persistentStoreDescriptions.first?.type = NSInMemoryStoreType
        }
        #if DEBUG
        if let identifier = ProcessInfo.processInfo.environment["TRACKER_UI_TEST_STORE"],
           let id = UUID(uuidString: identifier) {
            container.persistentStoreDescriptions.first?.url = FileManager.default.temporaryDirectory
                .appendingPathComponent("\(id).sqlite")
        }
        #endif
        self.container = container
        let context = container.viewContext
        categoryStore = TrackerCategoryStore(context: context)
        trackerStore = TrackerStore(context: context, categoryStore: categoryStore)
        recordStore = TrackerRecordStore(context: context)
        container.loadPersistentStores { [weak self] _, error in
            self?.loadError = error
        }
    }

    func fetchData() throws {
        if let loadError { throw loadError }
        try trackerStore.fetchTrackers()
        try recordStore.fetchRecords()
    }
}

extension NSManagedObjectContext {
    func saveChanges() throws {
        do {
            try save()
        } catch {
            rollback()
            throw error
        }
    }
}
