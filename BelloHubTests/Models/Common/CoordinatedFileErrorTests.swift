//
//  CoordinatedFileErrorTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A file stuck in iCloud says the same words in every importer (2026-12-10): the form import, the client list, a
/// consent's document and a client file all go through `CoordinatedFileError.notice`.
@Suite("CoordinatedFileError")
struct CoordinatedFileErrorTests {
    @Test("Each iCloud reason has its notice: connect, or free up space or duplicate the file")
    func notices() {
        #expect(CoordinatedFileError.needsDownload.notice.key == "formImport.error.needsInternet")
        #expect(CoordinatedFileError.notOnThisIPhone.notice.key == "formImport.error.notOnThisIPhone")
    }

    @Test("Only the coordinated read's own errors are iCloud reasons")
    func reasons() {
        #expect(CoordinatedFileError(CoordinatedFileError.notOnThisIPhone) == .notOnThisIPhone)
        #expect(CoordinatedFileError(CoordinatedFileError.needsDownload) == .needsDownload)
        #expect(CoordinatedFileError(ImportFileError.unreadable) == nil)
        #expect(CoordinatedFileError(ConsentDocumentError.tooLarge) == nil)
        #expect(CoordinatedFileError(CocoaError(.fileReadNoPermission)) == nil)
    }

    @Test("The form import, the client list, a consent's document and a client file say the same words",
          arguments: [CoordinatedFileError.notOnThisIPhone, .needsDownload])
    func sameWordsEverywhere(reason: CoordinatedFileError) {
        let form: FormTextReadError = reason == .notOnThisIPhone ? .notOnThisIPhone : .needsInternet
        #expect(FormImportWording.error(form).key == reason.notice.key)
        #expect(ImportProblem.opening(reason).message.key == reason.notice.key)
        #expect(ConsentAttachProblem(reason).message.key == reason.notice.key)
        #expect(PaperDocumentWording.error(reason).key == reason.notice.key)
    }

    @Test("Any other failure keeps each importer's own words")
    func otherFailures() {
        #expect(ImportProblem.opening(ImportFileError.tooLarge) == .fileUnreadable)
        #expect(ConsentAttachProblem(ConsentDocumentError.unreadable) == .unreadable)
        #expect(PaperDocumentWording.error(ConsentDocumentError.tooLarge).key == "consent.document.tooLarge")
        #expect(PaperDocumentWording.error(ConsentDocumentError.unreadable).key == "consent.document.error")
    }
}
