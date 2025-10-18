import Foundation
import CoreData
import Combine
import PencilKit

class CoreDataNoteRepository: NoteRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
    }

    func getNotes() -> AnyPublisher<[Note], Error> {
        let fetchRequest: NSFetchRequest<NoteMO> = NoteMO.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \NoteMO.dateCreated, ascending: false)]

        return Future<[Note], Error> { promise in
            do {
                let result = try self.context.fetch(fetchRequest)
                let notes = result.map { self.toNote(from: $0) }
                promise(.success(notes))
            } catch {
                promise(.failure(error))
            }
        }
        .eraseToAnyPublisher()
    }

    func addNote() -> Result<Note, Error> {
        let newNoteMO = NoteMO(context: context)
        newNoteMO.id = UUID()
        newNoteMO.name = "New Note"
        newNoteMO.content = ""
        newNoteMO.dateCreated = Date()
        newNoteMO.dateLastModified = Date()
        newNoteMO.isFavorited = false

        do {
            try context.save()
            let newNote = toNote(from: newNoteMO)
            return .success(newNote)
        } catch {
            return .failure(error)
        }
    }

    func deleteNote(_ note: Note) -> Result<Void, Error> {
        let fetchRequest: NSFetchRequest<NoteMO> = NoteMO.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", note.id as CVarArg)

        do {
            let result = try context.fetch(fetchRequest)
            if let noteMO = result.first {
                context.delete(noteMO)
                try context.save()
                return .success(())
            } else {
                return .failure(NSError(domain: "CoreDataNoteRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Note not found"]))
            }
        } catch {
            return .failure(error)
        }
    }

    func updateNote(_ note: Note) -> Result<Void, Error> {
        let fetchRequest: NSFetchRequest<NoteMO> = NoteMO.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", note.id as CVarArg)

        do {
            let result = try context.fetch(fetchRequest)
            if let noteMO = result.first {
                noteMO.name = note.name
                noteMO.content = note.content
                noteMO.dateLastModified = Date()
                noteMO.isFavorited = note.isFavorited

                // Update drawing data
                let singleStrokeDrawing = PKDrawing(strokes: note.drawing.strokes)
                noteMO.drawing = singleStrokeDrawing.dataRepresentation()

                try context.save()
                return .success(())
            } else {
                return .failure(NSError(domain: "CoreDataNoteRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Note not found"]))
            }
        } catch {
            return .failure(error)
        }
    }

    private func toNote(from noteMO: NoteMO) -> Note {
        var drawing = PKDrawing()
        if let drawingData = noteMO.drawing {
            do {
                drawing = try PKDrawing(data: drawingData)
            } catch {
                print("Failed to decode drawing data: \(error)")
            }
        }

        return Note(
            id: noteMO.id ?? UUID(),
            name: noteMO.name ?? "",
            content: noteMO.content ?? "",
            dateCreated: noteMO.dateCreated ?? Date(),
            dateLastModified: noteMO.dateLastModified ?? Date(),
            isFavorited: noteMO.isFavorited,
            drawing: drawing
        )
    }
}