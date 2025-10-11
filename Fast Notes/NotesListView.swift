import SwiftUI
import CoreData

struct NotesListView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Note.dateCreated, ascending: false)],
        animation: .default)
    private var notes: FetchedResults<Note>

    @State private var searchText = ""
    @State private var viewMode: ViewMode = .list
        
    var body: some View {
        NavigationStack {
            List {
                ForEach(notes) { note in
                    NavigationLink(destination: NoteDetailView(note: note)) {
                        VStack(alignment: .leading) {
                            Text(note.name ?? "Untitled Note")
                                .font(.headline)
                            Text((note.content ?? "").prefix(20))
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                    #if os(macOS)
                    .contextMenu{
                        Button("Delete", role: .destructive){
                            delete(note: note)
                        }
                    }
                    #endif
                }
                .onDelete(perform:deleteNotes)

            }
            .searchable(text: $searchText)
            .navigationTitle("Notes")
            .onChange(of: searchText) { oldValue, newValue in
                updatePredicate(with: newValue)
            }
            .toolbar{
                #if os(macOS)
                ToolbarItemGroup(placement: .primaryAction) {
                    Button(action: addNote) {
                        Label("Add Note", systemImage: "plus")
                    }

                    Picker("View Mode", selection: $viewMode) {
                        Label("List", systemImage: "list.bullet").tag(ViewMode.list)
                        Label("Grid", systemImage: "square.grid.2x2").tag(ViewMode.grid)
                    }
                    .pickerStyle(.segmented)
                }
                #else
                ToolbarItem() {
                    EditButton()
                }

                ToolbarItemGroup(){
                    Button(action: addNote) {
                        Label("Add Note", systemImage: "plus")
                    }
                }
                #endif
            }
        }
    }
    
    private func updatePredicate(with searchText: String) {
        if searchText.isEmpty {
            notes.nsPredicate = nil
        } else {
            let predicate = NSPredicate(
                format: "name CONTAINS[c] %@ or content CONTAINS[c] %@",
                searchText, searchText
            )
            notes.nsPredicate = predicate
        }
    }
    
    private func addNote(){
        withAnimation {
            let newNote = Note(context: viewContext)
            newNote.id = UUID()
            newNote.name = "New Note"
            newNote.content = ""
            newNote.dateCreated = Date()
            newNote.dateLastModified = Date()
            newNote.isFavorited = false

            saveContext()
        }
    }
    
    private func delete(note: Note) {
        withAnimation {
            viewContext.delete(note)
            saveContext()
        }
    }

    private func deleteNotes(offsets: IndexSet) {
        withAnimation {
            offsets.map { notes[$0] }.forEach(viewContext.delete)
            saveContext()
        }
    }
        
    // Function to save changes
    private func saveContext() {
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
}


