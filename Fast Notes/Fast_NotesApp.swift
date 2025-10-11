//
//  main.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/4/25.
//

import SwiftUI
import CoreData

@main
struct FastNotesApp: App {
    
    #if os(iOS)
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    #else
    @NSApplicationDelegateAdaptor(NSAppDelegate.self) var appDelegate
    #endif

    @State private var viewMode: ViewMode = .list
    var body: some Scene {
        WindowGroup {
            NotesListView()
                .environment(\.managedObjectContext, PersistenceController.shared.container.viewContext)
        }
    }
}

#Preview {
    NotesListView()
}
