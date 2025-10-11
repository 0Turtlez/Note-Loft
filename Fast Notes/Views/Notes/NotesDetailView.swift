//
//  NotesDetailView.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/5/25.
//

import SwiftUI
import PencilKit
import CoreData

struct NoteDetailView: View {
    
    @ObservedObject var note: Note
    
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var noteName: String = ""
    @State private var noteContent: String = ""
    
    // State to hold the current drawing
    @State private var drawing = PKDrawing()
    
    // State to hold and manage the tool picker
#if os(iOS)
    @State private var toolPicker = PKToolPicker()
#endif
    
    var body: some View {
        VStack {
            TextField("Note Name", text: $noteName)
                .font(.largeTitle)
                .bold()
                .padding(.horizontal)
#if os(iOS)
            // Use the iOS-specific canvas with its tool picker
            CanvasViewIOS(drawing: $drawing, toolPicker: $toolPicker)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
#else
            // Use the new, interactive macOS canvas
            CanvasViewMac(drawing: $drawing)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .border(Color.gray, width: 1)
                .padding()
#endif
        }
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
        .toolbar {
#if os(iOS)
            ToolbarItem(placement: .topBarTrailing ) {
                Button("Clear") {
                    drawing = PKDrawing()
                }
            }
#else
            ToolbarItem(placement: .primaryAction ) {
                Button("Clear") {
                    drawing = PKDrawing()
                }
            }
#endif
        }
        .padding()
        .navigationTitle("Edit Note")
        .onAppear(perform: loadNoteData)
        .onDisappear(perform: saveNoteData)
    }
    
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
        
        private func saveNoteData() {
            // Delete all existing Stroke objects for this note to prevent duplication.
            if let existingStrokes = note.strokes as? Set<Stroke> {
                for stroke in existingStrokes {
                    viewContext.delete(stroke)
                }
            }
            
            // Loop through the PKDrawing strokes, convert each to Data, and create a new Stroke object.
            for pkStroke in drawing.strokes {
                // Create a new Core Data Stroke object
                 let newStrokeObject = Stroke(context: viewContext)
                 
                 // Create a temporary PKDrawing containing only this single stroke
                 let singleStrokeDrawing = PKDrawing(strokes: [pkStroke])
                 
                 // Convert the temporary drawing to Data and assign it
                 newStrokeObject.data = singleStrokeDrawing.dataRepresentation()
                 
                 // Add the new stroke object to the note's relationship
                 note.addToStrokes(newStrokeObject)
            }
            
            note.name = noteName
            note.content = noteContent
            note.dateLastModified = Date()


            // Save the context if there are any changes.
            if viewContext.hasChanges {
                do {
                    try viewContext.save()
                } catch {
                    print("Failed to save note: \(error.localizedDescription)")
                }
            }
        }
}
