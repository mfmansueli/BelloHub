//
//  FakeDocumentPrinter.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Remembers what the screen sent to the printer instead of showing the print sheet.
@MainActor
final class FakeDocumentPrinter: DocumentPrinting {
    private(set) var jobs: [(text: String, jobName: String)] = []
    private(set) var pdfJobs: [(data: Data, jobName: String)] = []

    func printDocument(text: String, jobName: String) {
        jobs.append((text, jobName))
    }

    func printPDF(_ data: Data, jobName: String) {
        pdfJobs.append((data, jobName))
    }
}
