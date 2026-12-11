//
//  UITestInboxRepository+FormLinks.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// D132 in UI tests: a fixed 22-character token per form link, so a test can find the exact link; cancelling always
/// works, unless the test asks for no connection (`-uiFormFailure offline`).
extension UITestInboxRepository {
    /// Every page is taken at once, so a document consent sends like any other.
    func putConsentPages(_ pages: [ConsentPageUpload]) async throws -> [String] {
        if FormUITestFailure.offline.isAsked { throw BookingRepositoryError.unreachable }
        return []
    }

    func createFormLink(
        linkId: String, content: FormLinkContent, visit: FormLinkVisit?, asksWhatChanged: Bool
    ) async throws -> FormLinkAddress {
        if FormUITestFailure.offline.isAsked { throw BookingRepositoryError.unreachable }
        if FormUITestFailure.notPublished.isAsked { throw BookingRepositoryError.notPublishedYet }
        let letters = linkId.filter { $0.isLetter || $0.isNumber }
        let token = String(("Form" + letters + String(repeating: "x", count: 22)).prefix(22))
        let url = BookingLink.defaultBaseURL.appending(path: "f").appending(path: token)
        return FormLinkAddress(url: url, expiresAt: Date().addingTimeInterval(FormLinkRules.lifetime))
    }

    func cancelFormLink(linkId: String) async throws {
        if FormUITestFailure.offline.isAsked { throw BookingRepositoryError.unreachable }
    }

    /// P6: with `-uiFormOpened`, every link asked about was opened an hour ago, so a test sees "opened".
    func formLinkOpenings(linkIds: [String]) async throws -> [String: Date] {
        if FormUITestFailure.offline.isAsked { throw BookingRepositoryError.unreachable }
        guard ProcessInfo.processInfo.arguments.contains("-uiFormOpened") else { return [:] }
        let opened = Date().addingTimeInterval(-3_600)
        return Dictionary(linkIds.map { ($0.lowercased(), opened) }) { first, _ in first }
    }
}
#endif
