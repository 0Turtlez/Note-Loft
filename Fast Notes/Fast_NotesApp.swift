//
//  Fast_NotesApp.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/2/25.
//

import SwiftUI
import CoreData

@main
struct Fast_NotesApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
