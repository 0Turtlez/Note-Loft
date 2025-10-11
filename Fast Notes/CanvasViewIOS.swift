//
//  CanvasView.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/5/25.
//
#if os(iOS)
import SwiftUI
import PencilKit

struct CanvasViewIOS : UIViewRepresentable {
    // Drawing Data
    @Binding var drawing : PKDrawing
    // Tool picker for drawing
    @Binding var toolPicker : PKToolPicker
    
    func makeUIView(context: Context) -> PKCanvasView {
        let canvasView = PKCanvasView()
        canvasView.drawing = drawing
        canvasView.delegate = context.coordinator
        canvasView.drawingPolicy = .anyInput // allows to draw with finger and apple pencil
        
        toolPicker.setVisible(true, forFirstResponder: canvasView)
        toolPicker.addObserver(canvasView)
        canvasView.becomeFirstResponder()
        return canvasView
    }
    
    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        uiView.drawing = drawing
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: CanvasViewIOS
        
        init(_ parent: CanvasViewIOS) {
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
