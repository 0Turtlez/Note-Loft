//
//  PackageExportPackageMacOS.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/25/25.
//
#if os(OSX)
import SwiftUI
import PencilKit
import AppKit
import os
internal import UniformTypeIdentifiers

private let logger = Logger(subsystem: "com.TurtlezGames.FastNotes", category: "PdfExportPackageMacOS")

func exportNotePackage(note: Note, drawing: PKDrawing, noteContent: String, imageData: Data?) {
    let fileManager = FileManager.default
    
    
    // 1. Create a temporary directory
    guard let tempDirURL = try? fileManager.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: fileManager.temporaryDirectory, create: true) else {
        print("Error: Could not create temporary directory.")
        return
    }
    let packageURL = tempDirURL.appendingPathComponent("\(note.name ?? "Untitled Note").noteexport") // Using a custom extension
    
    do {
        try fileManager.createDirectory(at: packageURL, withIntermediateDirectories: true, attributes: nil)
        
        // 2. Save Text Content
        let textURL = packageURL.appendingPathComponent("content.txt")
        try noteContent.write(to: textURL, atomically: true, encoding: .utf8)
        
        // 3. Save Image Data (if exists)
        if let imgData = imageData {
            // Try to determine image type or default to png
            let imageExtension = imageFileExtension(from: imgData) ?? "png"
            let imageURL = packageURL.appendingPathComponent("image.\(imageExtension)")
            try imgData.write(to: imageURL)
        }
        
        // 4. Save Drawing Data (if exists)
        if note.isDrawing && !drawing.strokes.isEmpty {
            let drawingURL = packageURL.appendingPathComponent("drawing.pk")
            let drawingData = drawing.dataRepresentation()
            try drawingData.write(to: drawingURL)
        }
        
        // 5. Save Metadata
        let metadata = [
            "name": note.name ?? "Untitled Note",
            "dateCreated": ISO8601DateFormatter().string(from: note.dateCreated ?? Date()),
            "dateLastModified": ISO8601DateFormatter().string(from: note.dateLastModified ?? Date()),
            "isDrawing": note.isDrawing
        ] as [String : Any]
        
        let metadataURL = packageURL.appendingPathComponent("metadata.json")
        let metadataJSON = try JSONSerialization.data(withJSONObject: metadata, options: .prettyPrinted)
        try metadataJSON.write(to: metadataURL)
        
        // 6. Present Save Panel
        presentSavePanel(for: packageURL, defaultName: "\(note.name ?? "Untitled Note").noteexport")
        
    } catch {
        print("Error creating note package: \(error)")
        // Clean up temporary directory on failure
        try? fileManager.removeItem(at: tempDirURL)
    }
}

    // Helper to attempt determining image format (basic)
func imageFileExtension(from data: Data) -> String? {
    // Basic magic number check (add more as needed)
    if data.starts(with: [0x89, 0x50, 0x4E, 0x47]) { return "png" } // PNG
    if data.starts(with: [0xFF, 0xD8, 0xFF]) { return "jpg" }       // JPEG
    // ... add checks for GIF, TIFF etc.
    return nil // Default or unknown
}


    // Helper function to show NSSavePanel
func presentSavePanel(for sourceURL: URL, defaultName: String) {
    let savePanel = NSSavePanel()
    savePanel.canCreateDirectories = true
    savePanel.nameFieldStringValue = defaultName
    savePanel.allowedContentTypes = [UTType(filenameExtension: "noteexport")].compactMap { $0 } // Define a UTType for .noteexport if desired for better system integration
    
    savePanel.begin { response in
        guard response == .OK, let destinationURL = savePanel.url else {
            print("Save cancelled or failed.")
            // Clean up the temporary source package if save is cancelled
            try? FileManager.default.removeItem(at: sourceURL.deletingLastPathComponent()) // Remove the parent temp dir
            return
        }
        
        // Move the created package from temp location to the chosen destination
        do {
            // Ensure no file exists at the destination first
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            try FileManager.default.moveItem(at: sourceURL, to: destinationURL)
            print("Successfully exported note package to: \(destinationURL.path)")
        } catch {
            print("Error moving exported package: \(error)")
        }
        // Clean up the temporary parent directory regardless of move success/failure
        try? FileManager.default.removeItem(at: sourceURL.deletingLastPathComponent())
    }
}
#endif
