import SwiftUI

struct MainToolbar: Commands {
    
    @Binding var viewMode: ViewMode
    
    var body: some Commands {
        CommandGroup(after: .sidebar){
            Picker("View Mode", selection: $viewMode){
                Label("List", systemImage: "list.bullet").tag(ViewMode.list)
                Label("Grid", systemImage: "list.grid 2x2").tag(ViewMode.grid)

            }
            .pickerStyle(.segmented)
        }
    }
    
}


enum ViewMode {
    case list, grid
}
