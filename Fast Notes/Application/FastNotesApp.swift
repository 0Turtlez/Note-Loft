//
//  main.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/4/25.
//

import SwiftUI
import CoreData
import Combine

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
        .commands {
            ToolBarCommands()
        }
    }
}


struct ToolBarCommands: Commands {
    
    var body: some Commands {
        CommandGroup(before: .systemServices) {
            Button("Check for Updates") {  }
        }
        // Reimplement after publishing v1.0
//        CommandGroup(after: .newItem) {
//            Menu("Export") {
//                Button("PDF"){
//                    NotificationCenter.default.post(name: .exportToPDF, object: nil)
//                }
//            }
//        }
        
        CommandGroup(replacing: .help) {
            Button("User Manual") {  }
        }
        
        CommandMenu("Insert") {
            Button("Insert Image", systemImage: "photo") {
                NotificationCenter.default.post(name: .insertImage, object: nil)
            }
            .keyboardShortcut("i", modifiers: [.command, .shift])
        }
    }
}

extension Notification.Name {
    static let insertImage = Notification.Name("insert-image-shortcut")
    static let insertText = Notification.Name("insert-text-shortcut")
    static let insertFile = Notification.Name("insert-file-shortcut")
}


#Preview {
    NotesListView()
}
