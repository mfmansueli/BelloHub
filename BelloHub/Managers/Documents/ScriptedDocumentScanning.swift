//
//  ScriptedDocumentScanning.swift
//  BelloHub
//

#if DEBUG
import UIKit

/// `-uiCamera scripted`: a scan of two generated pages, because a simulator has no document camera. DEBUG only.
@MainActor
struct ScriptedDocumentScanning: DocumentScanning {
    let isAvailable = true
    let answersAtOnce = true

    func scriptedPages() -> [Data] {
        [0.95, 0.9].map { shade in
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: 850, height: 1100))
            return renderer.jpegData(withCompressionQuality: 0.8) { context in
                UIColor(white: shade, alpha: 1).setFill()
                context.fill(CGRect(x: 0, y: 0, width: 850, height: 1100))
                UIColor(white: 0.3, alpha: 1).setFill()
                for line in 0..<12 { context.fill(CGRect(x: 80, y: 120 + line * 70, width: 690, height: 10)) }
            }
        }
    }
}
#endif
