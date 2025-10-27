//
//  NotesDetailViewMac.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/20/25.
//
#if os(OSX)

import SwiftUI
import PencilKit
import CoreData
import os
internal import UniformTypeIdentifiers

struct NotesDetailViewMac: View {
    
    // MARK: DEPENDECIES
    
    @ObservedObject var note: Note
    @StateObject private var viewModel: NotesDetailViewModel
    @FocusState private var isEditorFocused: Bool
    private let logger = Logger(subsystem: "com.TurtlezGames.FastNotes", category: "NotesDetailViewMac")
    // File Importer
    @State private var showImageImporter = false
    
    // Canvas config
    private var canvasSize: CGSize {
        let defaultSize = CGSize(width: 800, height: 1200)
        let drawingBounds = viewModel.drawing.bounds
        // Only use drawing bounds if they are valid
        let validBounds = (!drawingBounds.isEmpty && drawingBounds.width > 0 && drawingBounds.height > 0) ? drawingBounds : CGRect(origin: .zero, size: defaultSize)
        let unionRect = validBounds.union(CGRect(origin: .zero, size: defaultSize))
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
                    TextField(viewModel.noteName.isEmpty ? "Untitled Note" : viewModel.noteName, text: $viewModel.noteName)

                    CanvasView(drawing: $viewModel.drawing)
                        .frame(width: canvasSize.width, height: canvasSize.height)
                        .border(Color.gray, width: 1)
                }
            } else {
                if let imageData = viewModel.imageData, let nsImage = NSImage(data: imageData) {
                    Image(nsImage: nsImage)
                        .resizable()
                        .scaledToFit()
                        .padding()
                }

                // Note Name
                TextField(viewModel.noteName.isEmpty ? "Untitled Note" : viewModel.noteName, text: $viewModel.noteName)

                // Notes Content
                ZStack(alignment: .topLeading) {
                    // Later implement proper place holder text, but rn just smart focusing will have to suffice
                    
                    TextEditor(text: $viewModel.noteContent )
                        .scrollContentBackground(.hidden)
                        .padding(.top, 5)
                        .padding(.leading, 5)
                        .focused($isEditorFocused)

                }
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear() {
            if viewModel.noteContent.isEmpty {
                isEditorFocused = true
            }
        }
        .onDisappear {
            logger.log("Note Disapeared. Saving Data")
            viewModel.saveNoteData()
        }
        .toolbar {
        }
        .onReceive(NotificationCenter.default.publisher(for: .exportToPDF)) { _ in
            logger.log("Recieved 'Export to PDF' command. Trigger PDF export.")
            let pdfData = viewModel.generatePDFData()
            
            // Call the save panel helper from the exporter
            NotePDFExporterMacOS.showSavePanel(for: pdfData, defaultName: viewModel.noteName.isEmpty ? "Untitled Note" : viewModel.noteName)
            
        }
        .onReceive(NotificationCenter.default.publisher(for: .insertImage)) { _ in
            logger.log("Received 'Insert Image' shortcut. Triggering Mac image selection.")
            if !note.isDrawing {
                showImageImporter = true
            } else {
                logger.log("Cannot insert image into note on macOS.")
            }
        }
        .fileImporter(
            isPresented: $showImageImporter,
            allowedContentTypes: [.image],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else {
                    logger.error("Image importer succeeded but returned no URL.")
                    return
                }
                // Securely access the file
                let gotAccess = url.startAccessingSecurityScopedResource()
                guard gotAccess else {
                    logger.error("Failed to gain secure access to the selected image URL: \(url.path)")
                    return
                }
                // Load the image data
                do {
                    let imageData = try Data(contentsOf: url)
                    viewModel.imageData = imageData
                    logger.log("Successfully loaded image data.")
                } catch {
                    logger.error("Error loading image data URL \(url.path): \(error.localizedDescription)")
                    // optionally show error alert
                }
                
                // Release sercurity access
                url.stopAccessingSecurityScopedResource()
                
            case .failure(let error):
                logger.error("Image importer failed: \(error.localizedDescription)")
            }
        }
        
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let fetchRequest: NSFetchRequest<Note> = Note.fetchRequest()
    
    if let sampleNote = try? context.fetch(fetchRequest).first {
        NotesDetailViewMac(note: sampleNote)
            .environment(\.managedObjectContext, context)
    } else {
        Text("Failed to create preview: Could not fetch sample note.")
    }
}

#endif


// https://developer.apple.com/documentation/SwiftUI/Building-and-customizing-the-menu-bar-with-SwiftUI

