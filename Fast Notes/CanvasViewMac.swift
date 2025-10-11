//
//  CanvasViewMac.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/5/25.
//
import SwiftUI
import PencilKit

#if os(macOS)

struct CanvasViewMac : NSViewRepresentable {
    // Drawing Data
    @Binding var drawing : PKDrawing
    
    func makeNSView(context: Context) -> PKCanvasView {
        let canvasView = PKCanvasView()
        canvasView.drawing = drawing
        canvasView.delegate = context.coordinator
        return canvasView
    }
    
    func updateNSView(_ nsView: PKCanvasView, context: Context) {
        nsView.drawing = drawing
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: CanvasViewMac
        
        init(_ parent: CanvasViewMac) {
            self.parent = parent
        }
        
        
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            DispatchQueue.main.async {
                self.parent.drawing = canvasView.drawing
            }
        }
    }
}
#endif
