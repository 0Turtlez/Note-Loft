//
//  PDFActivityItemSource.swift
//  Fast Notes
//
//  Created by Zachary Davis on 10/23/25.
//

#if os(iOS)
import LinkPresentation



class PDFActivityItemSource: NSObject, UIActivityItemSource {
    var noteName: String
    var pdfData: Data

    init(noteName: String, pdfData: Data) {
        self.noteName = noteName
        self.pdfData = pdfData
        super.init()
    }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
        return pdfData
    }

    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        return pdfData
    }

    func activityViewController(_ activityViewController: UIActivityViewController, subjectForActivityType activityType: UIActivity.ActivityType?) -> String {
        return noteName
    }

    func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = "\(noteName).pdf"
        return metadata
    }
}
#endif
