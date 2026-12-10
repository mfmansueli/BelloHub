//
//  DocumentPrinting.swift
//  BelloHub
//

import Foundation

/// The system print sheet behind a protocol, so the recovery key screen and the signed copy of a consent are tested
/// without a printer.
@MainActor
protocol DocumentPrinting: AnyObject {
    func printDocument(text: String, jobName: String)
    /// A PDF made on the iPhone (the signed copy of a consent, F17), printed as it is.
    func printPDF(_ data: Data, jobName: String)
}
