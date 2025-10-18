import Foundation
import SwiftUI
import Combine

class NotesListViewModel: ObservableObject {
    
    // MARK: Dependencies
    private let noteRepository: NoteRepository
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: Published Properties
    @Published var notes: [Note] = []
    @Published var searchText: String = ""
    
    // MARK: Initialization
    init(noteRepository: NoteRepository = CoreDataNoteRepository()) {
        self.noteRepository = noteRepository
        
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] searchText in
                self?.fetchNotes(with: searchText)
            }
            .store(in: &cancellables)

        fetchNotes()
    }
    
    // MARK: Data Fetching
    private func fetchNotes(with searchText: String = "") {
        noteRepository.getNotes()
            .receive(on: DispatchQueue.main)
            .map { notes in
                if searchText.isEmpty {
                    return notes
                } else {
                    return notes.filter {
                        $0.name.localizedCaseInsensitiveContains(searchText) ||
                        $0.content.localizedCaseInsensitiveContains(searchText)
                    }
                }
            }
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    print("Error fetching notes: \(error.localizedDescription)")
                }
            }, receiveValue: { [weak self] fetchedNotes in
                self?.notes = fetchedNotes
            })
            .store(in: &cancellables)
    }
    
    // MARK: Actions
    func addNote() {
        let result = noteRepository.addNote()
        if case .success(let newNote) = result {
            notes.insert(newNote, at: 0)
        }
    }
    
    func delete(note: Note) {
        let result = noteRepository.deleteNote(note)
        if case .success = result {
            if let index = notes.firstIndex(of: note) {
                notes.remove(at: index)
            }
        }
    }
    
    func deleteNotes(offsets: IndexSet) {
        let notesToDelete = offsets.map { notes[$0] }
        for note in notesToDelete {
            delete(note: note)
        }
    }
}
