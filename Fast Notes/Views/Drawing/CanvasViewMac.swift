//
//  CanvasViewMac.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/5/25.
//
import SwiftUI
import PencilKit

#if os(macOS)

struct CanvasViewMac : View {
    // Drawing Data
    @Binding var drawing : PKDrawing
    
    var body: some View {
        if !drawing.strokes.isEmpty {
            DrawingImageViewMac(drawing: drawing)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .border(Color.gray, width: 1)
                .padding()
        } else {
            Text("No Drawing To Display. Draw on an iOS or iPadOS device to see it here.")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
#endif
