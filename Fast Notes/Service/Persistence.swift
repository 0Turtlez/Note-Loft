//
//  Persistence.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/2/25.
//

import CoreData
import Combine

struct PersistenceController {
    static let shared = PersistenceController()
    
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        
        // SAMPLE NOTE 
        let sampleNote = Note(context: viewContext)
        sampleNote.name = "Sample Note"
        sampleNote.content = "This is a sample note."
        sampleNote.isDrawing = true
        
        do {
            try viewContext.save()
        } catch {
            let nsERror = error as NSError
            fatalError("Unresolved error \(nsERror), \(nsERror.userInfo)")
        }
        return result
    }()

    let container: NSPersistentCloudKitContainer
    
    
    init(inMemory: Bool = false) {
        container = NSPersistentCloudKitContainer(name: "Fast_Notes")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        
        guard let description = container.persistentStoreDescriptions.first else {
            fatalError("###< Persistence Controller >### Failed to retrieve a persistent store description.")
        }
        description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        
        description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyStoreTrumpMergePolicy
    }
}
