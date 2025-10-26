//
//  NotesListView.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/20/25.
//

import SwiftUI

struct NotesListView: View {
    var body: some View {
        #if os(iOS)
        NotesListViewIOS()
        #else
        NotesListViewMac()
        #endif
    }
}
