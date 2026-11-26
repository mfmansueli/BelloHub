//
//  VisionDocumentScanning.swift
//  BelloHub
//

import Foundation
import VisionKit

/// The system document camera (VisionKit), shown through `DocumentScannerSheet`.
@MainActor
struct VisionDocumentScanning: DocumentScanning {
    var isAvailable: Bool { VNDocumentCameraViewController.isSupported }
    let answersAtOnce = false

    func scriptedPages() -> [Data] { [] }

    /// The real scanner, or the scripted one for a UI test that asked for it.
    static func make(options: LaunchOptions = .current) -> any DocumentScanning {
        #if DEBUG
        if options.uiCamera == "scripted" { return ScriptedDocumentScanning() }
        #endif
        return VisionDocumentScanning()
    }
}
