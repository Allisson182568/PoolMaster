import Foundation
import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "PoolMaster") // nome do .xcdatamodeld
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved Core Data error \(error), \(error.userInfo)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    // MARK: - Preview Support
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext

        // Dados de exemplo opcionais (para visualização)
        let sampleItem = InventoryItem(context: viewContext)
        sampleItem.id = UUID()
        sampleItem.name = "Cloro Granulado"
        sampleItem.unitPrice = 25.0
        sampleItem.unitQuantity = 1000.0
        sampleItem.stockQuantity = 4.0

        do {
            try viewContext.save()
        } catch {
            print("Erro ao salvar dados de preview: \(error.localizedDescription)")
        }
        return controller
    }()
}
