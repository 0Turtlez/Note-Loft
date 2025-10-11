#if os(macOS)
import AppKit
import PencilKit

protocol CustomCanvasViewDelegate {
    func drawingDidChange(_ drawing: PKDrawing)
}

class CustomCanvasView: NSView {
    var delegate: CustomCanvasViewDelegate?
    var drawing = PKDrawing() {
        didSet {
            delegate?.drawingDidChange(drawing)
            self.needsDisplay = true
        }
    }
    
    override func draw(_ dirtyRect: NSRect) {
        // Custom drawing code to render the PKDrawing.
        super.draw(dirtyRect)
    }
}
#endif
