//
//  MainMenu.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/23/25.
//

// In MainMenu.swift

import SwiftUI

// Define the custom Notification name in this file instead of FastNotesApp.swift
extension Notification.Name {
    static let exportToPDF = Notification.Name("export-to-pdf")
}

// Create a new struct that conforms to the Commands protocol
struct MainMenu: Commands {
    var body: some Commands {
        CommandGroup(after: .appSettings) {
            Button("Export as PDF...") {
                // Post the notification when the menu item is clicked
                NotificationCenter.default.post(name: .exportToPDF, object: nil)
            }
        }
    }
}
