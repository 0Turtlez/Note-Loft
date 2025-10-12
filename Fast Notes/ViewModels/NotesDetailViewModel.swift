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

class NotesDetailViewModel: NSObject, ObservableObject {
    
    // MARK: Dependenies
    private let viewContext: NSManagedObjectContext
    private let note: Note
    
    @Published var noteName: String = ""
    @Published var noteContent: String = ""
    @Published var drawing: PKDrawing = PKDrawing()
    
    init(note: Note, context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.note = note
        self.viewContext = context
        
        super.init()
        
        // Load data when viewmodel is created
        loadNoteData()
    }
    
    // MARK: Data Loading
    private func loadNoteData() {
        self.noteName = note.name ?? ""
        self.noteContent = note.content ?? ""
        
        // Load individual strokes and assemble the drawing
        if let strokeDataSet = note.strokes as? Set<Stroke> {
            var strokes = [PKStroke]()
            for strokeData in strokeDataSet {
                if let data = strokeData.data {
                    do {
                        // Create a PKDrawing from the data, which contains just one stroke
                        let singleStrokeDrawing = try PKDrawing(data: data)
                        // Extract that single stroke and add it to our array
                        if let stroke = singleStrokeDrawing.strokes.first {
                            strokes.append(stroke)
                        }
                    } catch {
                        print("Failed to decode stroke: \(error.localizedDescription)")
                    }
                }
            }
            self.drawing = PKDrawing(strokes: strokes)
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
        note.name = noteName
        note.content = noteContent
        note.dateLastModified = Date()


        // 4.  Save the context if there are any changes.
        if viewContext.hasChanges {
            do {
                try viewContext.save()
            } catch {
                print("Failed to save note: \(error.localizedDescription)")
            }
        }
    }
    
    // Clears the drawing
    func clearDrawing() {
        self.drawing = PKDrawing()
    }
}
