#if os(iOS)
import SwiftUI
import CoreData
import os

struct NotesListViewIOS: View {
    @StateObject private var viewModel = NotesListViewModel()
    
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.openURL) var openURL
    @State private var viewMode: ViewMode = .list
    
    
    private let donationWebsiteURL = URL(string: "https://ko-fi.com/0turtlez")
    private let logger = Logger(subsystem: "com.TurtlezGames.FastNotes", category: "NotesListViewIOS")

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.notes) { note in
                    NoteRowView(note: note)
                }
                .onDelete(perform:viewModel.deleteNotes)
            }
            .searchable(text: $viewModel.searchText)
            .navigationTitle("Notes")
            .onChange(of: viewModel.searchText) { oldValue, newValue in
                viewModel.updatePredicate(with: newValue)
            }
            .toolbar{
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button {
                            if let url = donationWebsiteURL {
                                openURL(url)
                                
                            } else {
                                logger.error("Invalid donation website URL")
                            }
                        } label: {
                            Text("Support Development")
                        }
                        .labelStyle(.titleAndIcon)
                    } label: {
                        Image(systemName: "heart.fill")
                    }
                }
                
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    EditButton()
                    Menu {
                        Button(action: viewModel.addWrittenNote) {
                            Label ("Add Note", systemImage: "textformat")
                        }
                        Button(action: viewModel.addDrawingNote) {
                            Label("Add Drawing", systemImage: "pencil.and.scribble")
                        }

                    } label: {
                        Image(systemName: "plus")
                    }
                    
                    // implement in the future
//                    Picker("View Mode", selection: $viewMode) {
//                        Label("List", systemImage: "list.bullet").tag(ViewMode.list)
//                        Label("Grid", systemImage: "square.grid.2x2").tag(ViewMode.grid)
//                    }
//                    .pickerStyle(.segmented)
                }
            }
        }
    }
}


#Preview {
    NotesListView()
}
#endif


