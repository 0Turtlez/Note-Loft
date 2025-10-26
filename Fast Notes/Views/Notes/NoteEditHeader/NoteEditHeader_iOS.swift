
//
//  NoteEditHeader_iOs.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/21/25.
//

#if os(iOS)
import SwiftUI

struct NoteEditHeader_iOS: View {
    @State var content = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    TextField("This content will now fill the width.", text: $content)
                        .padding()
                }
                .frame(maxWidth: .infinity)
            }
            
            
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button(action: {}){
                        Label("Back", systemImage: "chevron.backward")
                    }
                }
                
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: {}){
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    Button(action: {}){
                        Label("More Options", systemImage: "ellipsis")
                    }
                }
            }
        }
    }
}

#Preview {
    NoteEditHeader_iOS()
}

#endif
