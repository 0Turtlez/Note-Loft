import SwiftUI
import CoreData

struct NotesListView: View {
    @StateObject private var viewModel = NotesListViewModel()
    
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var viewMode: ViewMode = .list
        
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.notes) { note in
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
                            viewModel.delete(note: note)
                        }
                    }
                    #endif
                }
                .onDelete(perform:viewModel.deleteNotes)

            }
            .searchable(text: $viewModel.searchText)
            .navigationTitle("Notes")
            .onChange(of: viewModel.searchText) { oldValue, newValue in
                viewModel.updatePredicate(with: newValue)
            }
            .toolbar{
                #if os(macOS)
                ToolbarItemGroup(placement: .primaryAction) {
                    Button(action: viewModel.addNote) {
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
                    Button(action: viewModel.addNote) {
                        Label("Add Note", systemImage: "plus")
                    }
                }
                #endif
            }
        }
    }
}


