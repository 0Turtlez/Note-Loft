//
//  NotePDFExporterMacOS.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/25/25.
//

#if os(OSX)
import Foundation
import PDFKit
import AppKit
import PencilKit
import CoreGraphics
import CoreText
import os
internal import UniformTypeIdentifiers


struct NotePDFExporterMacOS {
    
    private static let logger = Logger(subsystem: "com.TurtlezGames.FastNotes", category: "NotePDFExporterMacOS")

    static func generatePDFData(for note: Note, drawing: PKDrawing, content: String, imageData: Data?) -> Data {
        logger.log("Starting PDF generation (macOS)...")
        
        let data = note.isDrawing ? generateDrawingPDF(drawing: drawing) : generateTextPDF(content: content, imageData: imageData)
        
        let pdfSizeKB = Double(data.count) / 1024.0
        logger.log("PDF generation successful (macOS). Size: \(String(format: "%.2f", pdfSizeKB))KB")
        return data
    }
    
    private static func generateDrawingPDF(drawing: PKDrawing) -> Data {
        
        logger.log("Generating PDF from drawing (macOS).")
        let drawingBounds = drawing.bounds
        
        // Gets the actual drawing content's bounds
        guard !drawingBounds.isEmpty, drawingBounds.width > 0, drawingBounds.height > 0 else {
            logger.warning("Drawing bounds are empty or invalid. Returning empty PDF data")
            return Data()
        }
        
        // Create an NSIamge from the drawing
        let image = drawing.image(from: drawingBounds, scale: 1.0)
        
        // Prepare PDF data container
        let pdfData = NSMutableData()
        guard let consumer = CGDataConsumer(data: pdfData) else {
            logger.error("Error: Could not create PDF data consumer.")
            return Data()
        }
        
        
        // Define the media box for the PDF page using the drawing bounds
        // Adds padding also
        let padding: CGFloat = 20
        var mediaBox = CGRect(x: 0, y: 0, width: drawingBounds.width + (2 * padding), height: drawingBounds.height + (2 * padding))
        
        // Create PDF context
        guard let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else {
            logger.error("Error: Could not create PDF context.")
            return Data()
        }
        
        // Begin PDF page
        context.beginPDFPage(nil)
        
        // Create drawing rect within the mediaBox (with padding)
        let drawRect = CGRect(x: padding, y: padding, width: drawingBounds.width, height: drawingBounds.height)
        
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            logger.error("Error: Could not get CGImage from NSImage.")
            context.closePDF()
            return Data()
        }
        
        
        // Draw the image onto the PDF page
        // Important: Flip the context coordinate system for NSImage drawing
//        context.translateBy(x: 0, y: mediaBox.height)
//        context.scaleBy(x: 1.0, y: -1.0)
        context.draw(cgImage, in: CGRect(x: drawRect.minX, y: mediaBox.height - drawRect.maxY, width: drawRect.width, height: drawRect.height)) // Adjust Y coordinate after flipping
        
        // End PDF page and close context
        context.endPDFPage()
        context.closePDF()
        
        return pdfData as Data
    }
    
    private static func generateTextPDF(content: String, imageData: Data?) -> Data {
        logger.log("Generating PDF from text content (macOS).")
        
        // Define standard A4 size (approx points)
        let a4Bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 40
        let textRect = a4Bounds.insetBy(dx: margin, dy: margin)
        
                
        // Prepare PDF data
        let pdfData = NSMutableData()
        guard let consumer = CGDataConsumer(data: pdfData) else {
            print("Error: Could not create PDF data consumer.")
            return Data()
        }
        var mediaBox = a4Bounds
        
        // Create PDF context
        guard let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else {
            logger.error("Error: Could not create PDF context")
            return Data()
        }
        
        // Begin PDF page
        context.beginPDFPage(nil)
        
        // Prepare attributed string
        let attributes = [NSAttributedString.Key.font: NSFont.systemFont(ofSize: 12)]
        let attributedText = NSAttributedString(string: content, attributes: attributes)
        
        // Use CoreText to draw the text within the bounds
        let frameSetter = CTFramesetterCreateWithAttributedString(attributedText)
        let path = CGPath(rect: textRect, transform: nil)
        let frame = CTFramesetterCreateFrame(frameSetter, CFRange(location: 0, length: attributedText.length), path, nil)
        
        // Flip coordinate system for CoreText drawing
//        context.translateBy(x: 0, y: mediaBox.height)
//        context.scaleBy(x: 1.0, y: -1.0)
        
        // Draw the frame
        CTFrameDraw(frame, context)
        
        // End page and close content
        context.endPDFPage()
        context.closePDF()
        
        return pdfData as Data
    }
    
    // Helper function to present the NSSavePanel
    static func showSavePanel(for pdfData: Data, defaultName: String) {
        let savePanel = NSSavePanel()
        savePanel.canCreateDirectories = true
        savePanel.nameFieldStringValue = "\(defaultName).pdf"
        savePanel.allowedContentTypes = [.pdf]
        
        savePanel.begin { response in
            guard response == .OK, let url = savePanel.url else {
                logger.log("Save cancelled or failed.")
                return
            }
            
            do {
                try pdfData.write(to: url)
                logger.log("Successfully saved PDF to: \(url.path)")
            } catch {
                logger.error("Error saving PDF: \(error.localizedDescription)")
                
                // show the user the alert
                let alert = NSAlert()
                alert.messageText = "Save Error"
                alert.informativeText = "Could not save the PDF file.\n\(error.localizedDescription)"
                alert.alertStyle = .critical
                alert.addButton(withTitle: "OK")
                alert.runModal()
            }
        }
    }
}

#endif

// https://docs.google.com/document/d/1BOCFTxbGWrp5g6F4HjCa7L5RULI41I7-e8CjhkA6WZE/edit?tab=t.0
