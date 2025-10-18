import Foundation
import SwiftUI
import Combine
import PencilKit

class NotesDetailViewModel: ObservableObject {
    
    // MARK: Dependencies
    private let noteRepository: NoteRepository
    @Published var note: Note
    
    // MARK: Published Properties
    @Published var noteName: String
    @Published var noteContent: String
    @Published var drawing: PKDrawing
    
    // MARK: Initialization
    init(note: Note, noteRepository: NoteRepository = CoreDataNoteRepository()) {
        self.note = note
        self.noteRepository = noteRepository
        
        // Initialize published properties with the note's data
        self.noteName = note.name
        self.noteContent = note.content
        self.drawing = note.drawing
    }
    
    // MARK: Actions
    func saveNoteData() {
        var updatedNote = note
        updatedNote.name = noteName
        updatedNote.content = noteContent
        updatedNote.drawing = drawing
        updatedNote.dateLastModified = Date()
        
        let result = noteRepository.updateNote(updatedNote)
        if case .failure(let error) = result {
            print("Error saving note: \(error.localizedDescription)")
        }
    }
    
    func clearDrawing() {
        self.drawing = PKDrawing()
    }
}
