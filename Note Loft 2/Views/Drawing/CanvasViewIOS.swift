//
//  CanvasView.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/5/25.
//
#if os(iOS)
import SwiftUI
import PencilKit
import os


struct CanvasViewIOS : UIViewRepresentable {
    // Drawing Data
    @Binding var drawing : PKDrawing
    // Tool picker for drawing
    @Binding var toolPicker : PKToolPicker
    
    @Binding var focusTrigger: UUID
    
    private let defualtDrawignSize = CGSize(width: 1000, height: 1500)
    
    private let logger = Logger(subsystem: "com.TurtlezGames.FastNotes", category: "CanvasViewIOS")

    func makeUIView(context: Context) -> PKCanvasView {
        let canvasView = PKCanvasView()
        canvasView.drawing = drawing
        canvasView.delegate = context.coordinator
        canvasView.drawingPolicy = .anyInput // allows to draw with finger and apple pencil
        // Allows canvas to scoll and expand
        canvasView.alwaysBounceVertical = false
        canvasView.alwaysBounceHorizontal = false

        
        toolPicker.addObserver(canvasView)
        toolPicker.setVisible(true, forFirstResponder: canvasView)
        
        context.coordinator.canvasView = canvasView
        
        return canvasView
    }
    
    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        
        // update drawing only if nessary
        if uiView.drawing.dataRepresentation() != drawing.dataRepresentation() {
            uiView.drawing = drawing
        }
        
        if context.coordinator.lastFocusTrigger != focusTrigger {
            logger.log("Focus trigger changed in updateUIView, attempting to become First Responder")
            if !uiView.becomeFirstResponder() {
                uiView.becomeFirstResponder()
            }
            context.coordinator.lastFocusTrigger = focusTrigger
        }
        
        toolPicker.addObserver(uiView)
        
        toolPicker.setVisible(true, forFirstResponder: uiView)
        
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    
    
    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: CanvasViewIOS
        
        var lastFocusTrigger: UUID?
        
        weak var canvasView: PKCanvasView?
        
        
        init(_ parent: CanvasViewIOS) {
            self.parent = parent
        }
        
        
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            DispatchQueue.main.async {
                if self.parent.drawing.dataRepresentation() != canvasView.drawing.dataRepresentation() {
                    self.parent.drawing = canvasView.drawing
                }
            }
        }
    }
}
#endif

