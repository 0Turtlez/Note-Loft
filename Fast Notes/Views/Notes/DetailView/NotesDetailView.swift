//
//  NotesDetailView.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/20/25.
//

import SwiftUI

struct NotesDetailView: View {
    @ObservedObject var note: Note
    
    init(note: Note) {
        self.note = note
    }
    
    var body: some View {
        #if os(iOS)
        NotesDetailViewIOS(note: note)
        #else
        NotesDetailViewMac(note: note)
        #endif
    }
    
    
}
