//
//  PersistenceController.swift
//  CameraPlus
//
//  Created by Roy Dimapilis on 10/4/25.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "CameraPlus")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    // Preview helper
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        // Empty preview for now - will add sample data once model is confirmed
        return controller
    }()
}
