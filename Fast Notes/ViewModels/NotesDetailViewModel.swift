//
//  NotesDetailViewModel.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/11/25.
//  This class handles all business and data fetching logic for NotesDetailView.

import Foundation
import CoreData
import SwiftUI
import Combine
import PencilKit
import PDFKit
import os

class NotesDetailViewModel: NSObject, ObservableObject {
    
    // MARK: Dependenies
    private let viewContext: NSManagedObjectContext
    private let note: Note
    
    private let logger = Logger(subsystem: "com.TurtlezGames.FastNotes", category: "NotesDetailViewModel")
    
    @Published var noteName: String = ""
    @Published var noteContent: String = ""
    @Published var drawing: PKDrawing = PKDrawing()
    @Published var imageData: Data? = nil
    @Published var hasUnsavedChanges: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    private var isLoading = false
    
    private var isSavingLocally = false
    
    init(note: Note, context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.note = note
        self.viewContext = context
        
        super.init()
        
        logger.log("NotesDetailViewModel: Initializing for note '\(note.name ?? "Untitled")'")
        
        // Initial data load
        loadNoteData()
        
        Publishers.CombineLatest4($noteName, $noteContent, $drawing, $imageData)
            .dropFirst()
        // Find the right balance here, 1.5 seems to work really well, but maybe we can push it down, rn 0.5 does not work (atleast consistent)
            .debounce(for: 1.5, scheduler: RunLoop.main)
            .sink { [weak self] _, _, _, _ in
                guard let self = self, !self.isLoading else { return }
                
                print("Autosaving note...")
                self.saveNoteData()
            }
            .store(in: &cancellables)
        
        note.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.loadNoteData()
            }
            .store(in: &cancellables)
    }
    
    // MARK: PDF generation
    public func generatePDFData() -> Data {
        logger.log("Starting PDF generation...")
        
        #if os(iOS)
        let data = note.isDrawing ? generateDrawingPDF_iOS() : generateTextPDF_iOS()
        #else
        let data = NotePDFExporterMacOS.generatePDFData(for: self.note, drawing: self.drawing, content: self.noteContent, imageData: self.imageData)
        #endif
        
        // Use KB for logging, as it's more readable than bytes
        let pdfSizeKB = Double(data.count) / 1024.0
        logger.log("PDF generation successful. Size: \(String(format: "%.2f", pdfSizeKB)) KB")
       
        return data
    }
    
    #if os(iOS)
    private func generateDrawingPDF_iOS() -> Data {
        logger.log("Generating PDF from drawing.")
        let pdfRenderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 842)) // Standard A4 size
        return pdfRenderer.pdfData { context in
            context.beginPage()
            
            let drawingBounds = drawing.bounds // Get actual bounds of drawing
            // Render the drawing into an image
            let image = drawing.image(from: drawingBounds, scale: 1.0)
            
            // use drawing bounds directly
            let drawRect = CGRect(x: 20, y: 20, width: drawingBounds.width, height: drawingBounds.height)
            // Draw the image onto the PDF page
            image.draw(in: drawRect)
        }
    }
    
    private func generateTextPDF_iOS() -> Data {
        logger.log("Generating PDF from text content.")
        let pdfRenderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 842)) // Standard A4 size
        
        return pdfRenderer.pdfData { context in
            context.beginPage()
            
            // Create an attributed string to draw
            let attributes = [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 12)]
            let attributedText = NSAttributedString(string: self.noteContent, attributes: attributes)
            
            // Draw the text in a defined rectangle on the page
            let textRect = CGRect(x: 20, y: 20, width: 555, height: 802)
            attributedText.draw(in: textRect)
        }
    }
    #endif
    
    // MARK: Data Loading
    private func loadNoteData() {
        self.isLoading = true
        
        if self.isSavingLocally {
            print("Skipping load of @Published properties due to loacl save/merge")
            DispatchQueue.main.async {
                self.isLoading = false
            }
            return
        }
        
        let newName = note.name ?? ""
        if self.noteName != newName {
            self.noteName = newName
        }
        
        let newContent = note.content ?? ""
        if self.noteContent != newContent {
            self.noteContent = newContent
        }
        
        if self.imageData != note.imageData {
            self.imageData = note.imageData
        }
        
        // Load individual strokes and assemble the drawing
        if let strokeDataSet = note.strokes as? Set<Stroke> {
            var newStrokes = [PKStroke]()
            for strokeData in strokeDataSet {
                if let data = strokeData.data {
                    do {
                        let singleStrokeDrawing = try PKDrawing(data: data)
                        if let stroke = singleStrokeDrawing.strokes.first {
                            newStrokes.append(stroke)
                        }
                    } catch {
                        print("Failed to decode stroke: \(error.localizedDescription)")
                    }
                }
            }
            let newDrawing = PKDrawing(strokes: newStrokes)
            if self.drawing.dataRepresentation() != newDrawing.dataRepresentation() {
                self.drawing = newDrawing
            }
        }
        
        DispatchQueue.main.async {
            self.hasUnsavedChanges = false
            self.isLoading = false
        }
    }
        
    public func saveNoteData() {
        // 1. Delete all existing Stroke objects for this note to prevent dulication
        if let existingStrokes = note.strokes as? Set<Stroke> {
            for stroke in existingStrokes {
                viewContext.delete(stroke)
            }
        }
        
        // 2. Convert each PKStroke back into a Core Data Stroke entity
        for pkStroke in drawing.strokes {
            let newStrokeObject = Stroke(context: viewContext)
            let singleStrokeDrawing = PKDrawing(strokes: [pkStroke])
            newStrokeObject.data = singleStrokeDrawing.dataRepresentation()
            note.addToStrokes(newStrokeObject)
        }
        
        // 3. Update Note's scalar properties with the current ViewModel State
        logger.log("saveNoteData: Preparing to save.")
        logger.log("saveNoteData: Current @Published noteName is: '\(self.noteName)'")
        logger.log("saveNoteData: Core Data note.name *before* change is: '\(self.note.name ?? "nil")'")
        
        note.name = noteName
        note.content = noteContent
        note.imageData = imageData
        note.dateLastModified = Date()

        logger.log("saveNoteData: Core Data note.name *after* change is: '\(self.note.name ?? "nil")'")

        // 4.  Save the context if there are any changes.
        if viewContext.hasChanges {
            logger.log("saveNoteData: viewContext.hasChanges is TRUE. Attempting save...")
            do {
                self.isSavingLocally = true
                
                try viewContext.save()
                logger.log("saveNoteData: Autosave successful, triggering CloudKit sync.")
                
                DispatchQueue.main.async {
                    
                    self.isSavingLocally = false
                    self.hasUnsavedChanges = false
                }
            } catch {
                logger.error("saveNoteData: Failed to save note: \(error.localizedDescription)")
                
                DispatchQueue.main.async {
                    self.isSavingLocally = false
                }
            }
        } else {
            logger.log("saveNoteData: viewContext.hasChanges is FALSE. Skipping save.")
        }
    }
    
    // Add new component
    func addNewComponent() {
        print("Open Menu")
    }
}
