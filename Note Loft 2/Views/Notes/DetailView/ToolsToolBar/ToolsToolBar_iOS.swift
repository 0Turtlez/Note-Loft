//
//  ToolsToolBar_iOS.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/22/25.
//

#if os(iOS)

import SwiftUI

struct ToolsToolBar: View {
    var body: some View {
        ZStack{
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                        
            Menu {
                Button(action: {}){
                    Image(systemName: "square.and.pencil")
                }
                
                Button(action: {}){
                    Image(systemName: "textformat")
                }
                
                Menu("Sort By", systemImage: "arrow.up.arrow.down"){
                    Button("Sort A-Z", action: {})
                    Button("Sort by Date", action: {})
                }
                
                Button("Move to Folder", systemImage: "folder", action: {})
                
                Divider()
                
                Button("Delete from Library", systemImage: "trash", role: .destructive, action: {})
            } label: {
                // This is the label for the menu button, the ellipsis
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
            }
            
        }
    }
    
    
}

#Preview {
    ToolsToolBar()
}

#endif
