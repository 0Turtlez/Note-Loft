import SwiftUI
import CoreData

#if os(OSX)

struct NotesListViewMac: View {
    @StateObject private var viewModel = NotesListViewModel()
    
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var viewMode: ViewMode = .list
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.notes) { note in
                    NoteRowView(note: note)
                    .contextMenu{
                        Button("Delete", role: .destructive){
                            viewModel.delete(note: note)
                        }
                    }
                }
                .onDelete(perform:viewModel.deleteNotes)

            }
            .searchable(text: $viewModel.searchText)
            .navigationTitle("Notes")
            .onChange(of: viewModel.searchText) { oldValue, newValue in
                viewModel.updatePredicate(with: newValue)
            }
            .toolbar{
                ToolbarItemGroup(placement: .primaryAction) {
                    Menu {
                        Button(action: viewModel.addWrittenNote) {
                            Label("Add Note", systemImage: "plus")
                        }
                        Button(action: viewModel.addDrawingNote) {
                            Label("Add Drawing", systemImage: "pencil.and.scribble")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}


#Preview {
    NotesListViewMac()
}
#endif
