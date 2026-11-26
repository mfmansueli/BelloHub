//
//  DocumentScanning.swift
//  BelloHub
//

import Foundation

/// How the paper of a consent or health form is scanned (CLI-15): the system document camera on a phone that has one,
/// a scripted one in UI tests (`-uiCamera scripted`). The pages come back as images; nothing goes to the camera roll.
@MainActor
protocol DocumentScanning {
    /// False on a device without a document camera (the simulator): the sheet then offers only the library and files.
    var isAvailable: Bool { get }
    /// True when the pages are produced without showing the system scanner (the scripted one).
    var answersAtOnce: Bool { get }
    /// The scripted pages; the system scanner returns its pages through `DocumentScannerSheet`.
    func scriptedPages() -> [Data]
}
