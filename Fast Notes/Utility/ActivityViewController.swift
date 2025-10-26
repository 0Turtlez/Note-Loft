//
//  ActivityViewController.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/23/25.
//
#if os(iOS)
import SwiftUI

struct ActivityViewController: UIViewControllerRepresentable {
    var pdfData: Data
    var noteName: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        // Create an instance of our new helper class
        let itemSource = PDFActivityItemSource(noteName: noteName, pdfData: pdfData)
        
        // Pass the itemSource to the activity controller
        let controller = UIActivityViewController(
            activityItems: [itemSource], // Use the itemSource instead of raw data
            applicationActivities: nil
        )
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // Nothing to do here
    }
}
#endif
