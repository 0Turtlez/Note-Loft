import Foundation
import PencilKit

struct Note: Identifiable, Hashable {
    let id: UUID
    var name: String
    var content: String
    var dateCreated: Date
    var dateLastModified: Date
    var isFavorited: Bool
    var drawing: PKDrawing
}