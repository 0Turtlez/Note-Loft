//
//  RichTextView.swift
//  NoteLoft
//
//  Created by Zachary Davis on 11/6/25.
//
import SwiftUI
import UIKit

struct RichTextEditor: UIViewRepresentable {
    @Binding var attributedString: NSAttributedString
    
    // Creates the UITextView once
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        
        textView.delegate = context.coordinator
        // Set other initial properites (font, isEditable, etc)
        return textView
    }
    
    // Updates teh UITextView when the SwiftUI state changes
    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.attributedText != attributedString {
            uiView.attributedText = attributedString
        }
    }
    
    // Creates Coordinator
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextViewDelegate {
        var parent: RichTextEditor

        init(_ parent: RichTextEditor) {
            self.parent = parent
        }
        
        // This is the magic function.
        // It's called every time the user types or changes the text.
        func textViewDidChange(_ textView: UITextView) {
            // This syncs the changes FROM the view back TO your data model.
            parent.attributedString = textView.attributedText
        }
    }
}

struct RichTextEditor_Previews: PreviewProvider {
    static var previews: some View {
        RichTextEditor(
            attributedString: .constant(NSAttributedString(string: "Hello, World!"))
        )
    }
}
