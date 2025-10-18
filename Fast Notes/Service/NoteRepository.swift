import Foundation
import Combine

protocol NoteRepository {
    func getNotes() -> AnyPublisher<[Note], Error>
    func addNote() -> Result<Note, Error>
    func deleteNote(_ note: Note) -> Result<Void, Error>
    func updateNote(_ note: Note) -> Result<Void, Error>
}