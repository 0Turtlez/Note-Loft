//
//  NotesDetailView.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/5/25.
//
#if os(iOS)

import SwiftUI
import PencilKit
import CoreData
import PhotosUI
import os

struct NotesDetailViewIOS: View {
    
    // MARK: DEPENDENCIES
    @ObservedObject var note: Note
    
    @StateObject private var viewModel: NotesDetailViewModel
    
    // State to hold and manage the tool picker
    @State private var toolPicker = PKToolPicker()
    
    // State to hold and manage Photo Picker
    @State private var selectedPhoto: PhotosPickerItem? = nil
    
    // State to hold and manage PDF data sharing
    @State private var pdfData: Data?
    
    enum Field {case name, canvas}
    @FocusState private var focusedField: Field?
    
    @State private var triggerCanvasFocus: UUID = UUID()
    
    // Implementing this later
//    @State private var selectedMode: ShareMode = .sendCopy
    
    @State private var isShareSheetPresented = false
    
    
    private let logger = Logger(subsystem: "com.TurtlezGames.FastNotes", category: "NotesDetailViewIOS")
    
    
    private var canvasSize: CGSize {
        let defaultSize = CGSize(width: 800, height: 1200)
        // If the drawing has bounds, use them, otherwise use the default size.
        // The union ensures the canvas is at least the default size.
        let drawingBounds = viewModel.drawing.bounds
        let unionRect = drawingBounds.union(CGRect(origin: .zero, size: defaultSize))
        return unionRect.size
    }
    
    // MARK: INITIALIZATION
    init(note: Note){
        self.note = note
        _viewModel = StateObject(wrappedValue: NotesDetailViewModel(note: note))
    }
    
    // MARK: CONTENT
    var body: some View {
        VStack {
            if note.isDrawing {
                ScrollView([.horizontal, .vertical]) {
                    CanvasView(drawing: $viewModel.drawing, toolPicker: $toolPicker, focusTrigger: $triggerCanvasFocus)
                        .frame(width: canvasSize.width, height: canvasSize.height)
                        .border(Color.gray, width: 1)
                }
            } else {
                if let imageData = viewModel.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .padding()
                }
                ZStack(alignment: .topLeading){
                    TextEditor(text: $viewModel.noteContent )
                        .padding()
                    
                    if viewModel.noteContent.isEmpty {
                        Text("Type something...")
                            .foregroundStyle(Color.secondary)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 26)
                            .allowsHitTesting(false)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear() {
            // Set initial focus when the drawing view appears
            if note.isDrawing {
                focusedField = .canvas
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1){
                    triggerCanvasFocus = UUID()
                }
            }
        }
        .onDisappear {
            logger.log("Note Disapeared. Saving Data")
            viewModel.saveNoteData()
        }
        .toolbar {
            ToolbarItem (placement: .principal) {
                // Title
                ZStack() {
                    TextField(viewModel.noteName, text: $viewModel.noteName)
                        .focused($focusedField, equals: .name)
                        .multilineTextAlignment(.center)
                    
                    if viewModel.noteName.isEmpty {
                        Text("Type note name...")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .foregroundStyle(Color.secondary)
                            .allowsHitTesting(false)
                    }
                }
            }
            
            ToolbarItemGroup(placement: .topBarTrailing) {
                if !note.isDrawing {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Image(systemName: "photo")
                    }
                }
                
                if note.isDrawing {
                    Button {
                        focusedField = .canvas
                        triggerCanvasFocus = UUID()
                        logger.log("Show Tools buttons tapped, setting focus to canvas")
                    } label : {
                        Image(systemName: "pencil.tip.crop.circle")
                    }
                }
                
                // Add Comonent Menu, will implement these features once i add Z layering
//                Menu {
//                    Button(action: {}){
//                        Label("Drawing", systemImage: "pencil.and.scribble")
//                    }
//                    Button(action: {}){
//                        Label("Text", systemImage: "textformat")
//                    }
//                    Button(action: {}){
//                        Label("Image", systemImage: "photo")
//                    }
//                } label: {
//                    Image(systemName: "plus")
//                }
                
                // Share // re implement after publishing v1.0
//                Menu {
//                    Button {
//                        logger.log("'Export as PDF' button tapped.")
//                        // No 'if let' needed here since the function returns non-optional Data
//                        let data = viewModel.generatePDFData()
//                        self.pdfData = data
//                        self.isShareSheetPresented = true
//                        logger.log("PDF data generated, presenting share sheet.")
//                    } label: {
//                        Label("Export as PDF", systemImage: "doc.text")
//                    }
//                    // No tts yet, this will likely be on the backlog for a bit lwk
////                    Button(action: {}){
////                        Label("Text to Speech", systemImage: "speaker")
////                    }
//                    
//                } label: {
//                    Image(systemName: "square.and.arrow.up")
//                }
                // Will implement this once I have a much more robust feature set
//                Button(action: {}){
//                    Label("More Options", systemImage: "ellipsis")
//                }
            }
        }
        .onChange(of: focusedField) { _, newValue in
            if newValue == .canvas {
                // If SwiftUI state says canvas should be focused, trigger the UIViewRepresentable
                triggerCanvasFocus = UUID()
                logger.log("FocusField changed to canvas, triggering focus.")
            } else if newValue == .name {
                // Optional: Could attempt to hide toolpicker if name field focused, but tricky
                logger.log("FocusField changed to name.")
            } else {
                logger.log("FocusField changed to nil.")
                // Optionally resign first responder if focus is lost entirely?
            }
        }
        .onChange(of: selectedPhoto) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    viewModel.imageData = data
                }
            }
        }
        .sheet(isPresented: $isShareSheetPresented) {
            // This check is crucial. Only create the ActivityViewController if pdfData is valid.
            if let pdfData = pdfData {
                ActivityViewController(pdfData: pdfData, noteName: viewModel.noteName)
            }
        }
    }
        

    }

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let fetchRequest: NSFetchRequest<Note> = Note.fetchRequest()
    
    if let sampleNote = try? context.fetch(fetchRequest).first {
        NavigationStack{
            NotesDetailView(note: sampleNote)
                .environment(\.managedObjectContext, context)
        }
    } else {
        Text("Failed to create preview: Could not fetch sample note.")
    }
}


//enum ShareMode {
//    case sendCopy, collaborate
//}

#endif
