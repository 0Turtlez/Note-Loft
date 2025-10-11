#if os(macOS)
import SwiftUI
import PencilKit

struct DrawingImageViewMac: NSViewRepresentable {
    let drawing: PKDrawing

    func makeNSView(context: Context) -> NSImageView {
        let imageView = NSImageView()
        imageView.imageScaling = .scaleProportionallyUpOrDown
        return imageView
    }
    
    func updateNSView(_ nsView: NSImageView, context: Context) {
        let image = drawing.image(from: drawing.bounds, scale: 2.0)
        
        nsView.image = image
    }
}
#endif
