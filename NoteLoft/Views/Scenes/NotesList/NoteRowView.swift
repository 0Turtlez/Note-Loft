//
//  NoteRowView.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/25/25.
//

import SwiftUI
import CoreData

struct NoteRowView: View {
    @ObservedObject var note: Note

    var body: some View {
        NavigationLink(destination: NotesDetailView(note: note)) {
            VStack(alignment: .leading) {
                HStack (){

                    if note.isDrawing {
                        Image(systemName: "pencil.and.scribble")
                    } else {
                        Image(systemName: "textformat")
                    }
                    Text(note.name ?? "Untitled Note")
                        .font(.headline)
                    
                    Spacer()
                    
                    if let lastModified = note.dateLastModified {
                                Text(lastModified.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundColor(.gray)
                    }
                }
                Text((note.content ?? "").prefix(20))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)

            }
            // This .id() is likely not needed anymore with this change,
            // but it doesn't hurt to leave it.
            .id(note.dateLastModified)
        }
    }
}
