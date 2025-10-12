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
    
    @StateObject private var viewModel: NotesDetailViewModel
    
    // State to hold and manage the tool picker
#if os(iOS)
    @State private var toolPicker = PKToolPicker()
#endif
    
    init(note: Note){
        self.note = note
        _viewModel = StateObject(wrappedValue: NotesDetailViewModel(note: note))
    }
    
    var body: some View {
        VStack {
            TextField("Note Name", text: $viewModel.noteName)
                .font(.largeTitle)
                .bold()
                .padding(.horizontal)
#if os(iOS)
            // Use the iOS-specific canvas with its tool picker
            CanvasViewIOS(drawing: $viewModel.drawing, toolPicker: $toolPicker)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
#else
            // Use the new, interactive macOS canvas
            CanvasViewMac(drawing: $viewModel.drawing)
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
                    viewModel.clearDrawing()
                }
            }
#else
            ToolbarItem(placement: .primaryAction ) {
                Button("Clear") {
                    viewModel.clearDrawing()
                }
            }
#endif
        }
        .padding()
        .navigationTitle("Edit Note")
        .onDisappear(perform: viewModel.saveNoteData)
    }
    
}
